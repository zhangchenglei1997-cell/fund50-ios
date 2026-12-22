# 每日50元 · iOS 自签工程（Fund50App）

一个极简的 WKWebView 壳：把网页版《每日50元·全市场基金Top10》打包进 App 包内（App/index.html），
用自定义协议 `fund50://local/index.html` 加载，所以：

- 不需要登录豆包，也不依赖线上链接，断网也能打开（显示内置离线快照）；
- 持仓 / 流水 / 自选 / 打卡等数据存在 App 自己的本地存储里，和 Safari 网页版互不相通，迁移用页面里的「备份与恢复」导出 / 导入；
- 实时净值、指数行情照常联网拉取（天天基金 pingzhongdata、腾讯行情），接口不通时自动回退离线快照；
- 不申请任何隐私权限（无定位、无相册、无通知），顶部自动避开灵动岛，底部适配 iPhone 手势条。

## 文件说明

```
App/main.swift           App 入口 + WKWebView 容器（约 100 行）
App/Info.plist           App 配置（Bundle ID: com.fund50.daily，最低 iOS 15.0）
App/index.html           内置的网页（= 最新版《每日50元_全市场基金Top10.html》）
App/AppIcon*.png         App 图标
build_unsigned_ipa.sh    在 macOS 上编译未签名 IPA 的脚本（直接用 swiftc，不需要 .xcodeproj）
.github/workflows/build-ipa.yml   GitHub Actions 自动云端编译配置
```

## 第一步：生成未签名 IPA（二选一）

### 方式 A：GitHub Actions 云端编译（没有 Mac 也行，免费）

1. 登录 GitHub，新建一个仓库（public 或 private 均可；private 仓库的 macOS 编译会消耗免费分钟数）。
2. 把本文件夹里的**全部内容**（包括隐藏的 `.github` 目录）上传到仓库根目录。
   - 网页上传拖拽整个文件夹，或装 GitHub Desktop 后把本目录拖进去提交推送。
3. 打开仓库页面 → **Actions** → 左侧选 **Build Unsigned IPA** → 点 **Run workflow** → 再点绿色按钮。
4. 等约 2–4 分钟，刷新页面，点最新一次运行，在页面底部 **Artifacts** 下载 `Fund50App-unsigned-ipa.zip`，解压得到 `Fund50App-unsigned.ipa`。

### 方式 B：有 Mac 电脑

```bash
cd 本文件夹
bash build_unsigned_ipa.sh
# 得到 Fund50App-unsigned.ipa
```

## 第二步：自签安装到 iPhone

1. 在 Windows / Mac 电脑上安装 **爱思助手**（工具箱 → IPA 签名），或者 **Sideloadly**。
2. 把 `Fund50App-unsigned.ipa` 拖进去，填你自己的 Apple ID 和密码完成签名（免费 Apple ID 签出来的 App 7 天有效，到期重新签一次即可；付费开发者账号 1 年）。
3. iPhone 用数据线连电脑 → 爱思助手「我的设备 → 应用」→ 导入安装签名后的 IPA（用 Sideloadly 的话它会直接安装）。
4. 手机上：设置 → 通用 → **VPN 与设备管理** → 信任你的 Apple ID 描述文件；
   如果提示要打开开发者模式：设置 → 隐私与安全性 → **开发者模式** → 打开 → 重启手机。

## 以后更新网页内容

网页版每次更新后，把新的 `每日50元_全市场基金Top10.html` 复制覆盖 `App/index.html`，重新走一遍上面的编译 + 签名即可（版本号可在 `App/Info.plist` 的 `CFBundleVersion` 改大）。

> 免费 Apple ID 的 7 天有效期是苹果限制，任何自签都绕不开；不想每 7 天重签，可以先继续用 Safari「添加到主屏幕」或 WebClip 描述文件（不过网页版数据在 Safari 里、App 数据在 App 里，两边需用「备份与恢复」导出导入迁移）。