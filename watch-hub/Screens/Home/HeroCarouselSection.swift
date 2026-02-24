import SwiftUI

struct HeroCarouselSection: View {
    let items: [MediaItem]
    @State private var currentIndex = 0

    var body: some View {
        VStack(spacing: 12) {
            TabView(selection: $currentIndex) {
                ForEach(Array(items.prefix(5).enumerated()), id: \.element.id) { index, item in
                    HeroCard(item: item)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 220)

            PageIndicator(count: min(items.count, 5), current: currentIndex)
        }
        .padding(.horizontal, 4)
    }
}

struct HeroCard: View {
    let item: MediaItem

    var body: some View {
        NavigationLink(destination: DetailScreen(item: item)) {
            ZStack(alignment: .bottomLeading) {
                heroBackground
                heroOverlay
                heroContent
            }
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            .padding(.horizontal, 12)
        }
        .buttonStyle(.plain)
    }

    private var heroBackground: some View {
        Group {
            if let urlStr = item.backdropURL ?? item.posterURL, let imgURL = URL(string: urlStr) {
                AsyncImage(url: imgURL) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default:
                        LinearGradient(colors: gradientColors(for: item.mediaType),
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    }
                }
            } else {
                LinearGradient(colors: gradientColors(for: item.mediaType),
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
    }

    private var heroOverlay: some View {
        LinearGradient(
            colors: [.clear, .black.opacity(0.6)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var heroContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            Spacer()
            mediaTypeBadge
            Text(item.title)
                .font(.title2).bold()
                .foregroundStyle(.white)
            genreAndDate
        }
        .padding(20)
    }

    private var mediaTypeBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: item.mediaType.icon)
                .font(.caption2)
            Text(item.mediaType.displayName.uppercased())
                .font(.caption2).fontWeight(.bold)
        }
        .foregroundStyle(.white.opacity(0.9))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var genreAndDate: some View {
        HStack {
            Text(item.genres.prefix(2).joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
            Spacer()
            if let days = item.daysUntilRelease {
                Text("\(days)d left")
                    .font(.caption).bold()
                    .foregroundStyle(Color.accentCyan)
            }
        }
    }

    private func gradientColors(for type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.55, green: 0.22, blue: 0.68), Color(red: 0.25, green: 0.12, blue: 0.48)]
        case .tvShow: return [Color(red: 0.12, green: 0.35, blue: 0.65), Color(red: 0.08, green: 0.18, blue: 0.42)]
        case .anime: return [Color(red: 0.82, green: 0.25, blue: 0.42), Color(red: 0.48, green: 0.12, blue: 0.35)]
        }
    }
}

struct PageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                Circle()
                    .fill(i == current ? Color.accentIndigo : Color.gray.opacity(0.3))
                    .frame(width: i == current ? 8 : 6, height: i == current ? 8 : 6)
                    .animation(.easeInOut(duration: 0.2), value: current)
            }
        }
    }
}
