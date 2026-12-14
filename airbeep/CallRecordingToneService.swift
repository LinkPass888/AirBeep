import Combine
import Foundation

enum CallRecordingToneError: LocalizedError {
    case unsupported
    case xpcUnavailable(String)
    case accessUnavailable(String)
    case toneReadFailed(String, String)
    case toneWriteFailed(String, String)
    case missingTone(String)
    case missingBackup
    case invalidToneBundle
    case verificationFailed(String)
    case languageRestoreRequired
    case fileLockFailed(String, String)
    case toneFilesLocked

    var errorDescription: String? {
        switch self {
        case .unsupported:
            String(localized: "This device or system version is not supported.")
        case .xpcUnavailable(let reason):
            String(format: String(localized: "The system service that grants access to the recording tones is unavailable: %@. The service may not be ready yet, or the connection was refused."), reason)
        case .accessUnavailable(let reason):
            String(format: String(localized: "Could not obtain access to the recording tone files: %@"), reason)
        case .toneReadFailed(let name, let reason):
            String(format: String(localized: "Could not read %@: %@"), name, reason)
        case .toneWriteFailed(let name, let reason):
            String(format: String(localized: "Could not write %@: %@"), name, reason)
        case .missingTone(let name):
            String(format: String(localized: "Missing system tone: %@"), name)
        case .missingBackup:
            String(localized: "No original tone backup is available.")
        case .invalidToneBundle:
            String(localized: "The bundled silent tones are missing.")
        case .verificationFailed(let name):
            String(format: String(localized: "Could not verify %@ after writing."), name)
        case .languageRestoreRequired:
            String(localized: "The original tones were not backed up before they were replaced. Change the system language once (Settings › General › Language & Region) to force iOS to regenerate the original tones, then reopen AirBeep.")
        case .fileLockFailed(let name, let reason):
            String(format: String(localized: "Could not change the lock on %@: %@"), name, reason)
        case .toneFilesLocked:
            String(localized: "The tone files are locked. Unlock them before silencing or restoring the tones.")
        }
    }
}

/// Records whether the current silent tones were applied without a complete
/// original backup. The system regenerates the original disclosure tones when
/// the system language changes, so that remains the documented recovery path;
/// this flag only makes the restore flow explain it instead of pretending a
/// backup exists.
private enum ToneBackupStateCache {
    private static let key = "CallRecordingToneSilencedWithoutBackup"

    static func load() -> Bool {
        UserDefaults.standard.bool(forKey: key)
    }

    static func save(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: key)
    }
}

@MainActor
final class CallRecordingToneService: ObservableObject {
    static let shared = CallRecordingToneService()

    /// Whether a complete original-tone backup exists on disk. The backup is
    /// taken automatically before the first change; this only tracks whether
    /// a later restore can rely on it.
    @Published private(set) var backupReady = false
    @Published private(set) var isBusy = false
    @Published private(set) var lastError: String?
    /// Set when an operation finished successfully; the view shows it as a
    /// dismissible banner above the controls.
    @Published private(set) var successMessage: String?
    /// `nil` until the device was last asked, `true` when at least one tone
    /// file carried the user-immutable flag at that time. Drives the
    /// home-screen lock switch; refreshed with the tone state.
    @Published private(set) var toneFilesLocked: Bool?
    /// `nil` until the tones were last read from the device, `true` when
    /// every readable tone is the bundled silence. Drives the home-screen
    /// silence switch, so it is refreshed quietly when the home screen
    /// appears and after every operation that knows the outcome.
    @Published private(set) var toneSilenced: Bool?
    /// Why the last automatic detection failed, shown on the home screen
    /// so greyed-out switches explain themselves. Cleared on success.
    @Published private(set) var detectionFailure: String?
    /// Set when the signed application-identifier does not end with this app's
    /// bundle id. siriactionsd checks exactly that and refuses the connection,
    /// which otherwise looks like a broken system service. Only a warning:
    /// nothing is blocked, because a wildcard profile can still work.
    @Published private(set) var signingWarning: String?

    private struct ToneFile {
        let name: String
        let systemPath: String
        let backupName: String
        let resourceName: String
        let resourceExtension: String
        /// Not shipped on every iOS release; a missing or unreadable optional
        /// tone never blocks an operation.
        let optional: Bool
    }

