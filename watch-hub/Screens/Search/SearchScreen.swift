import SwiftUI

struct SearchScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var mediaVM: MediaViewModel
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            Group {
                if searchText.isEmpty {
                    emptyState
                } else if mediaVM.isLoadingSearch {
                    loadingView
                } else if mediaVM.searchResults.isEmpty {
                    noResults
                } else {
                    resultsList
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Discover")
            .searchable(text: $searchText, prompt: "Movies, shows, anime…")
            .onChange(of: searchText) { _, q in mediaVM.search(query: q) }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "magnifyingglass.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.accentIndigo.opacity(0.35))
            Text("Find Something to Watch")
                .font(.title3).fontWeight(.semibold)
            Text("Search movies, TV shows, or anime\nand add them to your watchlist.")
                .font(.subheadline).foregroundStyle(Color.subtitleGray)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(32)
    }

    private var loadingView: some View {
        VStack { Spacer(); ProgressView(); Spacer() }
    }

    private var noResults: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "film.slash")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No results for \"\(searchText)\"")
                .font(.subheadline).foregroundStyle(.secondary)
            Spacer()
        }
    }

    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(mediaVM.searchResults) { item in
                    SearchResultRow(item: item)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}

struct SearchResultRow: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        NavigationLink(destination: DetailScreen(item: item)) {
            HStack(spacing: 12) {
                PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: 54, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius))
                infoCol
                Spacer()
                bookmarkBtn
            }
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
        }
        .buttonStyle(.plain)
    }

    private var infoCol: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title).font(.subheadline).fontWeight(.semibold).lineLimit(2)
            Label(item.mediaType.displayName, systemImage: item.mediaType.icon)
                .font(.caption2).foregroundStyle(.secondary)
            if item.rating > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "star.fill").font(.caption2).foregroundStyle(.yellow)
                    Text(item.formattedRating).font(.caption2).foregroundStyle(.secondary)
                }
            }
            if item.releaseDate != nil {
                Text(item.releaseDateFormatted).font(.caption2).foregroundStyle(Color.subtitleGray)
            }
        }
    }

    private var bookmarkBtn: some View {
        Button { store.toggleWatchlist(item) } label: {
            Image(systemName: store.isInWatchlist(item) ? "bookmark.fill" : "bookmark")
                .foregroundStyle(Color.accentIndigo)
                .font(.title3)
        }
    }
}
