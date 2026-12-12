# AirBeep

> 🌍 **Languages:** [English](./README.md) | 简体中文

AirBeep 是一款 iOS 工具，用于静音系统内置的通话录音提示音。首次静音时会自动备份原始提示音，之后随时可从备份中恢复原音。


## 功能特性

- 独立操作：备份原始提示音、静音、恢复原音，不再有含义模糊的开关状态。
- 首次修改前会自动备份原音；备份会被保留且绝不会被覆盖。
- 每次写入后都会进行文件回读校验。
- 一键从本地备份恢复。
- 支持英文与简体中文界面。
- 实验性功能：锁定提示音文件，用于阻止系统更改当前提示音（见下文）。

## 工作原理

AirBeep 使用 hotd0g 沙盒逃逸，通过 VoiceShortcuts XPC 服务获得提示音目录的访问权限，然后直接读写以下系统文件：

- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosureWithTone.m4a`
- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosure.caf`（并非所有 iOS 版本都存在，缺失时自动跳过）
- `/private/var/mobile/Library/CallServices/Greetings/default/StopDisclosure.caf`

替换文件基于 AirliftSilence 的静音资源，并保持原始时长。备份保存在应用 Documents 目录下的 `AirBeepBackups` 中。

## 锁定提示音文件（实验性）

主页提供一个独立的“锁定提示音文件”操作。它会把提示音文件标记为不可变，目的是让系统无法替换当前的提示音。

- 锁定是手动操作，静音提示音不会自动锁定。
- 文件锁定期间，静音和恢复会被拒绝，需要先解锁。
- 该功能尚未在真机验证。锁定是否生效、系统是否遵守，都需要实际测试确认。

## 系统要求

- 一台受支持的 iOS/iPadOS 系统的实体 iPhone 或 iPad：
  - **iOS/iPadOS 18.1 – 27.3 RC** —— 之后的版本无法支持。
- 本地构建需 Xcode 27 或更高版本。
- 仓库提供的 GitHub Actions 工作流可在云端构建 unsigned IPA。

> AirBeep 依赖非公开的系统行为，不同 iOS 版本之间兼容性可能发生变化。移除录音提示音可能影响对方是否收到“通话正在被录音”的通知。请在当地法律允许并取得必要同意的情况下使用本应用。

## 构建

打开 `airbeep.xcodeproj`，选择 `airbeep` target，设置你的签名团队，然后构建到实体设备。

如需构建 unsigned IPA，请在 GitHub Actions 中运行 `Release unsigned IPA` 工作流。成品文件名为 `airbeep-v<version>-unsigned.ipa`。

## 致谢 / Credits

- 感谢 [AirliftSilence](https://github.com/YiHoooong/AirliftSilence) 提供的静音音频资源与替换方案研究。
- 感谢 [hotd0g](https://github.com/lostfnm/hotd0g)（作者 Simon Münch，lostfnm）提供的用于访问提示音文件的沙盒逃逸方案。
- 感谢 [Placard](https://github.com/frs0n/placard) 的贡献者提供的原始 iOS 项目结构。

## 许可证 / License

AirBeep 以 [GNU 通用公共许可证 v3.0](LICENSE) 发布。
