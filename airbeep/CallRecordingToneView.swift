import SwiftUI
import UIKit

struct AirBeepRootView: View {
    @StateObject private var service = CallRecordingToneService.shared
    @State private var showingAbout = false
    @State private var confirmingLock = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    toneActions
                    fileLock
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
        }
        .sheet(isPresented: $showingAbout) {
            AirBeepAboutView()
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
            "Done",
            isPresented: Binding(
                get: { service.successMessage != nil },
                set: { presented in
                    if !presented {
                        service.clearSuccess()
                    }
                }
            )
        ) {
            Button("OK") {
                service.clearSuccess()
            }
        } message: {
            Text(service.successMessage ?? "")
        }
        .alert(
            "Tone Status",
            isPresented: Binding(
                get: { service.verificationMessage != nil },
                set: { presented in
                    if !presented {
                        service.clearVerification()
                    }
                }
            )
        ) {
            Button("OK") {
                service.clearVerification()
            }
        } message: {
            Text(service.verificationMessage ?? "")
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
            Text("Locking marks the tone files as immutable, which is meant to keep the system from replacing the current tones. While they are locked, AirBeep cannot silence or restore the tones either. If unlocking ever fails, changing the system language may not restore the originals.")
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(.orange.gradient)
                    .frame(width: 88, height: 88)
                Image(systemName: "waveform.badge.mic")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(.white)
            }

            Text("Call Recording Tone")
                .font(.title2.bold())
            Text("Silence the call-recording disclosure tones and restore the originals at any time.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text(verbatim: versionLine)
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
    }

    /// System version, then app name plus version, e.g.
    /// `iOS 27.3  AirBeep v3.0.0 (11)`.
    private var versionLine: String {
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let platform = UIDevice.current.userInterfaceIdiom == .pad ? "iPadOS" : "iOS"
        let systemText = "\(platform) \(system.majorVersion).\(system.minorVersion).\(system.patchVersion)"
        return "\(systemText)  AirBeep v\(appVersion)"
    }

    /// Marketing version plus build number, e.g. `2.5.1 (9)`.
    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        guard !version.isEmpty else { return build }
        guard !build.isEmpty else { return version }
        return "\(version) (\(build))"
    }

    /// Two independent actions instead of one switch: silence the tones, and
    /// either back up the originals (when no backup exists yet) or restore
    /// them. The current tone state is only shown through the manual status
    /// check, so it never runs automatically.
    private var toneActions: some View {
        VStack(spacing: 14) {
            Button {
                Task { await service.applySilentTone() }
            } label: {
                Label("Silence recording tone", systemImage: "speaker.slash.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.orange)
            .disabled(service.isBusy)

            if service.backupReady {
                Button {
                    Task { await service.restoreSystemTone() }
                } label: {
                    Label("Restore original tone", systemImage: "arrow.uturn.backward.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(service.isBusy)
            } else {
                Button {
                    Task { await service.backupOriginalTones() }
                } label: {
                    Label("Back Up Original Tones", systemImage: "square.and.arrow.down.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(service.isBusy)

                Text("Original tones are backed up before the first change.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                Task { await service.verifyToneStatus() }
            } label: {
                Label("Check tone status", systemImage: "checkmark.seal")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(service.isBusy)

            if service.isBusy {
                ProgressView()
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    /// Lock and unlock are separate from the tone actions: locking is never
    /// done as a side effect of silencing, and the lock state is only known
    /// after one of the operations queried the device.
    private var fileLock: some View {
        VStack(spacing: 14) {
            Button(role: .destructive) {
                confirmingLock = true
            } label: {
                Label("Lock tone files", systemImage: "lock.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .disabled(service.isBusy)

            Button {
                Task { await service.unlockTones() }
            } label: {
                Label("Unlock tone files", systemImage: "lock.open.fill")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(service.isBusy)

            if let locked = service.toneFilesLocked {
                Label(
                    locked
                        ? String(localized: "The tone files are locked.")
                        : String(localized: "The tone files are not locked."),
                    systemImage: locked ? "lock.fill" : "lock.open.fill"
                )
                .font(.footnote)
                .foregroundStyle(locked ? Color.red : Color.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Start and stop sounds are replaced with equal-length silence.", systemImage: "waveform.slash")
            Label("Changing the system language will force the original tones back.", systemImage: "globe")
            Label(
                "The periodic tone during a long recording lives on the read-only system volume and cannot be replaced.",
                systemImage: "bell.slash"
            )
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    AirBeepRootView()
}
