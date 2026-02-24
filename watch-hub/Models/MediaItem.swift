import Foundation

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
