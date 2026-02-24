import SwiftUI
import UserNotifications

@main
struct WatchHubApp: App {
    @StateObject private var watchlistStore = WatchlistStore()
    @StateObject private var mediaVM = MediaViewModel()

    init() {
        // Set delegate before app finishes launching
        UNUserNotificationCenter.current().delegate = NotificationService.shared
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(watchlistStore)
                .environmentObject(mediaVM)
                .preferredColorScheme(nil)
        }
    }
}
