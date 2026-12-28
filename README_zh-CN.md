<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset=".github/images/icon-rounded-dark.svg"><source media="(prefers-color-scheme: light)" srcset=".github/images/icon-rounded-light.svg"><img src=".github/images/icon-rounded-light.svg" width="128" alt="AirBeep"></picture>
</p>

<h1 align="center">AirBeep</h1>

<p align="center">
  <b>静音通话录音提示音</b><br>
  自动备份原音，随时可恢复
</p>

<p align="center">
  <a href="https://github.com/LinkPass888/AirBeep/stargazers"><img src="https://img.shields.io/github/stars/LinkPass888/AirBeep?label=stars&color=0070F0" alt="Stars"></a>
  <img src="https://img.shields.io/badge/iOS-26.0%20%E2%80%93%2027.4%20Beta%201-F04030" alt="iOS 26.0 – 27.4 Beta 1">
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/LinkPass888/AirBeep?label=license&color=101020" alt="License"></a>
</p>

<p align="center">
  <a href="./README.md">English</a> · <b>简体中文</b>
</p>


## ✨ 功能特性

- 首页只有两个开关：**静音录音提示音**与**锁定缓存**。
- 启动和切回前台时自动检测当前提示音与锁定状态，开关始终显示真实状态。
- 首次修改前会自动备份原音；关闭静音开关即可从备份恢复原音。
- 每次写入后都会进行文件回读校验。
- 内置日志浏览（关于页）：错误标红、只看错误、导出，方便判断问题出在签名、系统还是 AirBeep。
- 深色图标跟随系统外观。
- 支持英文与简体中文界面。

## ⚙️ 工作原理

AirBeep 使用 hotd0g 沙盒逃逸，通过 VoiceShortcuts XPC 服务获得提示音目录的访问权限，然后直接读写以下系统文件：

- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosureWithTone.m4a`
- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosure.caf`（并非所有 iOS 版本都存在，缺失时自动跳过）
- `/private/var/mobile/Library/CallServices/Greetings/default/StopDisclosure.caf`

替换文件基于 AirliftSilence 的静音资源，并保持原始时长。备份保存在应用 Documents 目录下的 `AirBeepBackups` 中。

## 🔒 锁定缓存（实验性）

**锁定缓存**开关会把提示音文件标记为不可变，目的是让系统无法替换当前的提示音。锁定后更改系统语言也无法恢复原提示音。

- 锁定是手动操作，静音提示音不会自动锁定。
- 锁定期间静音和恢复会被拒绝，需要先解锁。
- **卸载软件前一定要先解锁缓存。**

## 📋 系统要求

- 一台受支持的 iOS/iPadOS 系统的实体 iPhone 或 iPad：
  - **iOS/iPadOS 26.0 – 27.4 Beta 1** —— 之后的版本未经测试，但不拦截。
- **需要开启系统「文件」App 的 iCloud 云盘。** AirBeep 通过 iCloud 云盘的路径访问提示音文件，iCloud 云盘关闭时所有操作都会失败。
- 本地构建需 Xcode 27 或更高版本。
- 仓库提供的 GitHub Actions 工作流可在云端构建 unsigned IPA。

> AirBeep 依赖非公开的系统行为，不同 iOS 版本之间兼容性可能发生变化。移除录音提示音可能影响对方是否收到“通话正在被录音”的通知。请在当地法律允许并取得必要同意的情况下使用本应用。

## 🔨 构建

打开 `airbeep.xcodeproj`，选择 `airbeep` target，设置你的签名团队，然后构建到实体设备。

如需构建 unsigned IPA，请在 GitHub Actions 中运行 `Release unsigned IPA` 工作流。成品文件名为 `airbeep-v<version>-unsigned.ipa`。

## 🙏 致谢

- 感谢 [AirliftSilence](https://github.com/YiHoooong/AirliftSilence) 提供的静音音频资源与替换方案研究。
- 感谢 [hotd0g](https://github.com/lostfnm/hotd0g)（作者 Simon Münch，lostfnm）提供的用于访问提示音文件的沙盒逃逸方案。
- 感谢 [WCLab](https://github.com/huami1314/WCLab) 提供的参考实现与研究。

## 📄 许可证

AirBeep 以 [GNU 通用公共许可证 v3.0](LICENSE) 发布。
