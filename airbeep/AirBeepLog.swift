import Foundation

/// Thread-safe runtime log collector.
///
/// The hotd0g shim calls its log callback from arbitrary threads, so writes
/// are guarded by a lock and the UI drains the buffer on demand.
final class AirBeepLog {
    static let shared = AirBeepLog()

    private let lock = NSLock()
    private var lines: [String] = []
    private let capacity = 1000

    private init() {}

    /// Append a line from any thread.
    func append(_ line: String) {
        lock.lock()
        defer { lock.unlock() }
        lines.append(line)
        if lines.count > capacity {
            lines.removeFirst(lines.count - capacity)
        }
    }

    /// Return all collected lines so far and clear the buffer.
    func drain() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        let out = lines
        lines.removeAll()
        return out
    }

    /// Return all collected lines without clearing.
    func snapshot() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return lines
    }

    /// Timestamped log text for exporting / sharing.
    func exportText() -> String {
        let stamp = ISO8601DateFormatter().string(from: Date())
        let body = snapshot().joined(separator: "\n")
        return "AirBeep log — \(stamp)\n----------------------------\n\(body)"
    }

    func clear() {
        lock.lock()
        defer { lock.unlock() }
        lines.removeAll()
    }
}

/// Non-capturing C callback so it can be passed to the hotd0g shim as a
/// function pointer. The shim calls it with a NUL-terminated message string.
private let hotd0gLogBridge: @convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>?) -> Void = { _, message in
    guard let message = message else { return }
    AirBeepLog.shared.append(String(cString: message))
}

extension AirBeepLog {
    /// Installs the shim's diagnostic logger. Called once at launch.
    /// `@convention(c)` function types are Sendable, so this can be nonisolated
    /// and installed from the app's main actor.
    nonisolated static func installHotd0gLogger() {
        hd_set_logger(hotd0gLogBridge)
    }
}
