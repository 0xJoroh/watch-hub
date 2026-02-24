import SwiftUI

struct DetailHeroSection: View {
    let detail: MediaDetail
    @EnvironmentObject var store: WatchlistStore

    private var item: MediaItem { detail.item }
    private var inWatchlist: Bool { store.isInWatchlist(item) }
    private var notifOn: Bool { store.isNotificationEnabled(for: item) }

    var body: some View {
        ZStack(alignment: .bottom) {
            backdropImage
            overlayGradient
            bottomContent
        }
        .frame(height: 360)
    }

    private var backdropImage: some View {
        Group {
            let urlStr = item.backdropURL ?? item.posterURL ?? ""
            if let url = URL(string: urlStr) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: backdropFallback
                    }
                }
            } else {
                backdropFallback
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
    }

    private var backdropFallback: some View {
        LinearGradient(
            colors: gradientFor(item.mediaType),
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    private var overlayGradient: some View {
        LinearGradient(
            colors: [.clear, .black.opacity(0.85)],
            startPoint: .center, endPoint: .bottom
        )
    }

    private var bottomContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            typeBadge
            Text(item.title)
                .font(.title).bold()
                .foregroundStyle(.white)
                .lineLimit(2)
            if !detail.tagline.isEmpty {
                Text(detail.tagline)
                    .font(.subheadline).italic()
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(2)
            }
            ratingRow
            actionButtons
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    private var typeBadge: some View {
        Label(item.mediaType.displayName.uppercased(), systemImage: item.mediaType.icon)
            .font(.caption2.bold())
            .foregroundStyle(.white.opacity(0.9))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(.ultraThinMaterial, in: Capsule())
    }

    private var ratingRow: some View {
        HStack(spacing: 12) {
            if item.rating > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow).font(.caption)
                    Text(item.formattedRating).font(.subheadline).bold().foregroundStyle(.white)
                }
            }
            if let r = detail.runtimeFormatted, !r.isEmpty {
                Text(r).font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            if let s = detail.numberOfSeasons {
                Text("\(s) Season\(s == 1 ? "" : "s")")
                    .font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            if !detail.status.isEmpty {
                statusBadge(detail.status)
            }
        }
    }

    private func statusBadge(_ status: String) -> some View {
        let (color, icon): (Color, String) = {
            switch status {
            case "Returning Series": return (.green, "arrow.clockwise")
            case "Ended", "Canceled": return (.red, "xmark.circle")
            case "In Production", "Post Production": return (.orange, "wrench")
            case "Released": return (.blue, "checkmark.circle")
            default: return (.gray, "circle")
            }
        }()
        return Label(status, systemImage: icon)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(color.opacity(0.18), in: Capsule())
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            watchlistButton
            if inWatchlist { notifyButton }
        }
    }

    private var watchlistButton: some View {
        Button { store.toggleWatchlist(item) } label: {
            Label(inWatchlist ? "In Watchlist" : "Add to Watchlist",
                  systemImage: inWatchlist ? "checkmark" : "plus")
                .font(.subheadline.bold())
                .foregroundStyle(inWatchlist ? .black : .white)
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(inWatchlist ? Color.accentCyan : Color.accentIndigo, in: Capsule())
        }
    }

    private var notifyButton: some View {
        Button {
            store.toggleNotification(for: item, nextAirDate: detail.nextEpisodeAirDate)
        } label: {
            Image(systemName: notifOn ? "bell.fill" : "bell.slash")
                .font(.body)
                .foregroundStyle(notifOn ? .yellow : .white.opacity(0.6))
                .padding(10)
                .background(.ultraThinMaterial, in: Circle())
        }
    }

    private func gradientFor(_ type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.55, green: 0.22, blue: 0.68), Color(red: 0.25, green: 0.12, blue: 0.48)]
        case .tvShow: return [Color(red: 0.12, green: 0.35, blue: 0.65), Color(red: 0.08, green: 0.18, blue: 0.42)]
        case .anime: return [Color(red: 0.82, green: 0.25, blue: 0.42), Color(red: 0.48, green: 0.12, blue: 0.35)]
        }
    }
}


