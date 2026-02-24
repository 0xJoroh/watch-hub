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

    private let service = TMDBService.shared
    private var searchTask: Task<Void, Never>?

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
