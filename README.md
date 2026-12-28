<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset=".github/images/icon-rounded-dark.svg"><source media="(prefers-color-scheme: light)" srcset=".github/images/icon-rounded-light.svg"><img src=".github/images/icon-rounded-light.svg" width="128" alt="AirBeep"></picture>
</p>

<h1 align="center">AirBeep</h1>

<p align="center">
  <b>Silence the call-recording disclosure tones</b><br>
  backed up automatically, restorable anytime
</p>

<p align="center">
  <a href="https://github.com/LinkPass888/AirBeep/stargazers"><img src="https://img.shields.io/github/stars/LinkPass888/AirBeep?label=stars&color=0070F0" alt="Stars"></a>
  <img src="https://img.shields.io/badge/iOS-26.0%20%E2%80%93%2027.4%20Beta%201-F04030" alt="iOS 26.0 – 27.4 Beta 1">
  <a href="./LICENSE"><img src="https://img.shields.io/github/license/LinkPass888/AirBeep?label=license&color=101020" alt="License"></a>
</p>

<p align="center">
  <b>English</b> · <a href="./README_zh-CN.md">简体中文</a>
</p>


## ✨ Features

- Two switches on the home screen: **Silence recording tones** and **Lock cache**.
- The current tone and lock state are detected automatically on launch and when returning to the foreground; the switches always show the real state.
- The originals are backed up automatically before the first change; turning the silence switch off restores them from the backup.
- File read-back verification after every write.
- Built-in log viewer (About page) with error highlighting, an errors-only filter, and export, so failures can be attributed to the signature, the system, or AirBeep.
- Dark app icon that follows the system appearance.
- English and Simplified Chinese UI.

## ⚙️ How it works

AirBeep uses the hotd0g sandbox escape to obtain access to the tone directory through the VoiceShortcuts XPC service, then reads and writes these system files directly:

- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosureWithTone.m4a`
- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosure.caf` (not shipped on every iOS release — skipped when absent)
- `/private/var/mobile/Library/CallServices/Greetings/default/StopDisclosure.caf`

The replacement files are based on the silent assets from AirliftSilence and keep the original durations. Backups are stored in the app's Documents directory under `AirBeepBackups`.

## 🔒 Locking the cache (experimental)

The **Lock cache** switch marks the tone files as immutable, which is meant to keep the system from replacing the tones that are currently in place. After locking, changing the system language will not restore the original tones either.

- Locking is a manual step; silencing the tones never locks them.
- While locked, silencing and restoring are refused until you unlock.
- **Always unlock the cache before uninstalling the app.**

## 📋 Requirements

- A physical iPhone or iPad running one of the supported iOS/iPadOS releases:
  - **iOS/iPadOS 26.0 – 27.4 Beta 1** — later versions are untested, but not blocked.
- **iCloud Drive must be turned on** for the system Files app. AirBeep reaches the tone files through an iCloud Drive path, so with iCloud Drive off every operation fails.
- Xcode 27 or newer for local builds.
- The provided GitHub Actions workflow builds an unsigned IPA in the cloud.

> AirBeep relies on non-public system behavior. Compatibility can change between iOS releases. Removing a recording disclosure can affect whether another party is notified that a call is being recorded. Use the app only where permitted by local law and with the required consent.

## 🔨 Build

Open `airbeep.xcodeproj`, select the `airbeep` target, set your signing team, and build to a physical device.

For an unsigned IPA, run the `Release unsigned IPA` workflow in GitHub Actions. The artifact is named `airbeep-v<version>-unsigned.ipa`.

## 🙏 Credits

- [AirliftSilence](https://github.com/YiHoooong/AirliftSilence) for the silent tone assets and replacement research.
- [hotd0g](https://github.com/lostfnm/hotd0g) by Simon Münch (lostfnm) for the sandbox escape used to access the tone files.
- [WCLab](https://github.com/huami1314/WCLab) for reference implementation and research.

## 📄 License

AirBeep is released under the [GNU General Public License v3.0](LICENSE).
