import Foundation

/// Supported system range follows the hotd0g sandbox escape: iOS/iPadOS 18.1
/// through 27.3 RC. The 27.3 RC reports the same version number as the release,
/// so 27.3.0 is accepted; anything later, including a 27.3.1 patch, is rejected.
enum SystemCompatibility {
    static var isSupported: Bool {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        guard version.majorVersion >= 18 else { return false }
        if version.majorVersion == 18 {
            return version.minorVersion >= 1
        }
        if version.majorVersion > 27 { return false }
        if version.majorVersion == 27 {
            if version.minorVersion < 3 { return true }
            return version.minorVersion == 3 && version.patchVersion == 0
        }
        return true
    }

    static var supportedRangeDescription: String {
        String(localized: "iOS/iPadOS 18.1–27.3 RC")
    }
}
