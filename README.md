# AirBeep

> 🌍 **Languages:** English | [简体中文 (Simplified Chinese)](./README_zh-CN.md)

AirBeep is an iOS utility that silences the built-in call-recording disclosure tones. Back up the original tones first, then silence the start and stop sounds with equal-length silence, and restore the originals from the backup whenever you want.


## Features

- Separate actions: back up the original tones, silence them, and restore them — no ambiguous switch state.
- The originals can be backed up before any change; the backup is kept and never overwritten.
- File read-back verification after every write.
- One-tap restoration from the local backup.
- English and Simplified Chinese UI.

## How it works

AirBeep uses the hotd0g sandbox escape to obtain access to the tone directory through the VoiceShortcuts XPC service, then reads and writes these system files directly:

- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosureWithTone.m4a`
- `/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosure.caf` (not shipped on every iOS release — skipped when absent)
- `/private/var/mobile/Library/CallServices/Greetings/default/StopDisclosure.caf`

The replacement files are based on the silent assets from AirliftSilence and keep the original durations. Backups are stored in the app's Documents directory under `AirBeepBackups`.

## Requirements

- A physical iPhone or iPad running one of the supported iOS/iPadOS releases:
  - **iOS/iPadOS 18.1 – 27.3 RC** — later versions are not supported.
- Xcode 27 or newer for local builds.
- The provided GitHub Actions workflow builds an unsigned IPA in the cloud.

> AirBeep relies on non-public system behavior. Compatibility can change between iOS releases. Removing a recording disclosure can affect whether another party is notified that a call is being recorded. Use the app only where permitted by local law and with the required consent.

## Build

Open `airbeep.xcodeproj`, select the `airbeep` target, set your signing team, and build to a physical device.

For an unsigned IPA, run the `Release unsigned IPA` workflow in GitHub Actions. The artifact is named `airbeep-v<version>-unsigned.ipa`.

## Credits

- [AirliftSilence](https://github.com/YiHoooong/AirliftSilence) for the silent tone assets and replacement research.
- [hotd0g](https://github.com/lostfnm/hotd0g) by Simon Münch (lostfnm) for the sandbox escape used to access the tone files.
- [Placard](https://github.com/frs0n/placard) contributors for the original iOS project structure.

## License

AirBeep is released under the [GNU General Public License v3.0](LICENSE).
