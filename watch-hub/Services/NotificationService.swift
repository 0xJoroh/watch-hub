import UserNotifications
import Foundation

final class NotificationService: NSObject, ObservableObject {

    static let shared = NotificationService()

    @Published var permissionStatus: UNAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        refreshStatus()
    }

    // MARK: - Permission

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run { self.refreshStatus() }
            return granted
        } catch {
            NSLog("[Notifications] Permission error: %@", error.localizedDescription)
            return false
        }
    }

    func refreshStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.permissionStatus = settings.authorizationStatus
            }
        }
    }

    var isAuthorized: Bool { permissionStatus == .authorized || permissionStatus == .provisional }

    // MARK: - Schedule

    /// Schedule a local notification for a show airing soon (demo: fires after `delay` seconds).
    func scheduleNewEpisodeNotification(for item: NotifiableItem, delay: TimeInterval = 5) {
        let content = UNMutableNotificationContent()
        content.title = "🎬 New Episode Alert"
        content.body = "\(item.title) has a new episode available. Time to watch!"
        content.sound = .default
        content.userInfo = ["mediaId": item.id, "mediaType": item.mediaType]
        // Attach subtitle with next air info if available
        if let next = item.nextAirDate {
            content.subtitle = "Airs \(next)"
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let request = UNNotificationRequest(
            identifier: notificationId(for: item.id),
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                NSLog("[Notifications] Schedule error: %@", error.localizedDescription)
            } else {
                NSLog("[Notifications] Scheduled notification for '%@'", item.title)
            }
        }
    }

    /// Schedule a weekly reminder for a tracked show (fires every 7 days).
    func scheduleWeeklyReminder(for item: NotifiableItem) {
        let content = UNMutableNotificationContent()
        content.title = "📺 WatchHub Reminder"
        content.body = "Don't forget — you're tracking \(item.title). Any new episodes?"
        content.sound = .default
        content.userInfo = ["mediaId": item.id, "mediaType": item.mediaType]

        var components = DateComponents()
        components.weekday = 2   // Monday
        components.hour = 19     // 7 PM
        components.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: weeklyId(for: item.id),
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                NSLog("[Notifications] Weekly reminder error: %@", error.localizedDescription)
            } else {
                NSLog("[Notifications] Scheduled weekly reminder for '%@'", item.title)
            }
        }
    }

    // MARK: - Cancel

    func cancelNotifications(for itemId: String) {
        let ids = [notificationId(for: itemId), weeklyId(for: itemId)]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
        NSLog("[Notifications] Cancelled notifications for id: %@", itemId)
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        NSLog("[Notifications] Cancelled all notifications")
    }

    // MARK: - Helpers

    private func notificationId(for itemId: String) -> String { "watchtub.ep.\(itemId)" }
    private func weeklyId(for itemId: String) -> String { "watchtub.weekly.\(itemId)" }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    /// Show notifications even when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler handler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        handler([.banner, .sound, .badge])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler handler: @escaping () -> Void
    ) {
        let info = response.notification.request.content.userInfo
        NSLog("[Notifications] Tapped notification. mediaId=%@", info["mediaId"] as? String ?? "?")
        handler()
    }
}

// MARK: - Notifiable Item

struct NotifiableItem {
    let id: String
    let title: String
    let mediaType: String
    let nextAirDate: String?
}
