import Foundation

/// Supported range: iOS/iPadOS 26.0 through 27.3 RC. Only the 26.0 floor
/// is enforced; later versions are not blocked, so anyone who wants to
/// try them can.
enum SystemCompatibility {
    static var isSupported: Bool {
        ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26
    }

    static var supportedRangeDescription: String {
        String(localized: "iOS/iPadOS 26.0–27.3 RC")
    }
}
