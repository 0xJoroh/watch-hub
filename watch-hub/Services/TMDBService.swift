import Foundation

// TMDB API service — key read from Info.plist (injected at build time)
final class TMDBService {
    static let shared = TMDBService()

    private let baseURL = "https://api.themoviedb.org/3"
    private let imageBase = "https://image.tmdb.org/t/p/w500"

    private var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "TMDB_API_KEY") as? String ?? ""
    }

    private func url(_ path: String, extra: [String: String] = [:]) -> URL? {
        var comps = URLComponents(string: baseURL + path)
        var items: [URLQueryItem] = [URLQueryItem(name: "api_key", value: apiKey)]
        for (k, v) in extra { items.append(.init(name: k, value: v)) }
        comps?.queryItems = items
        return comps?.url
    }

    // MARK: - Fetch trending (movies + tv combined)
    func fetchTrending() async throws -> [MediaItem] {
        let movies = try await fetchList("/trending/movie/week")
        let shows  = try await fetchList("/trending/tv/week")
        return (movies + shows).sorted { $0.rating > $1.rating }
    }

    // MARK: - Fetch upcoming movies
    func fetchUpcomingMovies() async throws -> [MediaItem] {
        try await fetchList("/movie/upcoming", extra: ["region": "US"])
    }

    // MARK: - Fetch upcoming TV shows (on air)
    func fetchUpcomingTV() async throws -> [MediaItem] {
        try await fetchList("/tv/on_the_air")
    }

    // MARK: - Search multi
    func search(query: String) async throws -> [MediaItem] {
        guard !query.isEmpty else { return [] }
        return try await fetchList("/search/multi", extra: ["query": query])
    }

    // MARK: - Popular by type
    func fetchPopular(type: TMDBMediaType) async throws -> [MediaItem] {
        switch type {
        case .movie: return try await fetchList("/movie/popular")
        case .tv:    return try await fetchList("/tv/popular")
        }
    }

    // MARK: - Core fetch helper
    private func fetchList(_ path: String, extra: [String: String] = [:]) async throws -> [MediaItem] {
        guard let url = url(path, extra: extra) else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TMDBResponse.self, from: data)
        return response.results.compactMap { mapResult($0) }
    }

    private func mapResult(_ r: TMDBResult) -> MediaItem? {
        // Determine type from TMDB media_type or fields present
        let type: MediaType
        if let mt = r.media_type {
            switch mt {
            case "movie": type = .movie
            case "tv":    type = .tvShow
            default:      return nil  // skip person results
            }
        } else if r.title != nil {
            type = .movie
        } else {
            type = .tvShow
        }

        let title = r.title ?? r.name ?? "Unknown"
        let releaseDate = r.release_date ?? r.first_air_date
        let poster  = r.poster_path.map  { imageBase + $0 }
        let backdrop = r.backdrop_path.map { imageBase + $0 }
        let rating = r.vote_average ?? 0.0

        return MediaItem(
            id: "\(r.id)",
            title: title,
            posterURL: poster,
            backdropURL: backdrop,
            overview: r.overview ?? "",
            mediaType: type,
            rating: rating,
            releaseDate: releaseDate,
            genres: [],
            isUpcoming: isUpcoming(releaseDate)
        )
    }

    private func isUpcoming(_ dateStr: String?) -> Bool {
        guard let ds = dateStr else { return false }
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        guard let date = fmt.date(from: ds) else { return false }
        return date > Date()
    }
}

enum TMDBMediaType { case movie, tv }

// MARK: - Codable models
private struct TMDBResponse: Decodable {
    let results: [TMDBResult]
}

private struct TMDBResult: Decodable {
    let id: Int
    let title: String?
    let name: String?
    let overview: String?
    let poster_path: String?
    let backdrop_path: String?
    let vote_average: Double?
    let release_date: String?
    let first_air_date: String?
    let media_type: String?
}
