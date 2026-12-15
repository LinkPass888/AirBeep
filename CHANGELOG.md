# Changelog

All notable changes to **AirBeep** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [3.0.8] - 2026-12-15

### English / Fixed
- **Silencing no longer fails when a tone file is missing.** On some iOS 27
  devices StopDisclosure.caf is absent or replaced by a folder; AirBeep now
  skips unreadable optional files instead of failing and rolling back.

### English / Changed
- **iCloud Drive hint restored.** AirBeep still needs iCloud Drive. When the
  tone files cannot be reached, the home screen again tells you to turn on
  iCloud Drive for the Files app, and the note below the switches is back.
- **Signature warning shows once.** The alert about a certificate
  application-identifier that does not match the bundle id now appears on
  first launch after install only, not every time the app opens.
- Lock confirmation title unified to "Lock cache"; Chinese copy spacing fixed.

---

### 中文 / 修复
- **提示音文件缺失时静音不再失败。** 部分 iOS 27 设备上 StopDisclosure.caf
  缺失或被换成目录，AirBeep 现在会跳过读不到的可选文件，不再静音失败回滚。

### 中文 / 变更
- **恢复 iCloud 云盘提示。** AirBeep 仍需要开启 iCloud 云盘。无法访问提示音
  文件时，首页会重新提示开启「文件」App 的 iCloud 云盘，开关下方的提醒也已恢复。
- **签名提醒只弹一次。** 证书 application-identifier 与 bundle id 不一致的弹窗，
  改为安装后首次打开时提示，不再每次打开都弹。
- 锁定弹窗标题统一为「锁定缓存」，证书提示中文加空格。

---

**Requirements / 系统要求**：iOS/iPadOS 26.0 – 27.3 RC（之后的版本未经测试，但不拦截 / later versions untested, not blocked）；需开启 iCloud 云盘 / iCloud Drive required。

---

## [3.0.7] - 2026-12-14

### English / Added
- **Signature warning.** If the signed application-identifier does not match
  the app's bundle id, a one-time alert says the two disagree and the app may
  not work.

### English / Changed
- **Still requires iCloud Drive.** An earlier revision of these notes said
  AirBeep no longer needed iCloud Drive. That was wrong: with iCloud Drive
  off, the tone files stay inaccessible. iCloud Drive must be turned on for
  the system Files app.

---

### 中文 / 新增
- **签名提醒。** 当签名的证书 application-identifier 与软件 bundle identifier
  不一致时，启动后会弹窗提示可能无法使用。

### 中文 / 变更
- **仍需开启 iCloud 云盘。** 本段日志曾写成 AirBeep 不再需要 iCloud 云盘，
  这是错误的：iCloud 云盘关闭时无法访问提示音文件。请开启系统「文件」App
  的 iCloud 云盘。

---

**Requirements / 系统要求**：iOS/iPadOS 26.0 – 27.3 RC（之后的版本未经测试，但不拦截 / later versions untested, not blocked）。

---

## [3.0.6] - 2026-12-14

