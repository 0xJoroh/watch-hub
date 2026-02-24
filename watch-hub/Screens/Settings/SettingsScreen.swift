import SwiftUI
import UserNotifications

struct SettingsScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @StateObject private var notifService = NotificationService.shared
    @State private var showPermissionAlert = false
    @State private var showTestSent = false

    var body: some View {
        NavigationStack {
            List {
                notificationsSection
                trackedShowsSection
                aboutSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
            .alert("Enable Notifications", isPresented: $showPermissionAlert) {
                Button("Open Settings") { openAppSettings() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Please enable notifications for WatchHub in iOS Settings to receive episode alerts.")
            }
            .overlay(alignment: .top) {
                if showTestSent { testSentBanner }
            }
            .onAppear { notifService.refreshStatus() }
        }
    }

    // MARK: - Sections

    private var notificationsSection: some View {
        Section {
            notifStatusRow
            if notifService.isAuthorized {
                Button(action: sendTestNotification) {
                    Label("Send Test Notification", systemImage: "bell.badge")
                        .foregroundStyle(Color.accentIndigo)
                }
            } else {
                Button(action: handleEnableNotifications) {
                    Label("Enable Notifications", systemImage: "bell.badge.fill")
                        .foregroundStyle(.orange)
                }
            }
        } header: {
            Text("Notifications")
        } footer: {
            notifFooter
        }
    }

    private var notifStatusRow: some View {
        HStack {
            Label("Status", systemImage: statusIcon)
                .foregroundStyle(statusColor)
            Spacer()
            Text(statusLabel)
                .font(.caption)
                .foregroundStyle(statusColor)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(statusColor.opacity(0.15), in: Capsule())
        }
    }

    @ViewBuilder
    private var notifFooter: some View {
        switch notifService.permissionStatus {
        case .authorized, .provisional:
            Text("Notifications are active. Tap 🔔 on any title's detail screen to track it.")
        case .denied:
            Text("Notifications are blocked. Open iOS Settings → WatchHub to enable them.")
                .foregroundStyle(.orange)
        default:
            Text("Enable notifications to get alerts when new episodes drop.")
        }
    }

    private var trackedShowsSection: some View {
        Section("Tracked Shows (\(trackedItems.count))") {
            if trackedItems.isEmpty {
                Label("No shows tracked yet", systemImage: "bell.slash")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(trackedItems) { item in
                    trackedRow(item)
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            Label("Version 1.0", systemImage: "info.circle")
            Label("Privacy Policy", systemImage: "hand.raised")
            Label("TMDB Data", systemImage: "film.stack")
        }
    }

    // MARK: - Tracked Row

    private func trackedRow(_ item: MediaItem) -> some View {
        let isOn = store.isNotificationEnabled(for: item)
        return HStack(spacing: 12) {
            posterThumb(item)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.subheadline).fontWeight(.medium)
                Text(item.mediaType.displayName).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: isOn ? "bell.fill" : "bell.slash")
                .foregroundStyle(isOn ? .yellow : Color.secondary)
                .font(.subheadline)
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                store.toggleWatchlist(item)
            } label: {
                Label("Remove", systemImage: "trash")
            }
        }
    }

    private func posterThumb(_ item: MediaItem) -> some View {
        Group {
            if let urlStr = item.posterURL, let url = URL(string: urlStr) {
                AsyncImage(url: url) { phase in
                    if case .success(let img) = phase {
                        img.resizable().scaledToFill()
                    } else {
                        Rectangle().fill(.secondary.opacity(0.3))
                    }
                }
            } else {
                Rectangle().fill(.secondary.opacity(0.3))
            }
        }
        .frame(width: 36, height: 54)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    // MARK: - Test Notification

    private func sendTestNotification() {
        guard let first = store.watchlist.first else { return }
        let notifiable = NotifiableItem(
            id: first.id,
            title: first.title,
            mediaType: first.mediaType.rawValue,
            nextAirDate: nil
        )
        NotificationService.shared.scheduleNewEpisodeNotification(for: notifiable, delay: 3)
        withAnimation { showTestSent = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation { showTestSent = false }
        }
    }

    // MARK: - Permission

    private func handleEnableNotifications() {
        if notifService.permissionStatus == .denied {
            showPermissionAlert = true
        } else {
            Task {
                let _ = await notifService.requestPermission()
            }
        }
    }

    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Helpers

    private var trackedItems: [MediaItem] {
        store.watchlist.filter { store.isNotificationEnabled(for: $0) }
    }

    private var statusIcon: String {
        switch notifService.permissionStatus {
        case .authorized, .provisional: return "bell.fill"
        case .denied: return "bell.slash.fill"
        default: return "bell"
        }
    }

    private var statusColor: Color {
        switch notifService.permissionStatus {
        case .authorized, .provisional: return .green
        case .denied: return .red
        default: return .orange
        }
    }

    private var statusLabel: String {
        switch notifService.permissionStatus {
        case .authorized: return "Enabled"
        case .provisional: return "Provisional"
        case .denied: return "Blocked"
        case .notDetermined: return "Not Set"
        default: return "Unknown"
        }
    }

    // MARK: - Banner

    private var testSentBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "bell.badge.fill").foregroundStyle(.yellow)
            Text("Test notification in 3 seconds!").font(.subheadline.bold())
            Spacer()
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 16)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
