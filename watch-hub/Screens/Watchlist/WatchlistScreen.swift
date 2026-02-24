import SwiftUI

// MARK: - Filter

enum WatchlistFilter: String, CaseIterable {
    case all = "All"
    case movies = "Movies"
    case tvShows = "TV Shows"
    case anime = "Anime"

    var icon: String {
        switch self {
        case .all:     return "rectangle.stack.fill"
        case .movies:  return "film.fill"
        case .tvShows: return "tv.fill"
        case .anime:   return "sparkles.tv.fill"
        }
    }

    func matches(_ item: MediaItem) -> Bool {
        switch self {
        case .all:     return true
        case .movies:  return item.mediaType == .movie
        case .tvShows: return item.mediaType == .tvShow
        case .anime:   return item.mediaType == .anime
        }
    }
}

// MARK: - Screen

struct WatchlistScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @State private var activeFilter: WatchlistFilter = .all

    private var filtered: [MediaItem] {
        store.watchlist.filter { activeFilter.matches($0) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar
                Divider()
                Group {
                    if store.watchlist.isEmpty {
                        globalEmptyState
                    } else if filtered.isEmpty {
                        filteredEmptyState
                    } else {
                        watchlistList
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Watchlist")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { editButton }
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WatchlistFilter.allCases, id: \.self) { filter in
                    WatchlistFilterChip(
                        filter: filter,
                        count: countFor(filter),
                        isSelected: activeFilter == filter
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            activeFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color(.systemBackground))
    }

    private func countFor(_ filter: WatchlistFilter) -> Int {
        filter == .all ? store.watchlist.count : store.watchlist.filter { filter.matches($0) }.count
    }

    // MARK: - List

    private var watchlistList: some View {
        List {
            statsSection
            ForEach(filtered) { item in
                WatchlistRow(item: item)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .onDelete { indices in
                let items = indices.map { filtered[$0] }
                items.forEach { store.toggleWatchlist($0) }
            }
        }
        .listStyle(.plain)
        .animation(.easeInOut(duration: 0.25), value: filtered.map(\.id))
    }

    private var statsSection: some View {
        WatchlistStatsHeader(
            total: store.watchlist.count,
            notifyCount: store.notifications.values.filter { $0 }.count
        )
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    // MARK: - Empty States

    private var globalEmptyState: some View {
        EmptyStateView(
            icon: "bookmark.slash",
            title: "Nothing Here Yet",
            subtitle: "Add movies, shows, or anime to your\nwatchlist to track what you want to watch."
        )
    }

    private var filteredEmptyState: some View {
        EmptyStateView(
            icon: activeFilter.icon,
            title: "No \(activeFilter.rawValue)",
            subtitle: "You haven't added any \(activeFilter.rawValue.lowercased()) yet.\nDiscover some on the Explore tab."
        )
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var editButton: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            EditButton()
                .foregroundStyle(Color.accentIndigo)
        }
    }
}

// MARK: - Stats Header

struct WatchlistStatsHeader: View {
    let total: Int
    let notifyCount: Int

    var body: some View {
        HStack(spacing: 12) {
            StatPill(value: "\(total)", label: "Saved", icon: "bookmark.fill", color: .accentIndigo)
            StatPill(value: "\(notifyCount)", label: "Alerts On", icon: "bell.fill", color: .orange)
            Spacer()
        }
        .padding(.bottom, 4)
    }
}

struct StatPill: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
            Text(value)
                .font(.subheadline).fontWeight(.bold)
                .foregroundStyle(Color.primary)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.subtitleGray)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(color.opacity(0.08), in: Capsule())
    }
}

// MARK: - Watchlist Filter Chip

struct WatchlistFilterChip: View {
    let filter: WatchlistFilter
    let count: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: filter.icon)
                    .font(.caption.weight(.medium))
                Text(filter.rawValue)
                    .font(.subheadline).fontWeight(.medium)
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2).fontWeight(.bold)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.white.opacity(0.25) : Color.accentIndigo.opacity(0.12), in: Capsule())
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? .white : Color.primary)
            .background(isSelected ? Color.accentIndigo : Color(.secondarySystemBackground), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Row

struct WatchlistRow: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        HStack(spacing: 12) {
            posterThumbnail
            infoBlock
            Spacer(minLength: 0)
            notificationToggle
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: Poster

    private var posterThumbnail: some View {
        Group {
            if let url = item.posterURL.flatMap({ URL(string: $0) }) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                    default:
                        posterPlaceholder
                    }
                }
            } else {
                posterPlaceholder
            }
        }
        .frame(width: 52, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var posterPlaceholder: some View {
        LinearGradient.accentGradient
            .overlay {
                Image(systemName: item.mediaType.icon)
                    .foregroundStyle(.white.opacity(0.6))
            }
    }

    // MARK: Info

    private var infoBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.subheadline).fontWeight(.semibold)
                .lineLimit(2)
            mediaTypeBadge
            if item.rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(.yellow)
                    Text(item.formattedRating)
                        .font(.caption)
                        .foregroundStyle(Color.subtitleGray)
                }
            }
        }
    }

    private var mediaTypeBadge: some View {
        let color = badgeColor(for: item.mediaType)
        return Text(item.mediaType.displayName)
            .font(.caption2).fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .foregroundStyle(color)
            .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 4))
    }

    private func badgeColor(for type: MediaType) -> Color {
        switch type {
        case .movie:  return .blue
        case .tvShow: return .purple
        case .anime:  return .pink
        }
    }

    // MARK: Notification Toggle

    private var notificationToggle: some View {
        let isOn = store.isNotificationEnabled(for: item)
        return VStack(spacing: 4) {
            Button {
                store.toggleNotification(for: item)
            } label: {
                ZStack {
                    Circle()
                        .fill(isOn ? Color.orange.opacity(0.15) : Color(.tertiarySystemBackground))
                        .frame(width: 40, height: 40)
                    Image(systemName: isOn ? "bell.fill" : "bell.slash")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(isOn ? .orange : Color.subtitleGray)
                }
            }
            .buttonStyle(.plain)
            Text(isOn ? "On" : "Off")
                .font(.caption2)
                .foregroundStyle(isOn ? .orange : Color.subtitleGray)
        }
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.accentIndigo.opacity(0.08))
                    .frame(width: 90, height: 90)
                Image(systemName: icon)
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(
                        LinearGradient(colors: [.accentIndigo, .accentCyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            }
            Text(title)
                .font(.title3).fontWeight(.semibold)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(Color.subtitleGray)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(40)
    }
}
