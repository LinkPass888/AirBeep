import SwiftUI
import UIKit

struct AirBeepRootView: View {
    @StateObject private var service = CallRecordingToneService.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var showingAbout = false
    @State private var showingLog = false
    @State private var confirmingLock = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    if let successMessage = service.successMessage {
                        successBanner(message: successMessage)
                    }
                    if !service.isBusy, service.toneSilenced == nil,
                       let failure = service.detectionFailure {
                        detectionFailureBanner(message: failure)
                    }
                    controls
                    details
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("AirBeep")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAbout = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    .accessibilityLabel("About")
                }
            }
        }
        .onAppear {
            service.refresh()
            service.checkSignature()
            Task { await service.refreshDeviceState() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await service.refreshDeviceState() }
            }
        }
        .sheet(isPresented: $showingAbout) {
            AirBeepAboutView()
        }
        .sheet(isPresented: $showingLog) {
            NavigationStack { AirBeepLogView() }
        }
        .alert(
            "Operation Failed",
            isPresented: Binding(
                get: { service.lastError != nil },
                set: { presented in
                    if !presented {
                        service.clearError()
                    }
                }
            )
        ) {
            Button("OK") {
                service.clearError()
            }
        } message: {
            Text(service.lastError ?? "")
        }
        .alert(
            "May Not Work",
            isPresented: Binding(
                get: { service.signingWarning != nil },
                set: { presented in
                    if !presented {
                        service.clearSigningWarning()
                    }
                }
            )
        ) {
            Button("OK") {
                service.clearSigningWarning()
            }
        } message: {
            Text(service.signingWarning ?? "")
        }
        .alert(
            "Lock Tone Files?",
            isPresented: $confirmingLock
        ) {
            Button("Lock", role: .destructive) {
                Task { await service.lockTones() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Locking keeps the system from replacing the current tones. After locking, changing the system language will not restore the original tones either. Unlock first to silence or restore the tones.")
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.orange.gradient)
                    .frame(width: 64, height: 64)
                Image(systemName: "waveform.badge.mic")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Call Recording Tone")
                    .font(.title3.bold())
                Text("Silence the call-recording disclosure tones and restore the originals at any time.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(verbatim: versionLine)
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.tertiary)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// System version, then app name plus version, e.g.
    /// `iOS 27.3  AirBeep v3.0.0 (11)`.
    private var versionLine: String {
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let platform = UIDevice.current.userInterfaceIdiom == .pad ? "iPadOS" : "iOS"
        let systemText = "\(platform) \(system.majorVersion).\(system.minorVersion).\(system.patchVersion)"
        return "\(systemText)  AirBeep v\(appVersion)"
    }

    /// Marketing version plus build number, e.g. `3.0.0 (11)`.
    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        guard !version.isEmpty else { return build }
        guard !build.isEmpty else { return version }
        return "\(version) (\(build))"
    }

    private func successBanner(message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text(message)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                service.clearSuccess()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Dismiss")
        }
        .padding(14)
        .background(Color.green.opacity(0.12), in: .rect(cornerRadius: 16))
    }

    private func detectionFailureBanner(message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Could not detect the current tone state, so the switches are unavailable.", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
            if message.contains("carrier bookmark") {
                Text("Please turn on iCloud Drive for the Files app, then try again.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Button("View Log") { showingLog = true }
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.orange.opacity(0.12), in: .rect(cornerRadius: 16))
    }

    /// Every tone control in one card: the silence switch and the file-lock switch. The
    /// switches follow the state read from the device; while that state is
    /// unknown or an operation is running they are disabled rather than
    /// showing a guessed position.
    private var controls: some View {
        VStack(spacing: 0) {
            controlRow(
                icon: "speaker.slash.fill",
                tint: .orange,
                title: "Silence recording tones",
                subtitle: silenceSubtitle
            ) {
                Toggle("Silence recording tones", isOn: silenceBinding)
                    .labelsHidden()
                    .tint(.orange)
                    .disabled(service.isBusy || service.toneSilenced == nil || service.toneFilesLocked == true)
            }

            Divider().padding(.leading, 44)

            controlRow(
                icon: service.toneFilesLocked == true ? "lock.fill" : "lock.open.fill",
                tint: .red,
                title: "Lock tone files",
                subtitle: lockSubtitle
            ) {
                Toggle("Lock tone files", isOn: lockBinding)
                    .labelsHidden()
                    .tint(.red)
                    .disabled(service.isBusy || service.toneFilesLocked == nil)
            }
        }
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
        .overlay {
            if service.isBusy {
                ProgressView()
                    .padding(10)
                    .background(.thinMaterial, in: .circle)
            }
        }
    }

    private var silenceBinding: Binding<Bool> {
        Binding(
            get: { service.toneSilenced ?? false },
            set: { silenced in
                Task {
                    if silenced {
                        await service.applySilentTone()
                    } else {
                        await service.restoreSystemTone()
                    }
                }
            }
        )
    }

    private var lockBinding: Binding<Bool> {
        Binding(
            get: { service.toneFilesLocked ?? false },
            set: { locked in
                if locked {
                    // Locking is destructive enough to confirm first; the
                    // switch itself only moves once the state is read back.
                    confirmingLock = true
                } else {
                    Task { await service.unlockTones() }
                }
            }
        )
    }

    private var silenceSubtitle: String {
        if service.toneFilesLocked == true {
            return String(localized: "Locked. Unlock the tone files before changing the tones.")
        }
        switch service.toneSilenced {
        case .some(true):
            return String(localized: "The recording tones are silenced on this device.")
        case .some(false):
            return String(localized: "The original recording tones are still in place.")
        case .none:
            return String(localized: "Status unknown. Reopen AirBeep to detect it again.")
        }
    }

    private var lockSubtitle: String {
        switch service.toneFilesLocked {
        case .some(true):
            return String(localized: "The tone files are locked.")
        case .some(false):
            return String(localized: "The tone files are not locked.")
        case .none:
            return String(localized: "Status unknown. Reopen AirBeep to detect it again.")
        }
    }

    private func controlRow<Trailing: View>(
        icon: String,
        tint: Color,
        title: LocalizedStringKey,
        subtitle: String,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 12) {
            rowIcon(icon, tint: tint)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            trailing()
        }
        .padding(.vertical, 12)
    }

    private func rowIcon(_ systemName: String, tint: Color) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(tint.gradient, in: .rect(cornerRadius: 8))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Original tones are backed up before the first change.", systemImage: "archivebox")
            Label("Start and stop sounds are replaced with equal-length silence.", systemImage: "waveform.slash")
            Label(
                "The periodic tone during a long recording lives on the read-only system volume and cannot be replaced.",
                systemImage: "bell.slash"
            )
            Label("Always unlock the cache before uninstalling the app.", systemImage: "lock.open")
            Label("Please turn on iCloud Drive for the Files app.", systemImage: "icloud")
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    AirBeepRootView()
}
