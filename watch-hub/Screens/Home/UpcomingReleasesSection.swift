import SwiftUI

struct UpcomingReleasesSection: View {
    let items: [MediaItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader
            scrollContent
        }
    }

    private var sectionHeader: some View {
        HStack {
            Label("Upcoming Releases", systemImage: "calendar.badge.clock")
                .font(.headline)
            Spacer()
            Text("See All")
                .font(.subheadline)
                .foregroundStyle(Color.accentIndigo)
        }
        .padding(.horizontal, 16)
    }

    private var scrollContent: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(items) { item in
                    UpcomingCard(item: item)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct UpcomingCard: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            posterArea
            titleArea
        }
        .frame(width: 150)
    }

    private var posterArea: some View {
        ZStack(alignment: .topTrailing) {
            posterPlaceholder
            bookmarkButton
            countdownBadge
        }
        .frame(width: 150, height: 200)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }

    private var posterPlaceholder: some View {
        ZStack {
            LinearGradient(
                colors: colorForType(item.mediaType),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 6) {
                Image(systemName: item.mediaType.icon)
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.7))
                Text(item.title)
                    .font(.caption2).bold()
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
        }
    }

    private var bookmarkButton: some View {
        Button {
            store.toggleWatchlist(item)
        } label: {
            Image(systemName: store.isInWatchlist(item) ? "bookmark.fill" : "bookmark")
                .font(.caption)
                .foregroundStyle(.white)
                .padding(6)
                .background(.ultraThinMaterial, in: Circle())
        }
        .padding(8)
    }

    private var countdownBadge: some View {
        VStack {
            Spacer()
            HStack {
                if let days = item.daysUntilRelease {
                    Text("\(days) days")
                        .font(.caption2).bold()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.accentIndigo, in: Capsule())
                }
                Spacer()
            }
            .padding(8)
        }
    }

    private var titleArea: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title)
                .font(.caption).fontWeight(.semibold)
                .lineLimit(1)
            Text(item.releaseDateFormatted)
                .font(.caption2)
                .foregroundStyle(Color.subtitleGray)
        }
    }

    private func colorForType(_ type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.6, green: 0.3, blue: 0.7), Color(red: 0.4, green: 0.2, blue: 0.55)]
        case .tvShow: return [Color(red: 0.2, green: 0.4, blue: 0.7), Color(red: 0.1, green: 0.25, blue: 0.5)]
        case .anime: return [Color(red: 0.8, green: 0.3, blue: 0.45), Color(red: 0.6, green: 0.15, blue: 0.35)]
        }
    }
}