    private let files = [
        ToneFile(
            name: "StartDisclosureWithTone.m4a",
            systemPath: "/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosureWithTone.m4a",
            backupName: "StartDisclosureWithTone.m4a",
            resourceName: "AirBeepStartSilence",
            resourceExtension: "m4a",
            optional: false
        ),
        ToneFile(
            name: "StartDisclosure.caf",
            systemPath: "/private/var/mobile/Library/CallServices/Greetings/default/StartDisclosure.caf",
            backupName: "StartDisclosure.caf",
            resourceName: "AirBeepStartSilence",
            resourceExtension: "caf",
            optional: true
        ),
        ToneFile(
            name: "StopDisclosure.caf",
            systemPath: "/private/var/mobile/Library/CallServices/Greetings/default/StopDisclosure.caf",
            backupName: "StopDisclosure.caf",
            resourceName: "AirBeepStopSilence",
            resourceExtension: "caf",
            // Absent on some iOS 27 devices, or replaced by a directory
            // by other tools; never blocks silencing (Facet v0.2.3).
            optional: true
        )
    ]

    private var backupDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appending(path: "AirBeepBackups", directoryHint: .isDirectory)
    }

    private init() {}

    /// Refreshes what can be known without touching the device.
    ///
    /// The current tone is deliberately *not* detected here: that needs a device
    /// read, which is only performed through the manual status check. Only the
    /// backup state is refreshed, which is a plain Documents folder check.
    func refresh() {
        guard !isBusy else { return }
        refreshBackupState()
        lastError = nil
        successMessage = nil
        AirBeepLog.shared.append("refresh: backupReady = \(backupReady)")
    }

    /// Reads the current tone and lock state without alerting, so the
    /// home-screen switches can show the real state. A failed read only
    /// leaves the state unknown until the next automatic check.
    func refreshDeviceState() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            try ensureSupported()
            toneFilesLocked = try? await readToneLockState()
            let current = try await readTonesTolerant()
            let silent = try silentTones()
            toneSilenced = Self.tones(current, equal: silent, requireAll: false)
            detectionFailure = nil
            AirBeepLog.shared.append(
                "refreshDeviceState: silenced=\(String(describing: toneSilenced)) locked=\(String(describing: toneFilesLocked))"
            )
        } catch {
            detectionFailure = error.localizedDescription
            AirBeepLog.shared.append("refreshDeviceState: failed (\(error.localizedDescription))")
        }
    }

    func clearError() {
        lastError = nil
    }

    private static let signingWarningShownKey = "SigningWarningShown"

    /// Checks the signature on every launch and logs the result. The alert is
    /// shown once per install only: a mismatch persists until the app is
    /// re-signed, so repeating it on every launch would only get in the way.
    /// Nothing is blocked either way.
    func checkSignature() {
        guard signingWarning == nil else { return }
        let info = hd_signing_info() as? [String: Any] ?? [:]
        let mismatch = (info["bundleMismatch"] as? NSNumber)?.boolValue ?? false
        let appID = info["applicationIdentifier"] as? String ?? "-"
        let bundleID = info["bundleIdentifier"] as? String ?? "-"
        AirBeepLog.shared.append("signing: appid=\(appID) bundle=\(bundleID) match=\(mismatch ? "no" : "yes")")
        guard mismatch else { return }
        AirBeepLog.shared.append(
            "signing: the helper service compares the signed app id with the bundle id and may refuse the connection"
        )
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.signingWarningShownKey) else { return }
        defaults.set(true, forKey: Self.signingWarningShownKey)
        signingWarning = String(
            localized: "The certificate's application-identifier does not match the app's bundle identifier, so AirBeep may not work."
        )
    }

    func clearSigningWarning() {
        signingWarning = nil
    }

    func clearSuccess() {
        successMessage = nil
    }

    func applySilentTone() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        AirBeepLog.shared.append("applySilentTone: start")

        do {
            try ensureSupported()
            try await ensureTonesUnlocked()

            let current = try await readTonesTolerant()
            let silent = try silentTones()
            if Self.tones(current, equal: silent, requireAll: true) {
                // Already silent. Reported as success without a write, and
                // without touching ToneBackupStateCache: nothing was
                // replaced in this run.
                self.refreshBackupState()
                toneSilenced = true
                self.finishSuccess(
                    String(localized: "The recording tones are already silent.")
                )
                AirBeepLog.shared.append("applySilentTone: already silent")
                return
            }

            try self.ensureBackup(current)
            self.refreshBackupState()
            let haveBackup = self.backupReady
            AirBeepLog.shared.append(
                "applySilentTone: backup complete=\(haveBackup), writing silence"
            )
            if !haveBackup {
                // Reading a required tone failed and it was never backed up.
                // Proceed anyway: iOS regenerates the original disclosure
                // tones when the system language changes, which stays the
                // documented recovery path (see restoreSystemTone).
                AirBeepLog.shared.append(
                    "applySilentTone: no complete backup; language change remains the recovery path"
                )
            }

            do {
                let verified = try await self.writeTones(self.skippingUnreadableOptional(silent, current: current))
                ToneBackupStateCache.save(!haveBackup)
                toneSilenced = verified ? true : nil
                if verified {
                    self.finishSuccess(
                        haveBackup
                            ? String(localized: "The recording tones were silenced.")
                            : String(localized: "The recording tones were silenced, but the originals could not be fully backed up. Change the system language once to get them back.")
                    )
                } else {
                    // The write succeeded but the read-back could not
                    // confirm it. Say so instead of claiming a verified
                    // success, and point at the manual check.
                    self.finishSuccess(
                        String(localized: "The silence was written, but the result could not be verified automatically. Reopen AirBeep to confirm.")
                    )
                }
                AirBeepLog.shared.append("applySilentTone: success")
            } catch {
                try? await self.writeTones(current)
                throw error
            }
        } catch {
            self.reportOperationError(error)
        }
    }

    func restoreSystemTone() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        AirBeepLog.shared.append("restoreSystemTone: start")

        do {
            try ensureSupported()
            try await ensureTonesUnlocked()

            let current = try await readTonesTolerant()
            let silent = try silentTones()
            let backups = try? self.readBackupsTolerant()

            guard let backups, self.isCompleteRequiredBackup(backups) else {
                // No usable backup. If we never silenced without one, the
                // tones were never changed and are already original.
                guard ToneBackupStateCache.load() else {
                    toneSilenced = false
                    self.refreshBackupState()
                    self.finishSuccess(
                        String(localized: "The original recording tones are already in place.")
                    )
                    AirBeepLog.shared.append("restoreSystemTone: no backup, already original")
                    return
                }
                // We silenced without a backup. A readable tone that is not
                // the bundled silence means iOS already regenerated the
                // original disclosure audio.
                if !Self.tones(current, equal: silent, requireAll: false) {
                    toneSilenced = false
                    ToneBackupStateCache.save(false)
                    self.refreshBackupState()
                    self.finishSuccess(
                        String(localized: "The original recording tones were restored.")
                    )
                    AirBeepLog.shared.append("restoreSystemTone: originals already regenerated")
                    return
                }
                toneSilenced = true
                throw CallRecordingToneError.languageRestoreRequired
            }

            if Self.tones(current, equal: backups, requireAll: true) {
                toneSilenced = false
                ToneBackupStateCache.save(false)
                self.refreshBackupState()
                self.finishSuccess(
                    String(localized: "The original recording tones are already in place.")
                )
                AirBeepLog.shared.append("restoreSystemTone: already original")
                return
            }

            do {
                AirBeepLog.shared.append("restoreSystemTone: writing original from backup")
                try await writeTones(skippingUnreadableOptional(backups, current: current))
                toneSilenced = false
                ToneBackupStateCache.save(false)
                self.refreshBackupState()
                self.finishSuccess(
                    String(localized: "The original recording tones were restored.")
                )
                AirBeepLog.shared.append("restoreSystemTone: success")
            } catch {
                try? await self.writeTones(current)
                throw error
            }
        } catch {
            reportOperationError(error)
        }
    }

    // MARK: - File lock

    /// Sets the user-immutable flag on every tone file present. When a file
    /// cannot be locked, the files locked so far are unlocked again so the
    /// tones are never left half locked.
    func lockTones() async {
        await setToneLock(locked: true)
    }

    func unlockTones() async {
        await setToneLock(locked: false)
    }

    private func setToneLock(locked: Bool) async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        AirBeepLog.shared.append("setToneLock: start locked=\(locked)")

        do {
            try ensureSupported()
            try await applyToneLock(locked)
            toneFilesLocked = try await readToneLockState()
            finishSuccess(
                locked
                    ? String(localized: "The immutable flag was set on the tone files.")
                    : String(localized: "The immutable flag was cleared on the tone files.")
            )
            AirBeepLog.shared.append("setToneLock: success locked=\(locked)")
        } catch {
            reportOperationError(error)
        }
    }

    private func applyToneLock(_ locked: Bool) async throws {
        var changed: [ToneFile] = []
        do {
            for file in files {
                do {
                    try await Hotd0gToneTransport.shared.setLocked(
                        path: file.systemPath,
                        locked: locked,
                        displayName: file.name
                    )
                    changed.append(file)
                } catch CallRecordingToneError.missingTone where file.optional {
                    AirBeepLog.shared.append("setToneLock: optional tone \(file.name) is absent")
                }
            }
        } catch {
            if locked {
                // Undo the partial lock so the tones are not half locked.
                for file in changed {
                    try? await Hotd0gToneTransport.shared.setLocked(
                        path: file.systemPath,
                        locked: false,
                        displayName: file.name
                    )
                }
            }
            toneFilesLocked = (try? await readToneLockState()) ?? toneFilesLocked
            throw error
        }
    }

    /// Whether any tone file carries the user-immutable flag.
    private func readToneLockState() async throws -> Bool {
        var anyLocked = false
        for file in files {
            do {
                if try await Hotd0gToneTransport.shared.isLocked(
                    path: file.systemPath,
                    displayName: file.name
                ) {
                    anyLocked = true
                }
            } catch CallRecordingToneError.missingTone where file.optional {
                continue
            }
        }
        return anyLocked
    }

    /// Refuses to write while any tone file is locked. The state is read from
    /// the device first, so the button labels follow the real flag.
    private func ensureTonesUnlocked() async throws {
        let locked = try await readToneLockState()
        toneFilesLocked = locked
        if locked { throw CallRecordingToneError.toneFilesLocked }
    }

    private func refreshBackupState() {
        backupReady = hasCompleteRequiredBackup()
    }

    private func finishSuccess(_ message: String) {
        lastError = nil
        successMessage = message
    }

    private func reportOperationError(_ error: Error) {
        lastError = error.localizedDescription
        successMessage = nil
        AirBeepLog.shared.append("operation error: \(error.localizedDescription)")
    }

    private func ensureSupported() throws {
        guard SystemCompatibility.isSupported else {
            throw CallRecordingToneError.unsupported
        }
    }

    // MARK: - Reading

    /// Reads every disclosure tone, one file at a time. A failed read never
    /// aborts a partial result — the entry is `nil` and the caller decides how
    /// to proceed (optional tone absent, backup fallback, or language-change
    /// recovery). When *no* tone could be read the operation cannot reason
    /// about the device at all, so the first error is thrown instead.
    private func readTonesTolerant() async throws -> [Data?] {
        var tones: [Data?] = []
        tones.reserveCapacity(files.count)
        var firstError: Error?

        for file in files {
            do {
                tones.append(
                    try await Hotd0gToneTransport.shared.read(
                        path: file.systemPath,
                        displayName: file.name
                    )
                )
            } catch {
                if firstError == nil { firstError = error }
                if file.optional {
                    AirBeepLog.shared.append(
                        "readTones: optional tone \(file.name) unavailable (\(error.localizedDescription))"
                    )
                } else {
                    AirBeepLog.shared.append(
                        "readTones: \(file.name) could not be read (\(error.localizedDescription)); continuing"
                    )
                }
                tones.append(nil)
            }
        }

        if tones.allSatisfy({ $0 == nil }), let firstError {
            throw firstError
        }
        return tones
    }

    /// Element-wise comparison of tone arrays. `nil` entries (unread tone or
    /// missing backup) count as "not equal" so the operation errs on the side
    /// of writing. With `requireAll` the comparison only matches when every
    /// entry is present and equal.
    private static func tones(_ lhs: [Data?], equal rhs: [Data?], requireAll: Bool) -> Bool {
        guard lhs.count == rhs.count else { return false }
        for (l, r) in zip(lhs, rhs) {
            switch (l, r) {
            case (nil, _), (_, nil):
                if requireAll { return false }
            case let (l?, r?):
                guard l == r else { return false }
            }
        }
        return true
    }

    // MARK: - Silent assets & backups

    private func silentTones() throws -> [Data?] {
        try files.map { file in
            guard let url = resourceURL(for: file) else {
                throw CallRecordingToneError.invalidToneBundle
            }
            return try Data(contentsOf: url)
        }
    }

    private func resourceURL(for file: ToneFile) -> URL? {
        let bundle = Bundle.main
        return bundle.url(forResource: file.resourceName, withExtension: file.resourceExtension)
            ?? bundle.url(
                forResource: file.resourceName,
                withExtension: file.resourceExtension,
                subdirectory: "Resources"
            )
            ?? bundle.url(
                forResource: file.resourceName,
                withExtension: file.resourceExtension,
                subdirectory: "SilentTones"
            )
    }

    /// Saves a backup for every tone that was read successfully and does not
    /// already have one. Existing backups are never overwritten, and entries
    /// that are already the bundled silence are not stored as "originals".
    private func ensureBackup(_ current: [Data?]) throws {
        let silent = try silentTones()
        try FileManager.default.createDirectory(
            at: backupDirectory,
            withIntermediateDirectories: true
        )
        for (index, file) in files.enumerated() {
            guard let data = current.indices.contains(index) ? current[index] : nil else { continue }
            let url = backupURL(for: file)
            guard !FileManager.default.fileExists(atPath: url.path) else { continue }
            if let silentData = silent[index], data == silentData {
                AirBeepLog.shared.append("ensureBackup: \(file.name) is already silence, not backed up")
                continue
            }
            try data.write(to: url, options: .atomic)
            AirBeepLog.shared.append("ensureBackup: saved \(file.name)")
        }
    }

    /// Loads the backup for every tone; `nil` where no backup exists.
    private func readBackupsTolerant() throws -> [Data?] {
        try files.map { file in
            let url = backupURL(for: file)
            guard FileManager.default.fileExists(atPath: url.path) else {
                return nil
            }
            return try Data(contentsOf: url)
        }
    }

    /// A backup is usable when every required tone has a non-empty copy.
    private func isCompleteRequiredBackup(_ backups: [Data?]) -> Bool {
        guard backups.count == files.count else { return false }
        return zip(files, backups).allSatisfy { file, data in
            file.optional || (data?.isEmpty == false)
        }
    }

    private func hasCompleteRequiredBackup() -> Bool {
        guard let backups = try? readBackupsTolerant() else { return false }
        return isCompleteRequiredBackup(backups)
    }

    private func backupURL(for file: ToneFile) -> URL {
        backupDirectory.appending(path: file.backupName)
    }

    /// Drops entries for optional tones that could not be read (absent,
    /// or replaced by a directory): writing to those paths would either
    /// invent a tone the system never shipped or fail on the directory
    /// and roll back the whole operation.
    private func skippingUnreadableOptional(_ tones: [Data?], current: [Data?]) -> [Data?] {
        zip(files, tones).enumerated().map { index, pair in
            let (file, data) = pair
            guard file.optional, index < current.count, current[index] == nil else {
                return data
            }
            AirBeepLog.shared.append(
                "writeTones: skipping unreadable optional tone \(file.name)"
            )
            return nil
        }
    }

    // MARK: - Writing

    /// Writes the given tones (aligned with `files`; `nil` entries are
    /// skipped) one file at a time, then reads them back and compares.
    ///
    /// Returns `true` when every expected tone was re-read and matched. A
    /// `false` return means the re-read was unavailable, not that the write
    /// failed; the caller picks the corresponding success wording.
    @discardableResult
    private func writeTones(_ tones: [Data?]) async throws -> Bool {
        var wroteAny = false
        for (file, data) in zip(files, tones) {
            guard let data else { continue }
            try await Hotd0gToneTransport.shared.write(
                path: file.systemPath,
                data: data,
                displayName: file.name
            )
            wroteAny = true
        }
        guard wroteAny else { return true }

        let verified: [Data?]
        do {
            verified = try await readTonesTolerant()
        } catch {
            // The write itself succeeded; only the read-back is unavailable
            // (for example because the access connection dropped). Report it
            // as unverified instead of turning a successful write into a
            // failure that would trigger a rollback.
            AirBeepLog.shared.append(
                "writeTones: could not re-read the tones to verify (\(error.localizedDescription))"
            )
            return false
        }
        var allVerified = true
        for (index, file) in files.enumerated() {
            guard let expected = tones.indices.contains(index) ? tones[index] : nil else { continue }
            guard verified.indices.contains(index), let actual = verified[index] else {
                AirBeepLog.shared.append(
                    "writeTones: could not re-read \(file.name) to verify the write"
                )
                allVerified = false
                continue
            }
            guard actual == expected else {
                throw CallRecordingToneError.verificationFailed(file.name)
            }
        }
        return allVerified
    }
}
