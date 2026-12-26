import SwiftUI
import UniformTypeIdentifiers

public struct SettingsView: View {
    @Environment(LibraryStore.self) private var store
    @State private var tracker = TrackerService.shared
    @State private var suwayomi = SuwayomiClient.shared
    @State private var backupDocument: BackupDocument?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var statusMessage: String?
    @State private var autoBackups: [URL] = []
    @State private var healthReports: [String: ExtensionHealthReport] = [:]
    @State private var isTestingExtensions = false
    @State private var showAddCustomSiteSheet = false
    @State private var suwayomiStatus: String?
    @State private var isConnectingSuwayomi = false

    public init() {}

    public var body: some View {
        @Bindable var bindableStore = store

        NavigationStack {
            Form {
                Section {
                    NavigationLink {
                        DownloadsView()
                    } label: {
                        Label("Downloads Queue", systemImage: "arrow.down.circle")
                    }
                }

                Section("Reading Stats") {
                    HStack {
                        Label("Library", systemImage: "books.vertical")
                        Spacer()
                        Text("\(store.library.count) titles")
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText())
                    }
                    HStack {
                        Label("Chapters Read", systemImage: "checkmark.circle")
                        Spacer()
                        Text("\(store.readChapters.count)")
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText())
                    }
                    HStack {
                        Label("Pages Read", systemImage: "doc.plaintext")
                        Spacer()
                        Text("\(store.totalPagesRead)")
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText())
                    }
                }

