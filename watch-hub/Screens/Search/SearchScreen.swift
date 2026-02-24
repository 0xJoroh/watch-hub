import SwiftUI

struct SearchScreen: View {
    @EnvironmentObject var store: WatchlistStore
    @EnvironmentObject var mediaVM: MediaViewModel
    @State private var searchText = ""
    @FocusState private var focused: Bool

    var body: some View {
        ZStack(alignment: .top) {
            darkBG
            VStack(spacing: 0) {
                searchHeader
                searchBody
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private var darkBG: some View {
        Color(red: 0.05, green: 0.05, blue: 0.10).ignoresSafeArea()
    }

    @ViewBuilder
    private var searchBody: some View {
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

    // MARK: - Header
    private var searchHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Explore")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.top, 60)

            searchBar
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
        .background(.ultraThinMaterial.opacity(0.95))
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(focused ? Color.accentCyan : Color.subtitleGray)
                TextField("Movies, shows, anime…", text: $searchText)
                    .foregroundStyle(.white)
                    .tint(Color.accentCyan)
                    .focused($focused)
                    .submitLabel(.search)
                    .onChange(of: searchText) { _, q in mediaVM.search(query: q) }
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.subtitleGray)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(focused ? Color.accentCyan.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
            )

            if focused {
                Button("Cancel") {
                    focused = false
                    searchText = ""
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.accentCyan)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: focused)
    }

    private var loadingView: some View {
        VStack { Spacer(); ProgressView().tint(Color.accentCyan); Spacer() }
    }

    private var noResults: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "film.slash")
                .font(.system(size: 52)).foregroundStyle(Color.subtitleGray)
            Text("No results for \"\(searchText)\"")
                .font(.subheadline).foregroundStyle(Color.subtitleGray)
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
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .padding(.bottom, 100)
        }
    }
}

// MARK: - Genre Browse View
struct GenreBrowseView: View {
    @EnvironmentObject var mediaVM: MediaViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                typeSegment
                genreChips
                resultsArea
            }
            .padding(.top, 18)
            .padding(.bottom, 110)
        }
        .task {
            await mediaVM.loadGenres()
            // Auto-load "All" popular content on first load
            if mediaVM.genreResults.isEmpty && mediaVM.selectedGenreId == nil {
                await mediaVM.loadPopular(type: mediaVM.discoverTab)
            }
        }
    }

    private var typeSegment: some View {
        HStack(spacing: 0) {
            ForEach([TMDBMediaType.movie, .tv], id: \.self) { tab in
                let sel = mediaVM.discoverTab == tab
                Button {
                    guard mediaVM.discoverTab != tab else { return }
                    mediaVM.discoverTab = tab
                    if let gId = mediaVM.selectedGenreId {
                        mediaVM.selectGenre(gId, type: tab)
                    } else {
                        Task { await mediaVM.loadPopular(type: tab) }
                    }
                } label: {
                    Text(tab == .movie ? "Movies" : "TV Shows")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(sel ? .black : .white.opacity(0.6))
                        .background(sel ? LinearGradient.warmGlow : LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom), in: Capsule())
                }
                .animation(.spring(response: 0.28, dampingFraction: 0.72), value: mediaVM.discoverTab)
            }
        }
        .padding(4)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
        .padding(.horizontal, 20)
    }

    private var activeGenres: [TMDBGenre] {
        mediaVM.discoverTab == .movie ? mediaVM.movieGenres : mediaVM.tvGenres
    }

    private var genreChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                GlassGenreChip(label: "All", icon: "square.grid.2x2.fill",
                               isSelected: mediaVM.selectedGenreId == nil) {
                    mediaVM.selectedGenreId = nil
                    Task { await mediaVM.loadPopular(type: mediaVM.discoverTab) }
                }
                ForEach(activeGenres) { genre in
                    let sel = mediaVM.selectedGenreId == genre.id
                    GlassGenreChip(label: genre.name, icon: iconForGenre(genre.name), isSelected: sel) {
                        if sel {
                            mediaVM.selectedGenreId = nil
                            Task { await mediaVM.loadPopular(type: mediaVM.discoverTab) }
                        } else {
                            mediaVM.selectGenre(genre.id, type: mediaVM.discoverTab)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    @ViewBuilder
    private var resultsArea: some View {
        if mediaVM.isLoadingGenre {
            HStack { Spacer(); ProgressView().tint(Color.accentCyan); Spacer() }
                .padding(.top, 50)
        } else if mediaVM.genreResults.isEmpty {
            emptyPromo
        } else {
            genreGrid
        }
    }

    private var genreGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 14) {
            ForEach(mediaVM.genreResults) { item in
                NavigationLink(destination: DetailScreen(item: item)) {
                    GlassGenreCard(item: item)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }

    private var emptyPromo: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(LinearGradient.warmGlow.opacity(0.15))
                    .frame(width: 90, height: 90)
                Image(systemName: "sparkles")
                    .font(.system(size: 38))
                    .foregroundStyle(LinearGradient.warmGlow)
            }
            .padding(.top, 30)
            Text("No results found")
                .font(.title3.weight(.black))
                .foregroundStyle(.white)
            Text("Try selecting a different genre\nor switching categories.")
                .font(.subheadline)
                .foregroundStyle(Color.subtitleGray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 40)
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

// MARK: - Glass Genre Chip
struct GlassGenreChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.caption.weight(.medium))
                Text(label).font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 14).padding(.vertical, 9)
            .foregroundStyle(isSelected ? .black : .white)
            .background(isSelected ? LinearGradient.warmGlow : LinearGradient(colors: [Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom), in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(isSelected ? 0 : 0.10), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.18), value: isSelected)
    }
}

