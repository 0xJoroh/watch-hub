import Foundation

struct SampleData {
    static let trending: [MediaItem] = [
        MediaItem(id: "1", title: "Dune: Part Three", posterURL: nil, backdropURL: nil, overview: "The epic conclusion to the Dune saga. Paul Atreides leads the Fremen in a final battle.", mediaType: .movie, rating: 8.7, releaseDate: "2025-11-20", genres: ["Sci-Fi", "Adventure"], isUpcoming: true),
        MediaItem(id: "2", title: "Stranger Things", posterURL: nil, backdropURL: nil, overview: "The final season of the beloved series. The kids face their ultimate challenge in the Upside Down.", mediaType: .tvShow, rating: 8.9, releaseDate: "2025-07-04", genres: ["Sci-Fi", "Horror", "Drama"], isUpcoming: true),
        MediaItem(id: "3", title: "Attack on Titan: Rebirth", posterURL: nil, backdropURL: nil, overview: "A new chapter begins in the world beyond the walls.", mediaType: .anime, rating: 9.1, releaseDate: "2025-10-15", genres: ["Action", "Fantasy"], isUpcoming: true),
        MediaItem(id: "4", title: "The Last of Us S3", posterURL: nil, backdropURL: nil, overview: "Joel and Ellie's journey continues in a post-apocalyptic world.", mediaType: .tvShow, rating: 8.8, releaseDate: "2025-08-12", genres: ["Drama", "Action"], isUpcoming: true),
        MediaItem(id: "5", title: "Spider-Man: Beyond", posterURL: nil, backdropURL: nil, overview: "Miles Morales swings into a new multiverse adventure.", mediaType: .movie, rating: 8.5, releaseDate: "2025-12-18", genres: ["Action", "Sci-Fi"], isUpcoming: true),
    ]

    static let upcoming: [MediaItem] = [
        MediaItem(id: "10", title: "Avatar 3: Fire and Ash", posterURL: nil, backdropURL: nil, overview: "Jake Sully explores the fire Na'vi tribes of Pandora.", mediaType: .movie, rating: 0.0, releaseDate: "2025-12-19", genres: ["Sci-Fi", "Adventure"], isUpcoming: true),
        MediaItem(id: "11", title: "Jujutsu Kaisen S3", posterURL: nil, backdropURL: nil, overview: "The Culling Game arc reaches its climax.", mediaType: .anime, rating: 0.0, releaseDate: "2025-10-01", genres: ["Action", "Supernatural"], isUpcoming: true),
        MediaItem(id: "12", title: "Wednesday S2", posterURL: nil, backdropURL: nil, overview: "Wednesday Addams returns for more mysteries at Nevermore.", mediaType: .tvShow, rating: 0.0, releaseDate: "2025-08-06", genres: ["Comedy", "Mystery"], isUpcoming: true),
        MediaItem(id: "13", title: "One Piece S2", posterURL: nil, backdropURL: nil, overview: "The Straw Hat crew sails into Alabasta.", mediaType: .tvShow, rating: 0.0, releaseDate: "2025-09-15", genres: ["Adventure", "Action"], isUpcoming: true),
        MediaItem(id: "14", title: "Blade Runner 2099", posterURL: nil, backdropURL: nil, overview: "A new replicant hunter emerges in a dying world.", mediaType: .tvShow, rating: 0.0, releaseDate: "2025-11-01", genres: ["Sci-Fi", "Thriller"], isUpcoming: true),
    ]

    static let continueWatching: [MediaItem] = [
        MediaItem(id: "20", title: "Breaking Bad", posterURL: nil, backdropURL: nil, overview: "A chemistry teacher turned drug lord.", mediaType: .tvShow, rating: 9.5, releaseDate: "2008-01-20", genres: ["Drama", "Crime"], isUpcoming: false),
        MediaItem(id: "21", title: "Demon Slayer", posterURL: nil, backdropURL: nil, overview: "Tanjiro's quest to save his sister continues.", mediaType: .anime, rating: 8.7, releaseDate: "2019-04-06", genres: ["Action", "Fantasy"], isUpcoming: false),
        MediaItem(id: "22", title: "The Bear", posterURL: nil, backdropURL: nil, overview: "A chef returns home to run the family restaurant.", mediaType: .tvShow, rating: 8.6, releaseDate: "2022-06-23", genres: ["Drama", "Comedy"], isUpcoming: false),
    ]
}
