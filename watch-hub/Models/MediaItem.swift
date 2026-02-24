import Foundation

// MARK: - Cast Member
struct CastMember: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let character: String
    let profilePath: String?

    var profileURL: String? {
        profilePath.map { "https://image.tmdb.org/t/p/w185\($0)" }
    }
}

// MARK: - Season
struct TVSeason: Identifiable, Codable, Hashable {
    let id: Int
    let seasonNumber: Int
    let name: String
    let episodeCount: Int
    let airDate: String?
    let posterPath: String?

    var posterURL: String? {
        posterPath.map { "https://image.tmdb.org/t/p/w342\($0)" }
    }

    var airDateFormatted: String {
        guard let airDate else { return "TBA" }
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        guard let d = fmt.date(from: airDate) else { return airDate }
        let out = DateFormatter(); out.dateFormat = "MMM yyyy"
        return out.string(from: d)
    }
}

// MARK: - Episode
struct TVEpisode: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let episodeNumber: Int
    let overview: String
    let airDate: String?
    let stillPath: String?
    let runtime: Int?

    var stillURL: String? {
        stillPath.map { "https://image.tmdb.org/t/p/w300\($0)" }
    }

    var airDateFormatted: String {
        guard let airDate else { return "TBA" }
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        guard let d = fmt.date(from: airDate) else { return airDate }
        let out = DateFormatter(); out.dateFormat = "MMM d, yyyy"
        return out.string(from: d)
    }
}

// MARK: - MediaDetail
struct MediaDetail {
    let item: MediaItem
    let tagline: String
    let runtime: Int?           // minutes (movies)
    let numberOfSeasons: Int?   // tv
    let numberOfEpisodes: Int?  // tv
    let cast: [CastMember]
    let seasons: [TVSeason]
    let genres: [String]
    let status: String
    let homepage: String?
    let nextEpisodeAirDate: String?

    var runtimeFormatted: String? {
        guard let r = runtime, r > 0 else { return nil }
        let h = r / 60; let m = r % 60
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m"
    }
}

enum MediaType: String, Codable, CaseIterable {
    case movie
    case tvShow
    case anime

    var displayName: String {
        switch self {
        case .movie: return "Movie"
        case .tvShow: return "TV Show"
        case .anime: return "Anime"
        }
    }

    var icon: String {
        switch self {
        case .movie: return "film"
        case .tvShow: return "tv"
        case .anime: return "sparkles.tv"
        }
    }
}

struct MediaItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let posterURL: String?
    let backdropURL: String?
    let overview: String
    let mediaType: MediaType
    let rating: Double
    let releaseDate: String?
    let genres: [String]
    let isUpcoming: Bool

    var formattedRating: String {
        String(format: "%.1f", rating)
    }

    var releaseYear: String {
        guard let releaseDate, releaseDate.count >= 4 else { return "—" }
        return String(releaseDate.prefix(4))
    }

    var releaseDateFormatted: String {
        guard let releaseDate else { return "TBA" }
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = inputFormatter.date(from: releaseDate) else { return releaseDate }
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "MMM d, yyyy"
        return outputFormatter.string(from: date)
    }

    var daysUntilRelease: Int? {
        guard let releaseDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: releaseDate) else { return nil }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day
        guard let days, days > 0 else { return nil }
        return days
    }
}
