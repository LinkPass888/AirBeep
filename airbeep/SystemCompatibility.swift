import Foundation

/// The advertised supported range follows the hotd0g sandbox escape:
/// iOS/iPadOS 18.1 through 27.3 RC. Only the 18.1 floor is enforced; later
/// versions are not blocked, so anyone who wants to try them can.
enum SystemCompatibility {
    static var isSupported: Bool {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        if version.majorVersion == 18 {
            return version.minorVersion >= 1
        }
        return version.majorVersion > 18
    }

    static var supportedRangeDescription: String {
        String(localized: "iOS/iPadOS 18.1–27.3 RC")
    }
}
