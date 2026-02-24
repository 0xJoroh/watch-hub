import SwiftUI

struct ContinueWatchingSection: View {
    let items: [MediaItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader
            scrollContent
        }
    }

    private var sectionHeader: some View {
        HStack {
            Label("In Your Watchlist", systemImage: "eye.fill")
                .font(.headline)
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private var scrollContent: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(items) { item in
                    WatchlistMiniCard(item: item)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct WatchlistMiniCard: View {
    let item: MediaItem

    var body: some View {
        VStack(spacing: 0) {
            posterArea
            infoArea
        }
        .frame(width: 130)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }

    private var posterArea: some View {
        ZStack {
            LinearGradient(
                colors: colorForType(item.mediaType),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 100)

            Image(systemName: item.mediaType.icon)
                .font(.title3)
                .foregroundStyle(.white.opacity(0.6))
        }
    }

    private var infoArea: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.caption).fontWeight(.semibold)
                .lineLimit(1)
            HStack(spacing: 3) {
                Image(systemName: "star.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(.yellow)
                Text(item.formattedRating)
                    .font(.caption2)
                    .foregroundStyle(Color.subtitleGray)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func colorForType(_ type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.6, green: 0.3, blue: 0.7), Color(red: 0.4, green: 0.2, blue: 0.55)]
        case .tvShow: return [Color(red: 0.2, green: 0.4, blue: 0.7), Color(red: 0.1, green: 0.25, blue: 0.5)]
        case .anime: return [Color(red: 0.8, green: 0.3, blue: 0.45), Color(red: 0.6, green: 0.15, blue: 0.35)]
        }
    }
}