// MARK: - Glass Genre Card
struct GlassGenreCard: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: .infinity, height: 190)
                    .frame(maxWidth: .infinity).frame(height: 190).clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                ratingChip.padding(8)
            }
            infoFooter
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
    }

    private var ratingChip: some View {
        Group {
            if item.rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill").font(.system(size: 9)).foregroundStyle(.yellow)
                    Text(item.formattedRating).font(.caption2.weight(.bold)).foregroundStyle(.white)
                }
                .padding(.horizontal, 7).padding(.vertical, 3)
                .background(.ultraThinMaterial, in: Capsule())
            }
        }
    }

    private var infoFooter: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.caption.weight(.semibold)).foregroundStyle(.white).lineLimit(2)
            Text(item.releaseYear)
                .font(.caption2).foregroundStyle(Color.subtitleGray)
        }
        .padding(.horizontal, 10).padding(.vertical, 9)
    }
}

// MARK: - Search Result Row
struct SearchResultRow: View {
    let item: MediaItem
    @EnvironmentObject var store: WatchlistStore

    var body: some View {
        NavigationLink(destination: DetailScreen(item: item)) {
            HStack(spacing: 14) {
                PosterImageView(url: item.posterURL, mediaType: item.mediaType, width: 54, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                infoCol
                Spacer()
                bookmarkBtn
            }
            .padding(14)
            .glassCard()
        }
        .buttonStyle(.plain)
    }

    private var infoCol: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(item.title)
                .font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(2)
            Label(item.mediaType.displayName, systemImage: item.mediaType.icon)
                .font(.caption2).foregroundStyle(Color.accentCyan)
            if item.rating > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill").font(.caption2).foregroundStyle(.yellow)
                    Text(item.formattedRating).font(.caption2).foregroundStyle(Color.subtitleGray)
                }
            }
        }
    }

    private var bookmarkBtn: some View {
        Button { store.toggleWatchlist(item) } label: {
            ZStack {
                Circle()
                    .fill(store.isInWatchlist(item) ? Color.accentGold.opacity(0.3) : Color.white.opacity(0.06))
                    .frame(width: 36, height: 36)
                Image(systemName: store.isInWatchlist(item) ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 14))
                    .foregroundStyle(store.isInWatchlist(item) ? Color.accentGold : Color.subtitleGray)
            }
        }
    }
}
