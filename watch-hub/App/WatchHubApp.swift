import SwiftUI

@main
struct WatchHubApp: App {
    @StateObject private var watchlistStore = WatchlistStore()
    @StateObject private var mediaVM = MediaViewModel()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(watchlistStore)
                .environmentObject(mediaVM)
                .preferredColorScheme(nil)
        }
    }
}
