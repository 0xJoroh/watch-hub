import SwiftUI

struct HeroCarouselSection: View {
    let items: [MediaItem]
    @State private var currentIndex = 0

    var body: some View {
        VStack(spacing: 14) {
            TabView(selection: $currentIndex) {
                ForEach(Array(items.prefix(5).enumerated()), id: \.element.id) { idx, item in
                    HeroCard(item: item)
                        .padding(.horizontal, 20)
                        .tag(idx)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 440)

            PillPageIndicator(count: min(items.count, 5), current: currentIndex)
        }
    }
}

// MARK: - Hero Card
struct HeroCard: View {
    let item: MediaItem

    var body: some View {
        NavigationLink(destination: DetailScreen(item: item)) {
            ZStack(alignment: .bottomLeading) {
                heroBackground
                gradientOverlay
                cardContent
            }
            .frame(maxWidth: .infinity)
            .frame(height: 420)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
            )
        }
        .buttonStyle(.plain)
    }

    private var heroBackground: some View {
        Color.clear.overlay(
            Group {
                let urlStr = item.posterURL ?? item.backdropURL
                if let s = urlStr, let url = URL(string: s) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase {
                            img.resizable().scaledToFill()
                        } else {
                            fallbackGradient
                        }
                    }
                } else {
                    fallbackGradient
                }
            }
        )
        .clipped()
    }

    private var fallbackGradient: some View {
        LinearGradient(
            colors: gradientColors(for: item.mediaType),
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    private var gradientOverlay: some View {
        VStack(spacing: 0) {
            Spacer()
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black.opacity(0.55), location: 0.45),
                    .init(color: .black.opacity(0.92), location: 1)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 260)
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            typeBadgeRow
            Text(item.title)
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(.white)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            metaRow
            watchNowButton
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var typeBadgeRow: some View {
        HStack(spacing: 6) {
            Label(item.mediaType.displayName.uppercased(), systemImage: item.mediaType.icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 9).padding(.vertical, 5)
                .background(.ultraThinMaterial, in: Capsule())
            Spacer(minLength: 0)
            if item.rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill").font(.caption2).foregroundStyle(.yellow)
                    Text(item.formattedRating).font(.caption2.weight(.bold)).foregroundStyle(.white)
                }
                .padding(.horizontal, 9).padding(.vertical, 5)
                .background(.ultraThinMaterial, in: Capsule())
            }
        }
    }

    private var metaRow: some View {
        HStack(spacing: 8) {
            ForEach(item.genres.prefix(2), id: \.self) { g in
                Text(g)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.accentGold)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.accentGold.opacity(0.15), in: Capsule())
            }
            Spacer(minLength: 0)
            Text(item.releaseYear)
                .font(.caption).foregroundStyle(.white.opacity(0.6))
        }
    }

    private var watchNowButton: some View {
        HStack(spacing: 8) {
            Image(systemName: "play.fill")
                .font(.system(size: 12, weight: .bold))
            Text("View Details")
                .font(.subheadline.weight(.bold))
        }
        .foregroundStyle(.black)
        .padding(.horizontal, 22).padding(.vertical, 12)
        .background(LinearGradient.warmGlow, in: Capsule())
    }

    private func gradientColors(for type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.45, green: 0.12, blue: 0.58), Color(red: 0.12, green: 0.06, blue: 0.28)]
        case .tvShow: return [Color(red: 0.08, green: 0.25, blue: 0.55), Color(red: 0.04, green: 0.10, blue: 0.28)]
        case .anime: return [Color(red: 0.72, green: 0.12, blue: 0.32), Color(red: 0.32, green: 0.05, blue: 0.20)]
        }
    }
}

// MARK: - Pill Page Indicator
struct PillPageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == current
                          ? LinearGradient.warmGlow
                          : LinearGradient(colors: [Color.white.opacity(0.2)], startPoint: .top, endPoint: .bottom))
                    .frame(width: i == current ? 22 : 6, height: 6)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: current)
            }
        }
    }
}