### English / Changed
- **System requirement raised to iOS/iPadOS 26.0.** Supported range is now
  iOS/iPadOS 26.0–27.3 RC; later versions are untested but not blocked.
  Versions below 26.0 cannot install or run the app. The hotd0g
  vulnerability cannot access `/private/var/mobile/Library` on iOS 18;
  on iOS 18.1–18.7, use the old airlift-based
  [v2.5.2](https://github.com/LinkPass888/AirBeep/releases/tag/v2.5.2) instead.

---

### 中文 / 变更
- **系统要求提高到 iOS/iPadOS 26.0。** 支持范围改为
  iOS/iPadOS 26.0–27.3 RC，之后的版本未经测试但不拦截。
  低于 26.0 的版本无法安装或运行。hotd0g 漏洞在 iOS 18 上不支持
  访问 `/private/var/mobile/Library`；iOS 18.1–18.7 推荐使用旧漏洞
  airlift 的 [v2.5.2](https://github.com/LinkPass888/AirBeep/releases/tag/v2.5.2)。

---

## [3.0.5] - 2026-12-13

### English / Improved
- **iCloud Drive hint.** If detection fails because the carrier bookmark
  cannot be built, the home screen now suggests opening the Files app and
  creating any folder or file in iCloud Drive, then trying again. A standing
  note also reminds you to make sure iCloud Drive is turned on for the
  system Files app.

---

### 中文 / 优化
- **iCloud 云盘提示。** 因 carrier bookmark 无法建立导致检测失败时，首页
  会提示打开「文件」App，在 iCloud 云盘里随便新建一个文件夹或文件后
  再试；下方注释常驻提醒：请确保系统「文件」App 的 iCloud 云盘处于
  开启状态。

---

## [3.0.4] - 2026-12-12

### English / Improved
- **Much smaller app.** Switched to a traditional light/dark icon set; the
  download shrinks from about 5.3 MB to about 260 KB.
- **Clearer home screen.** The lock switch is now **Lock cache**, with
  preventing system write-back explained in its subtitle, and a note to
  always unlock the cache before uninstalling the app.
- **Detection failures now explain themselves.** If the current tone state
  cannot be detected, the home screen shows why the switches are unavailable
  and links straight to the log.
- Built with the iOS 27.1 SDK.

---

### 中文 / 优化
- **包体积大幅减小。** 图标换回传统浅/深图标集，安装包从约 5.3 MB 降到
  约 260 KB。
- **首页文案更清楚。** 锁定开关改名为**锁定缓存**，防系统写回写在开关
  小字里，并新增注释：卸载软件前一定要先解锁缓存。
- **检测失败有明确提示。** 无法检测当前提示音状态时，首页会说明开关为什么
  不可用，并可直达日志。
- 采用 iOS 27.1 SDK 构建。

---

## [3.0.3] - 2026-12-12

### English / Added
- **Dark app icon.** The icon now follows the system appearance, with a
  redesigned glyph.
- Open-source acknowledgements now include WCLab.

### English / Improved
- **No Siri entitlement needed, any certificate works, including
  self-signed.** Connection attempts are retried with the known combinations
  before reporting failure.

---

### 中文 / 新增
- **深色图标。** 图标跟随系统外观，并重新设计了图形。
- 开源项目致谢新增 WCLab。

### 中文 / 优化
- **不再需要 Siri 权限，不挑证书，自签也能用。** 连接失败时先按已知
  组合自动重试，仍失败才报错。

---

## [3.0.2] - 2026-12-12

### English / Added
- **Log browser.** The About page now opens the runtime log in the app:
  error lines are highlighted, with an errors-only filter, refresh, and
  export. When something fails, the log shows whether it is the signature,
  the system, or AirBeep.
- When the system connection fails, the log and the error message now report
  how the app was signed, to help tell signature problems from system ones.

### English / Fixed
- **Connection failure on iOS 26.1.** The hotd0g channel no longer treats a
  control call as proof that the service is up. It sends the real bookmark
  request immediately, retries the known connection combinations with a short
  backoff, and remembers the one that works. If the connection still fails,
  check whether the system service is available.

---

### 中文 / 新增
- **日志浏览。** 关于页可在应用内查看运行日志：错误行标红，可只看错误、
  刷新和导出。出错时看日志即可判断是签名、系统还是 AirBeep 的问题。
- 系统连接失败时，日志和错误提示会报告当前签名信息，便于区分签名与
  系统问题。

### 中文 / 修复
- **iOS 26.1 连接失败。** hotd0g 通道不再用控制调用判断服务是否可用，
  而是直接发送真实的书签请求；失败时按已知的连接组合重试并短暂退避，
  成功的组合会被记住。若仍连不上，再检查系统服务是否可用。

---

## [3.0.1] - 2026-12-12

### English / Fixed
- Connection failures are retried first; only then does AirBeep check
  whether the system service is available.

---

### 中文 / 修复
- 连接失败时先自动重试，仍失败再检查系统服务是否可用。

---

## [3.0.0] - 2026-12-12

### English / Changed
- **No setup needed anymore.** The pairing file, LocalDevVPN, and Wi-Fi
  requirement are gone; silencing and restoring just work on the device.
- The advertised supported range is **iOS/iPadOS 18.1 – 27.3 RC**. Later
  versions are untested but not blocked.
- **Home screen redesigned around two switches.** Silence and tone-file lock
  sit in one card, and the app detects the current state automatically on
  launch and when returning to the foreground. Originals are backed up
  automatically before the first change.
- The About page lists the open-source projects AirBeep builds on
  (AirliftSilence, hotd0g) with links to their repositories.
- **Experimental: lock the tone files.** Locking keeps the system from
  replacing the current tones. After locking, changing the system language
  will not restore the original tones either; unlock first to silence or
  restore.

### English / Removed
- The manual tone-status check and manual backup; both are automatic now.

---

### 中文 / 变更
- **不再需要任何设置。** 配对文件、LocalDevVPN 和 Wi-Fi 依赖均已移除，
  静音和恢复在设备上直接可用。
- 标注支持范围为 **iOS/iPadOS 18.1 – 27.3 RC**；之后的版本未经测试，
  但不拦截。
- **首页改为双开关。** 静音与锁定提示音文件在同一张卡片里，启动及切回
  前台时自动检测当前状态。首次修改前自动备份原音。
- 软件介绍页新增“开源项目致谢”，列出 AirBeep 所基于的开源项目
  （AirliftSilence、hotd0g）及其仓库链接。
- **实验性功能：锁定提示音文件。** 锁定后系统无法替换当前提示音，更改
  系统语言也无法恢复原提示音；静音或恢复前必须先解锁。

### 中文 / 移除
- 手动校验提示音状态与手动备份；两者均改为自动。

---

## [2.5.2] - 2026-10-19

### English / Added
- **Check tone status button.** The current tone state can now be checked on
  demand from the home screen. The read channel is unreliable on some iOS
  releases (the AirTraffic move step never completes there), so the check
  reports one of three outcomes: silenced, originals still in place, or
  unverifiable on this device. It never runs automatically and never gates an
  operation.

### English / Changed
- After silencing, the success alert no longer claims a verified result when
  the read-back could not confirm it; it says the silence was written but
  unverified and points at the tone status check. This covers the
  [issue #6](https://github.com/LinkPass888/AirBeep/issues/6) report where the
  write channel returns success on iOS 27.x while the tones never change.

---

### 中文 / 新增
- **校验提示音状态按钮。** 可在首页按需检测当前提示音状态。部分 iOS 版本上
  读取通道不可靠（AirTraffic 搬运步骤始终无法完成），因此检测结果分为三种：
  已静音、原始提示音仍在、本机无法校验。该检测绝不自动运行，也不会阻断
  任何操作。

### 中文 / 变更
- 静音后的成功弹窗在回读校验无法确认时不再直接宣称成功，改为提示"静音
  已写入、结果未经校验"，并引导使用提示音状态校验。对应
  [issue #6](https://github.com/LinkPass888/AirBeep/issues/6) 反馈的
  iOS 27.x 上写入通道返回成功但提示音实际未变的问题。

---

## [2.5.1] - 2026-10-18

### English / Changed
- **iOS 18 is now supported.** The deployment target drops from iOS 27 to
  iOS 18.0; the supported range is **iOS/iPadOS 18.0 – 27.2 B2**, and later
  versions cannot be supported. Below iOS 27 the system does not support
  on-device pairing — generate a pairing file on a computer with
  [iloader](https://github.com/nab138/iloader) or
  [idevice_pair](https://github.com/jkcoxson/idevice_pair) and import it.
- **The switch is gone.** The home screen now shows two independent actions:
  **Silence recording tone**, and either **Back Up Original Tones** (shown
  until a complete backup exists) or **Restore original tone**. The current
  tone state is no longer displayed — detecting it needs a device read that
  is unreliable on some iOS releases. Successful operations confirm with an
  alert instead.
- The home page version line shows the running system version beside the app
  version, e.g. `iOS 27.1  AirBeep v2.5.1 (9)` (`iPadOS` on iPad).
- Backup is a standalone action: back the originals up before silencing so
  they are always recoverable; the button then flips to Restore. The
  automatic-backup note sits under that button.

### English / Fixed
- **Flaky airlift reads no longer abort the whole operation.** Each tone file
  is read independently; a failed read is skipped and logged instead of
  failing the silence/restore. The write channel's return code is the source
  of truth, and read-back verification degrades to a log entry when a re-read
  is unavailable.
- **Loopback connect no longer falsely demands Wi-Fi.** Wi-Fi presence is now
  read from the live interface table (`getifaddrs`) instead of
  `NWPathMonitor`, which reports unsatisfied once the VPN owns the default
  path. Wi-Fi is still required.
- The third writable tone file `StartDisclosure.caf` is now replaced too
  (skipped automatically on releases that do not ship it).
- Restore without a backup explains the language-change recovery path instead
  of failing with a generic "no backup" error.
- Removed the non-public-behavior disclaimer from the bottom of the home page.

### English / Added
- **Advanced settings** (About page): set a custom device IP for the loopback
  connection, and inspect the live network-interface table with tunnel/Wi-Fi
  state — self-diagnosis for the "connection refused / wrong subnet" reports.
- Runtime interface scan: tunnel dials now adapt to the actual network via
  `al_set_target_hosts` without any route probing.
- Localization hardened: two validation scripts keep the EN/zh-Hans catalogs
  in sync (identical keys, matching placeholders, no untranslated UI literals).

---

### 中文 / 变更
- **支持 iOS 18。** 最低系统要求由 iOS 27 降至 iOS 18.0，支持范围为
  **iOS/iPadOS 18.0 – 27.2 B2**，之后的版本无法支持。iOS 27 以下的系统
  不支持本机配对，请在电脑上用 [iloader](https://github.com/nab138/iloader) 或
  [idevice_pair](https://github.com/jkcoxson/idevice_pair) 生成配对文件后导入。
- **取消开关设计。** 首页改为两个独立操作：**静音录音提示音**，以及
  **备份原始提示音**（尚无完整备份时显示）或 **恢复原始提示音**。不再显示
  当前提示音状态——检测状态需要在部分 iOS 版本上不可靠的设备读取；操作
  成功后以弹窗提示。
- 首页版本行在软件版本号左侧显示当前系统版本，例如
  `iOS 27.1  AirBeep v2.5.1 (9)`（iPad 上显示 `iPadOS`）。
- 备份成为独立操作：可先备份再静音，原音始终可找回；按钮随后切换为恢复，
  自动备份说明位于该按钮下方。

### 中文 / 修复
- **airlift 读取偶发失败不再导致整个操作中断。** 每个提示音文件独立读取，
  失败仅跳过并记录日志；以写入通道的返回码为准，回读校验在无法读取时
  降级为日志记录。
- **回环连接不再误报"需要连接 Wi-Fi"。** Wi-Fi 状态改由实时接口表
  （`getifaddrs`）判断，不再使用在 VPN 接管默认路由后总报告不可用的
  `NWPathMonitor`。Wi-Fi 仍为必需条件。
- 同时替换第三个可写提示音文件 `StartDisclosure.caf`（未提供该文件的
  系统版本自动跳过）。
- 无备份时的恢复会明确指引"更改系统语言"恢复路径，不再报模糊的
  "无备份"错误。
- 删除首页底部"依赖非公开系统行为"的免责提示。

### 中文 / 新增
- **高级设置**（关于页）：可为回环连接设置自定义设备 IP，并查看带
  隧道/Wi-Fi 状态的实时网络接口列表，自行排查"连接被拒绝 / 网段不对"问题。
- 运行时接口扫描：通过 `al_set_target_hosts` 让隧道拨号适配实际网络，
  不做任何路由探测。
- 本地化加固：新增两个校验脚本保证中英文目录一致（键相同、占位符匹配、
  无未翻译界面文案）。

---

**Full Changelog**: [v2.4.1...v2.5.1](https://github.com/LinkPass888/AirBeep/compare/v2.4.1...v2.5.1)

## [2.4.1] - 2026-10-17

### English / Fixed
- Configure the native Airlift target once from `AIRLIFT_TARGET_HOST` so setup checks and tone operations share the configured LocalDevVPN peer.
- Complete the Lockdown heartbeat handshake before accessing network services. Keep the existing heartbeat client alive for each operation and abort its task when the tunnel is dropped, including cached-route connections.
- Rebuild the pinned native dependency with the file-read and heartbeat patch; retain checksum and exported-symbol verification.

### 中文 / 修复
- 支持通过构建设置配置 Airlift 连接地址，连接检查与提示音读写共用同一目标。
- 修复网络 Lockdown 路径缺少 heartbeat 导致服务连接被系统关闭的问题；保活仅限本次操作生命周期。

## [2.4.0] - 2026-10-10

> **English** — Release notes. | **中文** — 发行说明见下方中文版。

### English / Changed
- Removed the automatic tone-state check that ran at app launch. Some users saw
  a startup check get stuck and the switch stay disabled because the underlying
  airlift read could not finish on their iOS release. The app now restores the
  last known state from cache and performs no file access until the user flips
  the switch.
- If anything goes wrong with the tones, you can force the original system
  tones back by changing the system language on the device.

---

### 中文 / 变更
- 移除 app 启动时自动执行的提示音文件状态校验。此前部分用户会因启动校验
  卡住、开关一直处于灰色不可用状态——其根本原因是底层 airlift 读取在部分
  iOS 版本上无法完成。现在打开 app 不再做任何文件读取，改为从本地缓存恢复
  上次的状态，仅在用户拨动开关时才进行实际操作。
- 若提示音出现异常，可通过**更改系统语言**强制恢复为系统默认提示音。

---

**Full Changelog**: [v2.3.0...v2.4.0](https://github.com/LinkPass888/AirBeep/compare/v2.3.0...v2.4.0)

## [2.3.0] - 2026-10-09

> **English** — Release notes. | **中文** — 发行说明见下方中文版。

### English / Fixed
- **Xcode 27 build failure.** With `-default-isolation=MainActor`, `@escaping`
  closures can no longer implicitly reference `self`. The silence and restore
  operations now capture `self` explicitly, so the unsigned IPA builds again.
- **iOS 27.0.1 "AirTraffic did not recover"** on read: the airlift read probe
  now targets a non-empty payload and emits more diagnostic logging.

### English / Added
- Runtime log collection (`AirBeepLog`) with on-device export in the About page
  for easier troubleshooting.
- Manual pairing-file import via `UIDocumentPickerViewController` (`asCopy`),
  avoiding the sandbox security-scope read failure.
- Screen keeps awake and shows a prominent "do not exit the app" warning banner
  while a silence / restore operation is running.

### English / Security
- Removed the unused `BadQuery` vulnerability; only `airlift` is retained.

### English / Infrastructure
- Renamed the product from `placard` to `airbeep` across the project, scheme,
  bridging header, workflow, and scripts.
- Updated supported range to iOS/iPadOS 18.0 – 27.2 B2 (aligned with AirCard /
  AirliftSilence).

---

### 中文 / 已修复
- **修复 Xcode 27 构建失败**：由于 `-default-isolation=MainActor`，`@escaping`
  闭包不能再隐式引用 `self`。静音与恢复操作改为显式捕获 `self`，unsigned
  IPA 重新可以构建。
- **修复 iOS 27.0.1 "AirTraffic did not recover"**（读取时）：airlift 读取
  探针改为非空 payload，并增加诊断日志。

### 中文 / 新增
- **运行时日志采集**（`AirBeepLog`）+ 关于页一键导出，便于排查问题。
- **手动导入配对文件**：改用 `UIDocumentPickerViewController`（`asCopy`），
  规避沙盒安全作用域读取失败。
- **操作中屏幕常亮**，并显示醒目的"操作中请不要退出软件"提示横幅。

### 中文 / 安全
- 移除未使用的 `BadQuery` 漏洞，仅保留 `airlift`。

### 中文 / 基础设施
- 产品由 `placard` 更名为 `airbeep`（项目、scheme、bridging header、
  workflow、脚本全部同步）。
- 支持范围更新为 **iOS/iPadOS 18.0 – 27.2 B2**（与 AirCard / AirliftSilence
  对齐）。

---

**Full Changelog**: [v2.2.0...v2.3.0](https://github.com/LinkPass888/AirBeep/compare/v2.2.0...v2.3.0)