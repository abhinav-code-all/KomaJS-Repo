import SwiftUI

public struct ContentView: View {
    public init() {}

    public var body: some View {
        TabView {
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "books.vertical")
                }

            UpdatesView()
                .tabItem {
                    Label("Updates", systemImage: "bell")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }

            BrowseView()
                .tabItem {
                    Label("Browse", systemImage: "safari")
                }

            SettingsView()
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle")
                }
        }
    }
}
