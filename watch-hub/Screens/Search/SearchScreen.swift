import SwiftUI

struct SearchScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var mediaVM: MediaViewModel
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            Group {
                if searchText.isEmpty {
                    GenreBrowseView()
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

    private var loadingView: some View {
        VStack { Spacer(); ProgressView(); Spacer() }
    }

    private var noResults: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "film.slash")
                .font(.system(size: 48)).foregroundStyle(.secondary)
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
            .padding(.horizontal, 16).padding(.vertical, 8)
        }
    }
}

// MARK: - Genre Browse
struct GenreBrowseView: View {
    @EnvironmentObject var mediaVM: MediaViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                typeTabPicker
                genreChipsSection
                resultsSection
            }
            .padding(.vertical, 12)
        }
        .task { await mediaVM.loadGenres() }
    }

    private var typeTabPicker: some View {
        HStack(spacing: 0) {
            ForEach([TMDBMediaType.movie, .tv], id: \.self) { tab in
                let isSelected = mediaVM.discoverTab == tab
                Button {
                    guard mediaVM.discoverTab != tab else { return }
                    if let gId = mediaVM.selectedGenreId {
                        mediaVM.selectGenre(gId, type: tab)
                    } else {
                        mediaVM.discoverTab = tab
                    }
                } label: {
                    Text(tab == .movie ? "Movies" : "TV Shows")
                        .font(.subheadline).fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(isSelected ? Color.accentIndigo : Color.clear)
                        .foregroundStyle(isSelected ? .white : Color.accentIndigo)
                }
            }
        }
        .background(Color.accentIndigo.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }

    private var activeGenres: [TMDBGenre] {
        mediaVM.discoverTab == .movie ? mediaVM.movieGenres : mediaVM.tvGenres
    }

    private var genreChipsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                GenreChip(label: "All", icon: "square.grid.2x2.fill",
                          isSelected: mediaVM.selectedGenreId == nil) {
                    mediaVM.selectGenre(nil, type: mediaVM.discoverTab)
                }
                ForEach(activeGenres) { genre in
                    let sel = mediaVM.selectedGenreId == genre.id
                    GenreChip(label: genre.name, icon: iconForGenre(genre.name),
                              isSelected: sel) {
                        mediaVM.selectGenre(sel ? nil : genre.id, type: mediaVM.discoverTab)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    private var resultsSection: some View {
        let hasGenre = mediaVM.selectedGenreId != nil
        if !hasGenre {
            defaultPromo
                .id("promo")
        } else if mediaVM.isLoadingGenre {
            HStack { Spacer(); ProgressView(); Spacer() }
                .padding(.top, 40)
                .id("loading")
        } else {
            genreGrid
                .id(mediaVM.selectedGenreId)
        }
    }

    private var genreGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 14) {
            ForEach(mediaVM.genreResults) { item in
                NavigationLink(destination: DetailScreen(item: item)) {
                    GenreResultCard(item: item)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }

    private var defaultPromo: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 44))
                .foregroundStyle(LinearGradient.accentGradient)
                .padding(.top, 32)
            Text("Browse by Genre")
                .font(.title3).fontWeight(.bold)
            Text("Tap a genre chip above to explore\ntop movies and shows in that category.")
                .font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32)
    }

    private func iconForGenre(_ name: String) -> String {
        switch name.lowercased() {
        case "action": return "bolt.fill"
        case "adventure": return "map.fill"
        case "animation": return "paintbrush.fill"
        case "comedy": return "face.smiling.fill"
        case "crime": return "building.columns.fill"
        case "documentary": return "camera.fill"
        case "drama": return "theatermasks.fill"
        case "family": return "house.fill"
        case "fantasy": return "wand.and.stars"
        case "history": return "scroll.fill"
        case "horror": return "ghost.fill"
        case "music": return "music.note"
        case "mystery": return "questionmark.circle.fill"
        case "romance": return "heart.fill"
        case "science fiction", "sci-fi & fantasy": return "atom"
        case "thriller": return "eye.fill"
        case "war", "war & politics": return "shield.fill"
        case "western": return "star.fill"
        case "kids": return "balloon.fill"
        case "news": return "newspaper.fill"
        case "reality": return "tv.fill"
        case "soap": return "sparkles"
        case "talk": return "mic.fill"
        default: return "film.fill"
        }
    }
}

// MARK: - Genre Chip
struct GenreChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.caption)
                Text(label).font(.subheadline).fontWeight(.medium)
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(isSelected ? Color.accentIndigo : Color(.secondarySystemGroupedBackground))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.18), value: isSelected)
    }
}

// MARK: - Genre Result Card
struct GenreResultCard: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PosterImageView(url: item.posterURL, mediaType: item.mediaType,
                            width: .infinity, height: 200)
            .frame(maxWidth: .infinity).frame(height: 200)
            .clipped()
            infoFooter
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }

    private var infoFooter: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(item.title)
                .font(.caption).fontWeight(.semibold)
                .lineLimit(2)
            HStack(spacing: 4) {
                if item.rating > 0 {
                    Image(systemName: "star.fill").font(.system(size: 9)).foregroundStyle(.yellow)
                    Text(item.formattedRating).font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Text(item.releaseYear).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
    }
}

// MARK: - Search Result Row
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
        }
    }

    private var bookmarkBtn: some View {
        Button { store.toggleWatchlist(item) } label: {
            Image(systemName: store.isInWatchlist(item) ? "bookmark.fill" : "bookmark")
                .foregroundStyle(Color.accentIndigo).font(.title3)
        }
    }
}
