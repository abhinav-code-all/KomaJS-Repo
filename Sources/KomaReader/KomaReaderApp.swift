import SwiftUI

@main
public struct KomaReaderApp: App {
    @State private var store = LibraryStore.shared
    @Environment(\.scenePhase) private var scenePhase

    public init() {}

    public var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .task {
                    await store.bootstrapExtensions()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .background || newPhase == .inactive {
                        store.flushPendingSaves()
                    }
                }
        }
    }
}
