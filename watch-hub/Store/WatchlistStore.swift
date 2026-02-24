import Foundation
import SwiftUI

class WatchlistStore: ObservableObject {
    @Published var watchlist: [MediaItem] = []
    @Published var notifications: [String: Bool] = [:]

    private let watchlistKey = "user_watchlist"
    private let notifKey = "user_notifications"

    init() {
        loadWatchlist()
    }

    func isInWatchlist(_ item: MediaItem) -> Bool {
        watchlist.contains(where: { $0.id == item.id })
    }

    func toggleWatchlist(_ item: MediaItem) {
        if isInWatchlist(item) {
            watchlist.removeAll(where: { $0.id == item.id })
            notifications.removeValue(forKey: item.id)
        } else {
            watchlist.append(item)
            notifications[item.id] = true
        }
        saveWatchlist()
    }

    func isNotificationEnabled(for item: MediaItem) -> Bool {
        notifications[item.id] ?? false
    }

    func toggleNotification(for item: MediaItem) {
        notifications[item.id] = !(notifications[item.id] ?? false)
        saveWatchlist()
    }

    private func saveWatchlist() {
        if let data = try? JSONEncoder().encode(watchlist) {
            UserDefaults.standard.set(data, forKey: watchlistKey)
        }
        if let data = try? JSONEncoder().encode(notifications) {
            UserDefaults.standard.set(data, forKey: notifKey)
        }
    }

    private func loadWatchlist() {
        if let data = UserDefaults.standard.data(forKey: watchlistKey),
           let items = try? JSONDecoder().decode([MediaItem].self, from: data) {
            watchlist = items
        }
        if let data = UserDefaults.standard.data(forKey: notifKey),
           let notifs = try? JSONDecoder().decode([String: Bool].self, from: data) {
            notifications = notifs
        }
    }
}
