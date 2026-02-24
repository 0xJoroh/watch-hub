import Foundation

// TMDB API service — key read from Info.plist (injected at build time)
final class TMDBService {
    static let shared = TMDBService()

    private let baseURL = "https://api.themoviedb.org/3"
    private let imageBase = "https://image.tmdb.org/t/p/w500"

    // Public TMDB read-only API key (v3 auth, no secret scope)
    private let apiKey = "4e44d9029b1270a757cddc766a1bcb63"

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

    // MARK: - Fetch genres
    func fetchGenres(type: TMDBMediaType) async throws -> [TMDBGenre] {
        let path = type == .movie ? "/genre/movie/list" : "/genre/tv/list"
        guard let url = url(path) else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(TMDBGenreResponse.self, from: data)
        return decoded.genres
    }

    // MARK: - Fetch by genre
    func fetchByGenre(genreId: Int, type: TMDBMediaType, page: Int = 1) async throws -> [MediaItem] {
        let path = type == .movie ? "/discover/movie" : "/discover/tv"
        return try await fetchList(path, extra: [
            "with_genres": "\(genreId)",
            "sort_by": "popularity.desc",
            "page": "\(page)"
        ])
    }

    // MARK: - Fetch detail
    func fetchDetail(for item: MediaItem) async throws -> MediaDetail {
        switch item.mediaType {
        case .movie: return try await fetchMovieDetail(id: item.id, baseItem: item)
        case .tvShow, .anime: return try await fetchTVDetail(id: item.id, baseItem: item)
        }
    }

    private func fetchMovieDetail(id: String, baseItem: MediaItem) async throws -> MediaDetail {
        guard let url = url("/movie/\(id)", extra: ["append_to_response": "credits"]) else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let r = try JSONDecoder().decode(TMDBMovieDetail.self, from: data)
        let genres: [String] = r.genres.map { $0.name }
        let updatedItem = MediaItem(
            id: baseItem.id, title: baseItem.title,
            posterURL: baseItem.posterURL, backdropURL: baseItem.backdropURL,
            overview: r.overview ?? baseItem.overview,
            mediaType: baseItem.mediaType, rating: baseItem.rating,
            releaseDate: baseItem.releaseDate, genres: genres,
            isUpcoming: baseItem.isUpcoming
        )
        let cast = (r.credits?.cast ?? []).prefix(15).map {
            CastMember(id: $0.id, name: $0.name, character: $0.character ?? "", profilePath: $0.profile_path)
        }
        return MediaDetail(
            item: updatedItem, tagline: r.tagline ?? "",
            runtime: r.runtime, numberOfSeasons: nil, numberOfEpisodes: nil,
            cast: Array(cast), seasons: [], genres: genres,
            status: r.status ?? "", homepage: r.homepage,
            nextEpisodeAirDate: nil
        )
    }

    private func fetchTVDetail(id: String, baseItem: MediaItem) async throws -> MediaDetail {
        guard let url = url("/tv/\(id)", extra: ["append_to_response": "credits"]) else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let r = try JSONDecoder().decode(TMDBTVDetail.self, from: data)
        let genres: [String] = r.genres.map { $0.name }
        let updatedItem = MediaItem(
            id: baseItem.id, title: baseItem.title,
            posterURL: baseItem.posterURL, backdropURL: baseItem.backdropURL,
            overview: r.overview ?? baseItem.overview,
            mediaType: baseItem.mediaType, rating: baseItem.rating,
            releaseDate: baseItem.releaseDate, genres: genres,
            isUpcoming: baseItem.isUpcoming
        )
        let cast = (r.credits?.cast ?? []).prefix(15).map {
            CastMember(id: $0.id, name: $0.name, character: $0.character ?? "", profilePath: $0.profile_path)
        }
        let seasons: [TVSeason] = (r.seasons ?? []).compactMap { s in
            guard s.season_number > 0 else { return nil }
            return TVSeason(id: s.id, seasonNumber: s.season_number, name: s.name,
                            episodeCount: s.episode_count ?? 0, airDate: s.air_date, posterPath: s.poster_path)
        }
        // Format next air date if available
        var nextAirFormatted: String? = nil
        if let nextAir = r.next_episode_to_air?.air_date {
            let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
            if let d = fmt.date(from: nextAir) {
                let out = DateFormatter(); out.dateFormat = "MMM d, yyyy"
                nextAirFormatted = out.string(from: d)
            } else {
                nextAirFormatted = nextAir
            }
        }

        return MediaDetail(
            item: updatedItem, tagline: r.tagline ?? "",
            runtime: r.episode_run_time?.first, numberOfSeasons: r.number_of_seasons,
            numberOfEpisodes: r.number_of_episodes,
            cast: Array(cast), seasons: seasons, genres: genres,
            status: r.status ?? "", homepage: r.homepage,
            nextEpisodeAirDate: nextAirFormatted
        )
    }

    // MARK: - Core fetch helper
    private func fetchList(_ path: String, extra: [String: String] = [:]) async throws -> [MediaItem] {
        guard let url = url(path, extra: extra) else { throw URLError(.badURL) }
        NSLog("[TMDB] Fetching: \(url.absoluteString)")
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse {
            NSLog("[TMDB] Response \(path): status=\(http.statusCode) bytes=\(data.count)")
            if http.statusCode != 200, let body = String(data: data, encoding: .utf8) {
                NSLog("[TMDB] Error body: \(body)")
            }
        }
        let decoded = try JSONDecoder().decode(TMDBResponse.self, from: data)
        NSLog("[TMDB] Decoded \(decoded.results.count) results for \(path)")
        return decoded.results.compactMap { mapResult($0) }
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

// MARK: - Public genre model
struct TMDBGenre: Decodable, Identifiable, Equatable {
    let id: Int
    let name: String
}

private struct TMDBGenreResponse: Decodable {
    let genres: [TMDBGenre]
}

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

private struct TMDBPrivateGenre: Decodable { let name: String }

private struct TMDBCreditsWrapper: Decodable {
    let cast: [TMDBCastMember]
}
private struct TMDBCastMember: Decodable {
    let id: Int
    let name: String
    let character: String?
    let profile_path: String?
}

private struct TMDBMovieDetail: Decodable {
    let overview: String?
    let tagline: String?
    let runtime: Int?
    let status: String?
    let homepage: String?
    let genres: [TMDBPrivateGenre]
    let credits: TMDBCreditsWrapper?
}

private struct TMDBNextEpisode: Decodable {
    let air_date: String?
    let name: String?
    let episode_number: Int?
    let season_number: Int?
}

private struct TMDBTVDetail: Decodable {
    let overview: String?
    let tagline: String?
    let status: String?
    let homepage: String?
    let episode_run_time: [Int]?
    let number_of_seasons: Int?
    let number_of_episodes: Int?
    let genres: [TMDBPrivateGenre]
    let credits: TMDBCreditsWrapper?
    let seasons: [TMDBSeason]?
    let next_episode_to_air: TMDBNextEpisode?
}

private struct TMDBSeason: Decodable {
    let id: Int
    let name: String
    let season_number: Int
    let episode_count: Int?
    let air_date: String?
    let poster_path: String?
}
