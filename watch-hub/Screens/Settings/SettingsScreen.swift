import SwiftUI
import UserNotifications

struct SettingsScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var auth: AuthManager
    @StateObject private var notifService = NotificationService.shared
    @State private var showPermissionAlert = false
    @State private var showTestSent = false
    @State private var showSignOutAlert = false

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0.05, green: 0.05, blue: 0.10).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    accountCard
                    notifCard
                    trackedCard
                    aboutCard
                    Color.clear.frame(height: 80)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .ignoresSafeArea(edges: .top)
        }
        .alert("Enable Notifications", isPresented: $showPermissionAlert) {
            Button("Open Settings") { openAppSettings() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Please enable notifications for WatchHub in iOS Settings.")
        }
        .alert("Sign Out", isPresented: $showSignOutAlert) {
            Button("Sign Out", role: .destructive) { auth.signOutToGuest() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You'll continue browsing as a guest.")
        }
        .overlay(alignment: .top) {
            if showTestSent { testBanner }
        }
        .onAppear { notifService.refreshStatus() }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Settings")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 60)
                Text("Manage your preferences")
                    .font(.caption).foregroundStyle(Color.subtitleGray)
            }
            Spacer()
        }
    }

    // MARK: - Account Card
    @ViewBuilder
    private var accountCard: some View {
        if auth.authState == .guest {
            guestAccountCard
        } else if auth.authState == .authenticated, let user = auth.currentUser {
            signedInAccountCard(user: user)
        }
    }

    private var guestAccountCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsSectionLabel(title: "Account", icon: "person.fill", color: Color.accentGold)
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color.white.opacity(0.08)).frame(width: 48, height: 48)
                    Image(systemName: "person.crop.circle.dashed")
                        .font(.title2).foregroundStyle(Color.subtitleGray)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Guest Mode").font(.subheadline.weight(.bold)).foregroundStyle(.white)
                    Text("Sign in to sync your watchlist").font(.caption).foregroundStyle(Color.subtitleGray)
                }
            }
            Button(action: auth.showSignIn) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.right.circle.fill").foregroundStyle(Color.accentGold)
                    Text("Sign In / Create Account")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Color.accentGold)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(Color.subtitleGray)
                }
                .padding(.vertical, 10).padding(.horizontal, 14)
                .background(Color.accentGold.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accentGold.opacity(0.25), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .glassCard()
    }

    private func signedInAccountCard(user: AppUser) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsSectionLabel(title: "Account", icon: "person.fill", color: Color.accentGold)
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.warmGlow.opacity(0.3))
                        .frame(width: 48, height: 48)
                    Text(String(user.name.prefix(1)).uppercased())
                        .font(.title2.weight(.bold)).foregroundStyle(Color.accentGold)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(user.name).font(.subheadline.weight(.bold)).foregroundStyle(.white)
                    Text(user.email).font(.caption).foregroundStyle(Color.subtitleGray).lineLimit(1)
                }
                Spacer()
                Text(user.provider.displayName)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.accentGold)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.accentGold.opacity(0.12), in: Capsule())
            }
            Divider().background(Color.white.opacity(0.07))
            Button(action: { showSignOutAlert = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.subheadline).foregroundStyle(.red.opacity(0.8))
                    Text("Sign Out").font(.subheadline.weight(.medium)).foregroundStyle(.red.opacity(0.8))
                    Spacer()
                }
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .glassCard()
    }

    // MARK: - Notification Card
    private var notifCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsSectionLabel(title: "Notifications", icon: "bell.fill", color: .orange)
            statusRow
            Divider().background(Color.white.opacity(0.07))
            if notifService.isAuthorized {
                testNotifButton
            } else {
                enableNotifButton
            }
            notifFooterText
        }
        .padding(18)
        .glassCard()
    }

    private var statusRow: some View {
        HStack {
            HStack(spacing: 8) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                    .shadow(color: statusColor, radius: 4)
                Text("Status")
                    .font(.subheadline).foregroundStyle(.white)
            }
            Spacer()
            Text(statusLabel)
                .font(.caption.weight(.semibold))
                .foregroundStyle(statusColor)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(statusColor.opacity(0.15), in: Capsule())
        }
    }

    private var testNotifButton: some View {
        Button(action: sendTestNotification) {
            HStack(spacing: 10) {
                Image(systemName: "bell.badge.fill")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
                Text("Send Test Notification")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.subtitleGray)
            }
        }
        .buttonStyle(.plain)
    }

    private var enableNotifButton: some View {
        Button(action: handleEnableNotifications) {
            HStack(spacing: 10) {
                Image(systemName: "bell.badge")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
                Text("Enable Notifications")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.subtitleGray)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var notifFooterText: some View {
        let text: String = {
            switch notifService.permissionStatus {
            case .authorized, .provisional:
                return "🔔 Tap the bell on any title to get alerts."
            case .denied:
                return "⚠️ Blocked in iOS Settings → WatchHub"
            default:
                return "Enable to get new episode alerts."
            }
        }()
        Text(text)
            .font(.caption)
            .foregroundStyle(Color.subtitleGray)
    }

    // MARK: - Tracked Card
    private var trackedCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SettingsSectionLabel(title: "Tracked Shows", icon: "eye.fill", color: Color.accentCyan)
                Spacer()
                if !trackedItems.isEmpty {
                    Text("\(trackedItems.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.accentCyan)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.accentCyan.opacity(0.15), in: Capsule())
                }
            }
            if trackedItems.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "bell.slash")
                        .foregroundStyle(Color.subtitleGray)
                    Text("No shows tracked yet")
                        .font(.subheadline).foregroundStyle(Color.subtitleGray)
                }
                .padding(.vertical, 4)
            } else {
                ForEach(Array(trackedItems.enumerated()), id: \.element.id) { idx, item in
                    if idx > 0 { Divider().background(Color.white.opacity(0.07)) }
                    TrackedItemRow(item: item)
                }
            }
        }
        .padding(18)
        .glassCard()
    }

    // MARK: - About Card
    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsSectionLabel(title: "About", icon: "info.circle.fill", color: Color.accentIndigo)
            AboutRow(icon: "app.badge", label: "Version", value: "1.0.0")
            Divider().background(Color.white.opacity(0.07))
            AboutRow(icon: "hand.raised.fill", label: "Privacy Policy", value: "")
            Divider().background(Color.white.opacity(0.07))
            AboutRow(icon: "film.stack.fill", label: "Powered by TMDB", value: "")
        }
        .padding(18)
        .glassCard()
    }

    // MARK: - Test Banner
    private var testBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "bell.badge.fill").foregroundStyle(.yellow)
            Text("Test notification in 3s!").font(.subheadline.weight(.bold)).foregroundStyle(.white)
            Spacer()
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.10), lineWidth: 0.8))
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Helpers
    private var trackedItems: [MediaItem] {
        store.watchlist.filter { store.isNotificationEnabled(for: $0) }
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

    private func handleEnableNotifications() {
        if notifService.permissionStatus == .denied {
            showPermissionAlert = true
        } else {
            Task { let _ = await notifService.requestPermission() }
        }
    }

    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Sub-Views
struct SettingsSectionLabel: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(color.opacity(0.2))
                    .frame(width: 28, height: 28)
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
            }
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
        }
    }
}

struct TrackedItemRow: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let s = item.posterURL, let url = URL(string: s) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase { img.resizable().scaledToFill() }
                        else { posterFallback }
                    }
                } else { posterFallback }
            }
            .frame(width: 36, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 7))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.subheadline.weight(.medium)).foregroundStyle(.white).lineLimit(1)
                Text(item.mediaType.displayName).font(.caption2).foregroundStyle(Color.subtitleGray)
            }
            Spacer()
            Image(systemName: store.isNotificationEnabled(for: item) ? "bell.fill" : "bell.slash")
                .foregroundStyle(store.isNotificationEnabled(for: item) ? .yellow : Color.subtitleGray)
                .font(.subheadline)
        }
    }

    private var posterFallback: some View {
        Rectangle().fill(Color.white.opacity(0.1))
    }
}

struct AboutRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color.subtitleGray)
                .frame(width: 20)
            Text(label).font(.subheadline).foregroundStyle(.white)
            Spacer()
            if !value.isEmpty {
                Text(value).font(.caption).foregroundStyle(Color.subtitleGray)
            } else {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.subtitleGray)
            }
        }
    }
}
