import SwiftUI

@main
public struct KomaReaderApp: App {
    @State private var store = LibraryStore.shared

    public init() {}

    public var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .task {
                    await store.bootstrapExtensions()
                }
        }
    }
}
