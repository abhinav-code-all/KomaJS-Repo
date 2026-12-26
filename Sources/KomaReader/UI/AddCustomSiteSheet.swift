import SwiftUI

/// On-device "Add Source by Name & URL" builder sheet.
/// Probes the homepage, detects the CMS layout, smoke-tests the generated JS, then saves it.
public struct AddCustomSiteSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var baseURLInput = ""
    @State private var isNSFW = false
    @State private var isProbing = false
    @State private var isSaving = false
    @State private var built: AutoBuiltExtension?
    @State private var statusMessage: String?
    @State private var errorMessage: String?
    @State private var probeTask: Task<Void, Never>?
    @State private var showVerifySheet = false

    public init() {}

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedURL: String {
        baseURLInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canProbe: Bool {
        !trimmedName.isEmpty && !trimmedURL.isEmpty && !isProbing && !isSaving
    }

    private var verifyURL: URL? {
        var raw = trimmedURL
        guard !raw.isEmpty else { return nil }
        if !raw.lowercased().hasPrefix("http://"), !raw.lowercased().hasPrefix("https://") {
            raw = "https://" + raw
        }
        return URL(string: raw)
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Site Name", text: $name)
                        .textInputAutocapitalization(.words)
                    TextField("Base URL (https://...)", text: $baseURLInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Toggle("NSFW / 18+ Source", isOn: $isNSFW)
                } header: {
                    Text("Site Details")
                } footer: {
                    Text("Enter the site name and homepage URL. KomaReader probes the site once and auto-detects Madara, MangaStream/Themesia, or a generic HTML layout.")
                }

                Section("Probe & Preview") {
                    Button {
                        startProbe()
                    } label: {
                        HStack {
                            Label(built == nil ? "Probe Site" : "Re-probe Site", systemImage: "wand.and.stars")
                            Spacer()
                            if isProbing {
                                ProgressView().controlSize(.small)
                            }
                        }
                    }
                    .disabled(!canProbe)

                    statusRow
                }

                if let built {
                    previewSection(built)
                }
            }
            .navigationTitle("Add Custom Site")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onChange(of: name) { _, _ in resetResult() }
            .onChange(of: baseURLInput) { _, _ in resetResult() }
            .onChange(of: isNSFW) { _, _ in resetResult() }
            .sheet(isPresented: $showVerifySheet) {
                if let url = verifyURL {
                    InteractiveWebViewSheet(url: url)
                }
            }
            .onDisappear {
                probeTask?.cancel()
            }
        }
    }

    @ViewBuilder
    private var statusRow: some View {
        if isProbing {
            HStack(spacing: 10) {
                ProgressView()
                Text("Fetching homepage and smoke-testing getFilterSchema + getPopular...")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } else if let errorMessage {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .accessibilityHidden(true)
                    Text(errorMessage)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if verifyURL != nil {
                    Button {
                        showVerifySheet = true
                    } label: {
                        Label("Open in WebView (Verify)", systemImage: "safari")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .accessibilityLabel("Verify site in WebView")
                    Text("Complete any human check in the WebView, close it, then tap Probe again.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } else if let statusMessage {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text(statusMessage)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            Text("Tap Probe to fetch the homepage once, detect the CMS template, and verify the generated extension returns manga before saving.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func previewSection(_ built: AutoBuiltExtension) -> some View {
        Section {
            HStack {
                Text("Detected Template")
                Spacer()
                Text(built.template.displayName)
                    .foregroundStyle(.secondary)
            }
            HStack {
                Text("Preview Count")
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: built.previewCount > 0 ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(built.previewCount > 0 ? .green : .orange)
                        .accessibilityHidden(true)
                    Text("\(built.previewCount) manga")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.primary)
                }
            }
            if !built.previewTitles.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Sample Titles")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    ForEach(built.previewTitles, id: \.self) { title in
                        Text("• \(title)")
                            .font(.footnote)
                            .lineLimit(1)
                    }
                }
            }
            Button {
                saveExtension(built)
            } label: {
                HStack {
                    Label("Save Extension", systemImage: "square.and.arrow.down")
                    Spacer()
                    if isSaving {
                        ProgressView().controlSize(.small)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .frame(minHeight: 44)
            }
            .disabled(isSaving)
        } header: {
            Text("Preview")
        } footer: {
            Text("One tap saves scripts/\(built.id).js and registers the source with passive filter harvesting enabled. Saving the same site again updates the existing entry instead of duplicating it.")
        }
    }

    private func startProbe() {
        probeTask?.cancel()
        isProbing = true
        isSaving = false
        built = nil
        statusMessage = nil
        errorMessage = nil

        let name = trimmedName
        let url = trimmedURL
        let nsfw = isNSFW

        probeTask = Task { @MainActor in
            do {
                let result = try await ExtensionAutoBuilder.shared.probe(name: name, baseURL: url, isNSFW: nsfw)
                guard !Task.isCancelled else { return }
                built = result
                errorMessage = nil
                statusMessage = "Detected \(result.template.displayName) · \(result.previewCount) manga found"
            } catch {
                guard !Task.isCancelled else { return }
                built = nil
                statusMessage = nil
                errorMessage = error.localizedDescription
            }
            isProbing = false
        }
    }

    private func saveExtension(_ built: AutoBuiltExtension) {
        guard !isSaving else { return }
        isSaving = true
        errorMessage = nil
        Task { @MainActor in
            do {
                _ = try await ExtensionAutoBuilder.shared.save(built)
                isSaving = false
                dismiss()
            } catch {
                isSaving = false
                errorMessage = error.localizedDescription
            }
        }
    }

    private func resetResult() {
        probeTask?.cancel()
        isProbing = false
        built = nil
        statusMessage = nil
        errorMessage = nil
    }
}
