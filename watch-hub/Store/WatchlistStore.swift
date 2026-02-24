import Foundation
import SwiftUI

class WatchlistStore: ObservableObject {
    @Published var watchlist: [MediaItem] = []
    @Published var notifications: [String: Bool] = [:]

    private let watchlistKey = "user_watchlist"
    private let notifKey = "user_notifications"
    private let notifService = NotificationService.shared

    init() {
        loadWatchlist()
    }

    // MARK: - Watchlist

    func isInWatchlist(_ item: MediaItem) -> Bool {
        watchlist.contains(where: { $0.id == item.id })
    }

    func toggleWatchlist(_ item: MediaItem) {
        if isInWatchlist(item) {
            watchlist.removeAll(where: { $0.id == item.id })
            // Also cancel notifications when removed
            if notifications[item.id] == true {
                notifService.cancelNotifications(for: item.id)
            }
            notifications.removeValue(forKey: item.id)
        } else {
            watchlist.append(item)
            notifications[item.id] = false   // off by default; user must tap bell
        }
        saveWatchlist()
    }

    // MARK: - Notifications

    func isNotificationEnabled(for item: MediaItem) -> Bool {
        notifications[item.id] ?? false
    }

    /// Toggle notification on/off, requesting permission if needed.
    func toggleNotification(for item: MediaItem, nextAirDate: String? = nil) {
        let currentlyOn = notifications[item.id] ?? false

        if currentlyOn {
            // Turn off
            notifications[item.id] = false
            notifService.cancelNotifications(for: item.id)
            saveWatchlist()
        } else {
            // Turn on — request permission first if needed
            Task {
                let granted: Bool
                if notifService.isAuthorized {
                    granted = true
                } else {
                    granted = await notifService.requestPermission()
                }

                await MainActor.run {
                    guard granted else { return }
                    self.notifications[item.id] = true
                    self.saveWatchlist()

                    let notifiable = NotifiableItem(
                        id: item.id,
                        title: item.title,
                        mediaType: item.mediaType.rawValue,
                        nextAirDate: nextAirDate
                    )
                    // Demo: fires a preview notification after 5 seconds
                    self.notifService.scheduleNewEpisodeNotification(for: notifiable, delay: 5)
                    // Also schedule a recurring weekly reminder
                    self.notifService.scheduleWeeklyReminder(for: notifiable)
                }
            }
        }
    }

    // MARK: - Persistence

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
