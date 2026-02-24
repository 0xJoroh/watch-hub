import Foundation
import Combine

@MainActor
final class MediaViewModel: ObservableObject {
    @Published var trending: [MediaItem] = []
    @Published var upcomingMovies: [MediaItem] = []
    @Published var upcomingTV: [MediaItem] = []
    @Published var searchResults: [MediaItem] = []
    @Published var isLoadingHome = false
    @Published var isLoadingSearch = false
    @Published var homeError: String?
    @Published var searchError: String?

    // Genre browsing
    @Published var movieGenres: [TMDBGenre] = []
    @Published var tvGenres: [TMDBGenre] = []
    @Published var genreResults: [MediaItem] = []
    @Published var isLoadingGenre = false
    @Published var selectedGenreId: Int? = nil
    @Published var discoverTab: TMDBMediaType = .movie

    private let service = TMDBService.shared
    private var searchTask: Task<Void, Never>?
    private var genreTask: Task<Void, Never>?

    var upcoming: [MediaItem] {
        (upcomingMovies + upcomingTV)
            .filter { $0.isUpcoming }
            .sorted { lhs, rhs in
                guard let l = lhs.daysUntilRelease else { return false }
                guard let r = rhs.daysUntilRelease else { return true }
                return l < r
            }
    }

    func loadHome() async {
        guard trending.isEmpty else { return }
        isLoadingHome = true
        homeError = nil
        do {
            async let t = service.fetchTrending()
            async let um = service.fetchUpcomingMovies()
            async let ut = service.fetchUpcomingTV()
            (trending, upcomingMovies, upcomingTV) = try await (t, um, ut)
            NSLog("[MediaVM] Loaded trending: \(trending.count), upcomingMovies: \(upcomingMovies.count), upcomingTV: \(upcomingTV.count)")
        } catch {
            NSLog("[MediaVM] loadHome error: \(error)")
            homeError = "Couldn't load content. Check your connection."
        }
        isLoadingHome = false
    }

    func loadGenres() async {
        guard movieGenres.isEmpty else { return }
        do {
            async let mg = service.fetchGenres(type: .movie)
            async let tg = service.fetchGenres(type: .tv)
            (movieGenres, tvGenres) = try await (mg, tg)
        } catch {
            NSLog("[MediaVM] loadGenres error: \(error)")
        }
    }

    func selectGenre(_ id: Int?, type: TMDBMediaType) {
        genreTask?.cancel()
        genreTask = nil
        selectedGenreId = id
        discoverTab = type
        guard let genreId = id else {
            // When "All" is tapped, load popular
            Task { await loadPopular(type: type) }
            return
        }
        genreTask = Task {
            isLoadingGenre = true
            defer { isLoadingGenre = false }
            do {
                let results = try await service.fetchByGenre(genreId: genreId, type: type)
                guard !Task.isCancelled else { return }
                genreResults = results
            } catch {
                if !Task.isCancelled { NSLog("[MediaVM] genre fetch error: \(error)") }
            }
        }
    }

    func loadPopular(type: TMDBMediaType) async {
        isLoadingGenre = true
        do {
            let results = try await service.fetchPopular(type: type)
            genreResults = results
        } catch {
            NSLog("[MediaVM] loadPopular error: \(error)")
        }
        isLoadingGenre = false
    }

    func search(query: String) {
        searchTask?.cancel()
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000) // debounce 0.4s
            guard !Task.isCancelled else { return }
            isLoadingSearch = true
            searchError = nil
            do {
                searchResults = try await service.search(query: query)
            } catch {
                if !Task.isCancelled {
                    searchError = "Search failed. Try again."
                }
            }
            isLoadingSearch = false
        }
    }
}
