import SwiftUI

struct TrendingNowSection: View {
    let items: [MediaItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader
            contentList
        }
    }

    private var sectionHeader: some View {
        HStack {
            Label("Trending Now", systemImage: "flame.fill")
                .font(.headline)
            Spacer()
            Text("See All")
                .font(.subheadline)
                .foregroundStyle(Color.accentIndigo)
        }
        .padding(.horizontal, 16)
    }

    private var contentList: some View {
        VStack(spacing: 10) {
            ForEach(Array(items.prefix(3).enumerated()), id: \.element.id) { index, item in
                TrendingRowNavigable(item: item, rank: index + 1)
            }
        }
        .padding(.horizontal, 16)
    }
}

struct TrendingRow: View {
    let item: MediaItem
    let rank: Int
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        HStack(spacing: 14) {
            rankLabel
            posterThumb
            infoColumn
            Spacer()
            actionArea
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }

    private var rankLabel: some View {
        Text("#\(rank)")
            .font(.title3).bold()
            .foregroundStyle(Color.accentIndigo.opacity(0.7))
            .frame(width: 32)
    }

    private var posterThumb: some View {
        PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: 50, height: 65)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius))
    }

    private var infoColumn: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.subheadline).fontWeight(.semibold)
                .lineLimit(1)
            Text(item.genres.prefix(2).joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(Color.subtitleGray)
            ratingStars
        }
    }

    private var ratingStars: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .font(.caption2)
                .foregroundStyle(.yellow)
            Text(item.formattedRating)
                .font(.caption2).bold()
                .foregroundStyle(.secondary)
        }
    }

    private var actionArea: some View {
        Button {
            store.toggleWatchlist(item)
        } label: {
            Image(systemName: store.isInWatchlist(item) ? "bookmark.fill" : "bookmark")
                .foregroundStyle(Color.accentIndigo)
                .font(.body)
        }
    }
}

// Wrapper row with NavigationLink
struct TrendingRowNavigable: View {
    let item: MediaItem
    let rank: Int

    var body: some View {
        NavigationLink(destination: DetailScreen(item: item)) {
            TrendingRow(item: item, rank: rank)
        }
        .buttonStyle(.plain)
    }
}
