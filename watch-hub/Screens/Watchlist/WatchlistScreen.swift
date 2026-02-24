import SwiftUI

struct WatchlistScreen: View {
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        NavigationStack {
            Group {
                if store.watchlist.isEmpty {
                    emptyState
                } else {
                    watchlistContent
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Watchlist")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "bookmark.slash")
                .font(.system(size: 48))
                .foregroundStyle(Color.accentIndigo.opacity(0.5))
            Text("Nothing Here Yet")
                .font(.title3).fontWeight(.semibold)
            Text("Add movies, shows, or anime to your\nwatchlist to get notified about new releases.")
                .font(.subheadline)
                .foregroundStyle(Color.subtitleGray)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(32)
    }

    private var watchlistContent: some View {
        List {
            ForEach(store.watchlist) { item in
                WatchlistRow(item: item)
            }
            .onDelete { indices in
                let items = indices.map { store.watchlist[$0] }
                items.forEach { store.toggleWatchlist($0) }
            }
        }
        .listStyle(.insetGrouped)
    }
}

struct WatchlistRow: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(LinearGradient.accentGradient)
                .frame(width: 44, height: 60)
                .overlay {
                    Image(systemName: item.mediaType.icon)
                        .foregroundStyle(.white.opacity(0.7))
                }
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.subheadline).fontWeight(.medium)
                Text(item.mediaType.displayName)
                    .font(.caption)
                    .foregroundStyle(Color.subtitleGray)
            }
            Spacer()
            notificationToggle
        }
    }

    private var notificationToggle: some View {
        Button {
            store.toggleNotification(for: item)
        } label: {
            let isOn = store.isNotificationEnabled(for: item)
            Image(systemName: isOn ? "bell.fill" : "bell.slash")
                .foregroundStyle(isOn ? Color.accentIndigo : Color.subtitleGray)
                .font(.body)
        }
        .buttonStyle(.plain)
    }
}
