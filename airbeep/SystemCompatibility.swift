import Foundation

/// Supported system range follows the hotd0g sandbox escape: iOS/iPadOS 18.1
/// through 27.3 RC. The 27.3 RC reports the same version number as the release,
/// so 27.3.x is accepted and 27.4 and later are rejected.
enum SystemCompatibility {
    static var isSupported: Bool {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        guard version.majorVersion >= 18 else { return false }
        if version.majorVersion == 18 {
            return version.minorVersion >= 1
        }
        if version.majorVersion > 27 { return false }
        if version.majorVersion == 27 {
            return version.minorVersion <= 3
        }
        return true
    }

    static var supportedRangeDescription: String {
        String(localized: "iOS/iPadOS 18.1–27.3 RC")
    }
}
