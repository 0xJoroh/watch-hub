import SwiftUI

@main
struct WatchHubApp: App {
    @StateObject private var watchlistStore = WatchlistStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(watchlistStore)
                .preferredColorScheme(nil)
        }
    }
}
