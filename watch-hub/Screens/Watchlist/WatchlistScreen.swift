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
        ZStack(alignment: .top) {
            Color(red: 0.05, green: 0.05, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 0) {
                headerSection
                if store.watchlist.isEmpty {
                    globalEmpty
                } else {
                    VStack(spacing: 0) {
                        filterRow
                        if filtered.isEmpty {
                            filteredEmpty
                        } else {
                            listContent
                        }
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Watchlist")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("\(store.watchlist.count) titles saved")
                        .font(.caption)
                        .foregroundStyle(Color.subtitleGray)
                }
                Spacer()
                statsCapsules
            }
            .padding(.top, 60)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
        .background(.ultraThinMaterial.opacity(0.95))
    }

    private var statsCapsules: some View {
        HStack(spacing: 8) {
            MiniStatPill(
                value: "\(store.watchlist.count)",
                icon: "bookmark.fill",
                color: .accentIndigo
            )
            MiniStatPill(
                value: "\(store.notifications.values.filter { $0 }.count)",
                icon: "bell.fill",
                color: .orange
            )
        }
    }

    // MARK: - Filter Row
    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WatchlistFilter.allCases, id: \.self) { filter in
                    let count = countFor(filter)
                    WLFilterChip(
                        filter: filter,
                        count: count,
                        isSelected: activeFilter == filter
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                            activeFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    private func countFor(_ f: WatchlistFilter) -> Int {
        f == .all ? store.watchlist.count : store.watchlist.filter { f.matches($0) }.count
    }

    // MARK: - List
    private var listContent: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filtered) { item in
                    WatchlistCard(item: item)
                        .transition(.opacity.combined(with: .scale(scale: 0.97)))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 110)
            .animation(.easeInOut(duration: 0.22), value: filtered.map(\.id))
        }
    }

    // MARK: - Empty States
    private var globalEmpty: some View {
        VStack(spacing: 22) {
            Spacer()
            ZStack {
                Circle()
                    .fill(LinearGradient.purpleCyan.opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "bookmark.slash")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(LinearGradient.purpleCyan)
            }
            VStack(spacing: 8) {
                Text("Nothing Saved Yet")
                    .font(.title3.weight(.black)).foregroundStyle(.white)
                Text("Add movies and shows to track\nwhat you want to watch.")
                    .font(.subheadline).foregroundStyle(Color.subtitleGray)
                    .multilineTextAlignment(.center)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var filteredEmpty: some View {
        VStack(spacing: 22) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 80, height: 80)
                Image(systemName: activeFilter.icon)
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(Color.subtitleGray)
            }
            VStack(spacing: 8) {
                Text("No \(activeFilter.rawValue)")
                    .font(.title3.weight(.black)).foregroundStyle(.white)
                Text("You haven't saved any \(activeFilter.rawValue.lowercased()).")
                    .font(.subheadline).foregroundStyle(Color.subtitleGray)
                    .multilineTextAlignment(.center)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Mini Stat Pill
struct MiniStatPill: View {
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.caption2).foregroundStyle(color)
            Text(value).font(.caption.weight(.bold)).foregroundStyle(.white)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(color.opacity(0.15), in: Capsule())
        .overlay(Capsule().stroke(color.opacity(0.25), lineWidth: 0.8))
    }
}

// MARK: - Filter Chip
struct WLFilterChip: View {
    let filter: WatchlistFilter
    let count: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: filter.icon).font(.caption.weight(.medium))
                Text(filter.rawValue).font(.subheadline.weight(.medium))
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(isSelected ? Color.black.opacity(0.25) : Color.white.opacity(0.10), in: Capsule())
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 9)
            .foregroundStyle(isSelected ? .black : .white)
            .background(isSelected ? LinearGradient.purpleCyan : LinearGradient(colors: [Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom),
                        in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(isSelected ? 0 : 0.10), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Watchlist Card
struct WatchlistCard: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        HStack(spacing: 14) {
            poster
            infoBlock
            Spacer(minLength: 0)
            rightControls
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
    }

    // MARK: Poster
    private var poster: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let urlStr = item.posterURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase {
                            img.resizable().scaledToFill()
                        } else {
                            posterFallback
                        }
                    }
                } else {
                    posterFallback
                }
            }
            .frame(width: 62, height: 86)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            typeDot
                .offset(x: 4, y: -4)
        }
        .frame(width: 62, height: 86)
    }

    private var posterFallback: some View {
        LinearGradient.purpleCyan
            .overlay(Image(systemName: item.mediaType.icon).foregroundStyle(.white.opacity(0.5)))
    }

    private var typeDot: some View {
        Circle()
            .fill(typeColor)
            .frame(width: 10, height: 10)
            .overlay(Circle().stroke(Color(red: 0.05, green: 0.05, blue: 0.10), lineWidth: 1.5))
    }

    private var typeColor: Color {
        switch item.mediaType {
        case .movie:  return .blue
        case .tvShow: return Color.accentCyan
        case .anime:  return Color.accentRose
        }
    }

    // MARK: Info
    private var infoBlock: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(item.title)
                .font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(2)
            HStack(spacing: 5) {
                Text(item.mediaType.displayName)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(typeColor)
                    .padding(.horizontal, 6).padding(.vertical, 3)
                    .background(typeColor.opacity(0.15), in: Capsule())
                Text(item.releaseYear)
                    .font(.caption2).foregroundStyle(Color.subtitleGray)
            }
            if item.rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill").font(.caption2).foregroundStyle(.yellow)
                    Text(item.formattedRating).font(.caption2).foregroundStyle(Color.subtitleGray)
                }
            }
        }
    }

    // MARK: Right Controls
    private var rightControls: some View {
        let isOn = store.isNotificationEnabled(for: item)
        return VStack(spacing: 10) {
            NavigationLink(destination: DetailScreen(item: item)) {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.subtitleGray)
            }
            Spacer()
            Button {
                store.toggleNotification(for: item)
            } label: {
                ZStack {
                    Circle()
                        .fill(isOn ? Color.orange.opacity(0.2) : Color.white.opacity(0.06))
                        .frame(width: 36, height: 36)
                    Image(systemName: isOn ? "bell.fill" : "bell.slash")
                        .font(.system(size: 14))
                        .foregroundStyle(isOn ? .orange : Color.subtitleGray)
                }
            }
            .buttonStyle(.plain)
            Button {
                store.toggleWatchlist(item)
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 36, height: 36)
                    Image(systemName: "trash")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(red: 1.0, green: 0.35, blue: 0.35))
                }
            }
            .buttonStyle(.plain)
        }
        .frame(height: 86)
    }
}
