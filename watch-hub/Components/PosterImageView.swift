import SwiftUI

/// Async-loaded poster with gradient fallback.
struct PosterImageView: View {
    let url: String?
    let mediaType: MediaType
    var width: CGFloat = 150
    var height: CGFloat = 200

    var body: some View {
        Group {
            if let urlStr = url, let imgURL = URL(string: urlStr) {
                AsyncImage(url: imgURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure, .empty:
                        fallback
                    @unknown default:
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .frame(width: width, height: height)
        .clipped()
    }

    private var fallback: some View {
        ZStack {
            LinearGradient(
                colors: colorsFor(mediaType),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: mediaType.icon)
                .font(.largeTitle)
                .foregroundStyle(.white.opacity(0.5))
        }
    }

    private func colorsFor(_ type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.55, green: 0.22, blue: 0.68), Color(red: 0.28, green: 0.12, blue: 0.50)]
        case .tvShow: return [Color(red: 0.12, green: 0.38, blue: 0.68), Color(red: 0.08, green: 0.20, blue: 0.44)]
        case .anime: return [Color(red: 0.82, green: 0.26, blue: 0.42), Color(red: 0.50, green: 0.12, blue: 0.35)]
        }
    }
}
