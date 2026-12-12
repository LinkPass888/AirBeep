import SwiftUI

struct AirBeepAboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var logLineCount = AirBeepLog.shared.snapshot().count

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
                        Text("AirBeep backs up the call-recording disclosure tones, silences them, and restores the originals on demand.")
                        Text("Supported system: \(SystemCompatibility.supportedRangeDescription)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Text("Later versions are untested, but not blocked.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Open Source Acknowledgements") {
                    acknowledgement(
                        "AirliftSilence",
                        url: "https://github.com/YiHoooong/AirliftSilence",
                        detail: String(localized: "Silent tone assets and replacement research.")
                    )
                    acknowledgement(
                        "WCLab",
                        url: "https://github.com/huami1314/WCLab",
                        detail: String(localized: "Reference implementation and research.")
                    )
                    acknowledgement(
                        "hotd0g",
                        url: "https://github.com/lostfnm/hotd0g",
                        detail: String(localized: "Sandbox escape that grants AirBeep access to the tone files.")
                    )
                }

                Section {
                    NavigationLink {
                        AirBeepLogView()
                    } label: {
                        HStack {
                            Label("View Log", systemImage: "list.bullet.rectangle")
                            Spacer()
                            Text(logLineCountText)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    ShareLink(item: AirBeepLog.shared.exportText()) {
                        Label("Export Log", systemImage: "square.and.arrow.up")
                    }
                    Button(role: .destructive) {
                        AirBeepLog.shared.clear()
                        logLineCount = 0
                    } label: {
                        Label("Clear Log", systemImage: "trash")
                    }
                } header: {
                    Text("Runtime Log")
                } footer: {
                    Text("Logs include file access and tone operations. When something fails, the log shows whether it is the signature, the system, or AirBeep.")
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
            .onAppear { logLineCount = AirBeepLog.shared.snapshot().count }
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

    /// One project row in the acknowledgements: its name, what it provides, and a
    /// link to the repository.
    private func acknowledgement(_ name: String, url: String, detail: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var logLineCountText: String {
        String(format: String(localized: "%d lines"), logLineCount)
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

/// Read-only log browser: monospaced, selectable, error lines highlighted,
/// with an errors-only filter so the cause of a failure is easy to spot.
struct AirBeepLogView: View {
    @State private var lines: [String] = []
    @State private var errorsOnly = false

    private var visibleLines: [(index: Int, line: String)] {
        lines.enumerated()
            .filter { !errorsOnly || Self.isError($0.element) }
            .map { (index: $0.offset, line: $0.element) }
    }

    var body: some View {
        Group {
            if lines.isEmpty {
                ContentUnavailableView(
                    "No log entries yet.",
                    systemImage: "list.bullet.rectangle"
                )
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            ForEach(visibleLines, id: \.index) { entry in
                                Text(entry.line)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundStyle(Self.isError(entry.line) ? .red : .primary)
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .id(entry.index)
                            }
                        }
                        .padding(12)
                    }
                    .onAppear { scrollToBottom(proxy) }
                    .onChange(of: lines.count) { scrollToBottom(proxy) }
                }
            }
        }
        .navigationTitle("Runtime Log")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Toggle(isOn: $errorsOnly) {
                    Label("Errors only", systemImage: "exclamationmark.triangle")
                }
                .toggleStyle(.button)
                Button {
                    lines = AirBeepLog.shared.snapshot()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                ShareLink(item: AirBeepLog.shared.exportText()) {
                    Label("Export Log", systemImage: "square.and.arrow.up")
                }
            }
        }
        .onAppear { lines = AirBeepLog.shared.snapshot() }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        if let last = visibleLines.last {
            proxy.scrollTo(last.index, anchor: .bottom)
        }
    }

    private static func isError(_ line: String) -> Bool {
        let lower = line.lowercased()
        return line.contains("!!") || lower.contains("error")
            || lower.contains("failed") || lower.contains("could not")
            || lower.contains("unavailable") || lower.contains("interrupted")
    }
}