                Section("Reader (100% Free)") {
                    Picker("Default Reading Mode", selection: $bindableStore.defaultReadingMode) {
                        ForEach(ReadingMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .onChange(of: store.defaultReadingMode) { _, _ in
                        store.save()
                    }

                    Toggle("Incognito Mode (Pause History & Sync)", isOn: $bindableStore.incognitoMode)
                        .onChange(of: store.incognitoMode) { _, _ in
                            store.save()
                        }

                    Toggle("Show NSFW Sources & Content (18+)", isOn: $bindableStore.showNSFW)
                        .onChange(of: store.showNSFW) { _, newValue in
                            UserDefaults.standard.set(newValue, forKey: "koma.nsfw.enabled")
                            store.save()
                        }

                    Toggle("Auto-Update Cover Artwork", isOn: $bindableStore.autoUpdateCovers)
                        .onChange(of: store.autoUpdateCovers) { _, _ in
                            store.save()
                        }
                }

                Section("Installed Extensions (\(store.sources.count))") {
                    Button {
                        showAddCustomSiteSheet = true
                    } label: {
                        Label("Add Custom Site (Name + URL)", systemImage: "wand.and.stars")
                    }

                    Button {
                        Task { await testAllExtensions() }
                    } label: {
                        HStack {
                            Label("Test All Extensions", systemImage: "stethoscope")
                            Spacer()
                            if isTestingExtensions {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isTestingExtensions)

                    ForEach(store.sources) { source in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(source.name)
                                    .font(.subheadline.weight(.medium))
                                Text("\(source.language.uppercased()) • v\(source.version)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            if let report = healthReports[source.id] {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Image(systemName: report.isHealthy ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                        .foregroundStyle(report.isHealthy ? .green : .orange)
                                    Text("P:\(report.popularOK ? "✓" : "✗") D:\(report.detailsOK ? "✓" : "✗") C:\(report.chaptersOK ? "✓" : "✗") Pg:\(report.pagesOK ? "✓" : "✗") • \(report.latencyMs)ms")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.trailing)
                                }
                            } else {
                                Text(source.isEnabled ? "Active" : "Disabled")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(source.isEnabled ? Color.primary : Color.secondary)
                            }
                        }
                        .frame(minHeight: 44)
                        .swipeActions {
                            if !source.isBuiltIn {
                                Button(role: .destructive) {
                                    Task { await store.removeSource(source) }
                                } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                            }
                        }
                    }
                }

                Section {
                    SecureField("AniList Access Token (Optional)", text: $tracker.aniListToken)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("MyAnimeList Client ID (Optional)", text: $tracker.malClientId)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("MyAnimeList Access Token (Optional)", text: $tracker.malAccessToken)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Trackers (Free Sync)")
                } footer: {
                    Text("Optional: paste your AniList OAuth token or MAL Client ID + Token to auto-sync finished chapters.")
                }

                Section("Backup & Tachimanga / Suwayomi Import") {
                    Toggle("Automatic Local Backups", isOn: $bindableStore.autoBackupEnabled)
                        .onChange(of: store.autoBackupEnabled) { _, _ in
                            store.save()
                        }

                    Button("Create Auto-Backup Now") {
                        store.performAutoBackupIfNeeded(force: true)
                        autoBackups = store.listAutoBackups()
                        statusMessage = "Auto-backup saved."
                    }

                    Button("Export Library Backup (JSON)") {
                        do {
                            let data = try store.exportBackupData()
                            backupDocument = BackupDocument(data: data)
                            showExporter = true
                        } catch {
                            statusMessage = "Export failed: \(error.localizedDescription)"
                        }
                    }

                    Button("Import KomaReader (.json) or Tachimanga (.tachibk)") {
                        showImporter = true
                    }

                    if let statusMessage {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                if !autoBackups.isEmpty {
                    Section("Saved Auto-Backups (Tap to Restore)") {
                        ForEach(autoBackups, id: \.self) { url in
                            Button {
                                Task {
                                    do {
                                        let data = try Data(contentsOf: url)
                                        statusMessage = try await store.importAnyBackupData(data)
                                    } catch {
                                        statusMessage = "Restore failed: \(error.localizedDescription)"
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(url.lastPathComponent)
                                        .font(.footnote)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("Restore")
                                        .font(.footnote.weight(.semibold))
                                }
                                .frame(minHeight: 44)
                            }
                        }
                    }
                }

                Section("Suwayomi-Server (Run 1,000+ APK Extensions)") {
                    TextField("http://192.168.1.x:4567", text: $suwayomi.serverURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    TextField("Username (Optional)", text: $suwayomi.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Password (Optional)", text: $suwayomi.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button {
                        Task {
                            isConnectingSuwayomi = true
                            suwayomiStatus = "Connecting..."
                            do {
                                let info = try await suwayomi.testConnection()
                                _ = try? await suwayomi.fetchSources()
                                suwayomiStatus = "Connected: \(info) (\(suwayomi.sources.count) sources)"
                                // Load full 1,000+ extension list in background without blocking UI
                                Task { try? await suwayomi.fetchExtensions(refresh: false) }
                            } catch {
                                suwayomiStatus = "Error: \(error.localizedDescription)"
                            }
                            isConnectingSuwayomi = false
                        }
                    } label: {
                        HStack {
                            Text("Test Connection & Load Sources")
                            Spacer()
                            if isConnectingSuwayomi {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isConnectingSuwayomi)
                    if let suwayomiStatus {
                        Text(suwayomiStatus)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(suwayomi.isConnected ? Color.primary : Color.red)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Section("Storage & Cache") {
                    Button("Clear Image Disk Cache", role: .destructive) {
                        PageImageCache.shared.clearDiskCache()
                        statusMessage = "Image cache cleared."
                    }
                }
            }
            .navigationTitle("More")
            .onAppear {
                autoBackups = store.listAutoBackups()
            }
            .sheet(isPresented: $showAddCustomSiteSheet) {
                AddCustomSiteSheet()
            }
            .fileExporter(
                isPresented: $showExporter,
                document: backupDocument,
                contentType: .json,
                defaultFilename: "KomaReader-Backup"
            ) { result in
                if case .success = result {
                    statusMessage = "Backup exported successfully."
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json, .gzip, .data, .item]
            ) { result in
                if case .success(let url) = result,
                   url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    Task {
                        do {
                            let data = try Data(contentsOf: url)
                            statusMessage = try await store.importAnyBackupData(data)
                        } catch {
                            statusMessage = "Import failed: \(error.localizedDescription)"
                        }
                    }
                } else if case .failure(let error) = result {
                    statusMessage = "Import failed: \(error.localizedDescription)"
                }
            }
        }
    }

    private func testAllExtensions() async {
        isTestingExtensions = true
        healthReports.removeAll()
        for source in store.sources where source.isEnabled {
            let report = await ExtensionEngine.shared.testExtensionEndToEnd(source: source)
            healthReports[source.id] = report
        }
        isTestingExtensions = false
    }
}

private struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
