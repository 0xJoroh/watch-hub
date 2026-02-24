import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var mediaVM: MediaViewModel
    @State private var headerOpacity: Double = 0

    var body: some View {
        ZStack(alignment: .top) {
            darkBackground
            if mediaVM.isLoadingHome && mediaVM.trending.isEmpty {
                loadingView
            } else {
                contentScroll
            }
            floatingHeader
        }
        .ignoresSafeArea(edges: .top)
        .task { await mediaVM.loadHome() }
    }

    // MARK: - Background
    private var darkBackground: some View {
        Color(red: 0.05, green: 0.05, blue: 0.10)
            .ignoresSafeArea()
    }

    // MARK: - Floating header
    private var floatingHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text("WatchHub")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient.purpleCyan)
                Text("What's on tonight?")
                    .font(.caption)
                    .foregroundStyle(Color.subtitleGray)
            }
            Spacer()
            Circle()
                .fill(LinearGradient.purpleCyan)
                .frame(width: 36, height: 36)
                .overlay(
                    Text("W")
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(.white)
                )
        }
        .padding(.horizontal, 20)
        .padding(.top, 56)
        .padding(.bottom, 12)
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(headerOpacity)
                .ignoresSafeArea(edges: .top)
        }
    }

    // MARK: - Loading
    private var loadingView: some View {
        VStack(spacing: 18) {
            Spacer()
            ProgressView()
                .tint(Color.accentCyan)
                .scaleEffect(1.4)
            Text("Fetching latest titles…")
                .font(.subheadline)
                .foregroundStyle(Color.subtitleGray)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Content
    private var contentScroll: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                Color.clear.frame(height: 100)
                HeroCarouselSection(items: mediaVM.trending)
                    .padding(.bottom, 32)
                spotlightSection
                trendingSection
                continueSection
                Color.clear.frame(height: 110)
            }
        }
        .coordinateSpace(name: "scroll")
    }

    // MARK: - Spotlight (Upcoming)
    private var spotlightSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Coming Soon", icon: "clock.fill", color: .accentRose,
                destination: AnyView(MediaListScreen(title: "Coming Soon", items: mediaVM.upcoming)))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(mediaVM.upcoming.prefix(8)) { item in
                        NavigationLink(destination: DetailScreen(item: item)) {
                            SpotlightCard(item: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.bottom, 32)
    }

    // MARK: - Trending
    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Trending Now", icon: "flame.fill", color: .accentRose,
                destination: AnyView(MediaListScreen(title: "Trending Now", items: mediaVM.trending)))
            VStack(spacing: 10) {
                ForEach(Array(mediaVM.trending.prefix(5).enumerated()), id: \.element.id) { idx, item in
                    NavigationLink(destination: DetailScreen(item: item)) {
                        RankedRow(item: item, rank: idx + 1)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 32)
    }

    // MARK: - Continue Watching
    private var continueSection: some View {
        Group {
            if !store.watchlist.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: "My Watchlist", icon: "bookmark.fill", color: .accentCyan)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(store.watchlist.prefix(10)) { item in
                                NavigationLink(destination: DetailScreen(item: item)) {
                                    WatchlistMiniCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 32)
            }
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color
    var destination: AnyView? = nil

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
            Spacer()
            if let dest = destination {
                NavigationLink(destination: dest) {
                    HStack(spacing: 3) {
                        Text("See All")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.subtitleGray)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.subtitleGray)
                    }
                }
                .buttonStyle(.plain)
            } else {
                HStack(spacing: 3) {
                    Text("See All")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.subtitleGray)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color.subtitleGray)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Spotlight Card
struct SpotlightCard: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            posterArea
            Text(item.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .frame(width: 110, alignment: .leading)
            if let days = item.daysUntilRelease {
                Text(days == 0 ? "Today!" : "In \(days)d")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color.accentRose)
            }
        }
    }

    private var posterArea: some View {
        ZStack(alignment: .bottomLeading) {
            PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: 110, height: 155)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: .center, endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            typePill(item.mediaType)
                .padding(8)
        }
        .frame(width: 110, height: 155)
    }

    private func typePill(_ type: MediaType) -> some View {
        Text(type.displayName)
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(.ultraThinMaterial, in: Capsule())
    }
}

// MARK: - Ranked Row
struct RankedRow: View {
    let item: MediaItem
    let rank: Int

    var body: some View {
        HStack(spacing: 14) {
            rankNumber
            PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: 52, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            infoColumn
            Spacer()
            ratingBadge
        }
        .padding(14)
        .glassCard()
    }

    private var rankNumber: some View {
        Text("\(rank)")
            .font(.system(size: 28, weight: .black, design: .rounded))
            .foregroundStyle(rank <= 3 ? LinearGradient.purpleCyan : LinearGradient(colors: [Color.subtitleGray], startPoint: .top, endPoint: .bottom))
            .frame(width: 30)
    }

    private var infoColumn: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(item.genres.prefix(2).joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(Color.subtitleGray)
            Text(item.mediaType.displayName)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.accentCyan)
        }
    }

    private var ratingBadge: some View {
        VStack(spacing: 2) {
            Image(systemName: "star.fill")
                .font(.caption2)
                .foregroundStyle(.yellow)
            Text(item.formattedRating)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Watchlist Mini Card
struct WatchlistMiniCard: View {
    let item: MediaItem

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: 90, height: 130)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            LinearGradient(
                colors: [.clear, .black.opacity(0.75)],
                startPoint: .top, endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            Text(item.title)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .padding(7)
        }
        .frame(width: 90, height: 130)
    }
}
