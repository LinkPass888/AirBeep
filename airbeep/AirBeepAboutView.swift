import SwiftUI

struct AirBeepAboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "waveform.badge.mic")
                            .font(.system(size: 42, weight: .semibold))
                            .foregroundStyle(.orange)
                            .frame(width: 78, height: 78)
                            .background(.orange.opacity(0.12), in: .circle)

                        Text("AirBeep")
                            .font(.title2.bold())
                        Text(versionText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }

                Section("Introduction") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("AirBeep backs up the call-recording disclosure tones, silences them, and restores the originals on demand. Back up before the first change so the originals are always recoverable.")
                        Text("Supported system: \(SystemCompatibility.supportedRangeDescription)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Text("Later system versions cannot be supported.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Runtime Log") {
                    Label("Logs include file access and tone operations.", systemImage: "list.bullet.rectangle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    ShareLink(item: AirBeepLog.shared.exportText()) {
                        Label("Export Log", systemImage: "square.and.arrow.up")
                    }
                    Button("Clear Log", role: .destructive) {
                        AirBeepLog.shared.clear()
                    }
                    .font(.footnote)
                }

                Section("Telegram Channel") {
                    Link(destination: URL(string: "https://t.me/linkpass666")!) {
                        Label {
                            Text("Follow Channel")
                        } icon: {
                            Image(systemName: "paperplane.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                }

            }
            .navigationTitle("About AirBeep")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    /// Marketing version plus build number, e.g. `Version 3.0.0 (11)`.
    ///
    /// Built with String(format:) rather than SwiftUI interpolation so the
    /// lookup key is the literal "%@" form present in both catalogs.
    private var versionText: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        return String(format: String(localized: "Version %@ (%@)"), version, build)
    }
}

#Preview {
    AirBeepAboutView()
}
