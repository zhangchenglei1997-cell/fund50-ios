import UIKit
import WebKit

@objc(AppDelegate)
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let win = UIWindow(frame: UIScreen.main.bounds)
        win.backgroundColor = .white
        win.rootViewController = WebViewController()
        win.makeKeyAndVisible()
        self.window = win
        return true
    }
}

class WebViewController: UIViewController, WKNavigationDelegate, WKURLSchemeHandler {

    private var webView: WKWebView!
    private let scheme = "fund50"

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.setURLSchemeHandler(self, forURLScheme: scheme)
        webView = WKWebView(frame: .zero, configuration: cfg)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.scrollView.bounces = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(webView)
        // 顶部避开刘海/灵动岛，底部铺满让页面自己的 env(safe-area-inset-bottom) 生效
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        if let url = URL(string: "\(scheme)://local/index.html") {
            webView.load(URLRequest(url: url))
        }
    }

    // 外部链接用系统浏览器打开
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.navigationType == .linkActivated,
           let url = navigationAction.request.url,
           let s = url.scheme?.lowercased(), s == "http" || s == "https" {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    // 页面来自 App 包内 index.html，不依赖豆包登录，离线也能打开（实时行情照常联网拉取）
    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else { return }
        let file = url.lastPathComponent.isEmpty ? "index.html" : url.lastPathComponent
        let ns = file as NSString
        let base = ns.deletingPathExtension
        let ext = ns.pathExtension.isEmpty ? "html" : ns.pathExtension
        guard let path = Bundle.main.url(forResource: base, withExtension: ext),
              let data = try? Data(contentsOf: path) else {
            urlSchemeTask.didFailWithError(NSError(domain: scheme, code: 404, userInfo: nil))
            return
        }
        let mime: String
        switch ext.lowercased() {
        case "html": mime = "text/html"
        case "png": mime = "image/png"
        case "js": mime = "text/javascript"
        case "css": mime = "text/css"
        default: mime = "application/octet-stream"
        }
        guard let resp = URLResponse(url: url, mimeType: mime, expectedContentLength: data.count, textEncodingName: "utf-8") else {
            urlSchemeTask.didFailWithError(NSError(domain: scheme, code: 500, userInfo: nil))
            return
        }
        urlSchemeTask.didReceive(resp)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))