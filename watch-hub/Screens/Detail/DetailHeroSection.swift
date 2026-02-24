import SwiftUI

struct DetailHeroSection: View {
    let detail: MediaDetail
    @EnvironmentObject var store: WatchlistStore

    private var item: MediaItem { detail.item }
    private var inWatchlist: Bool { store.isInWatchlist(item) }
    private var notifOn: Bool { store.isNotificationEnabled(for: item) }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backdropImage
            bottomGradient
            bottomContent
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 460)
        .clipped()
    }

    // MARK: - Backdrop
    private var backdropImage: some View {
        GeometryReader { geo in
            Group {
                let urlStr = item.backdropURL ?? item.posterURL ?? ""
                if let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase {
                            img.resizable().scaledToFill()
                        } else { fallbackGradient }
                    }
                } else { fallbackGradient }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
    }

    private var fallbackGradient: some View {
        LinearGradient(
            colors: gradientFor(item.mediaType),
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    private var bottomGradient: some View {
        LinearGradient(
            stops: [
                .init(color: .clear, location: 0),
                .init(color: Color(red: 0.05, green: 0.05, blue: 0.10).opacity(0.6), location: 0.45),
                .init(color: Color(red: 0.05, green: 0.05, blue: 0.10), location: 1)
            ],
            startPoint: .top, endPoint: .bottom
        )
    }

    // MARK: - Bottom Content
    private var bottomContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            typeBadge
            Text(item.title)
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(.white)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            if !detail.tagline.isEmpty {
                Text(detail.tagline)
                    .font(.subheadline).italic()
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(2)
            }
            metaRow
            actionButtons
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
        .padding(.top, 80)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: Color(red: 0.05, green: 0.05, blue: 0.10), location: 0.35)
                ],
                startPoint: .top, endPoint: .bottom
            )
        )
    }

    private var typeBadge: some View {
        Label(item.mediaType.displayName.uppercased(), systemImage: item.mediaType.icon)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.white.opacity(0.9))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(.ultraThinMaterial, in: Capsule())
    }

    private var metaRow: some View {
        HStack(spacing: 8) {
            if item.rating > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow).font(.caption)
                    Text(item.formattedRating).font(.subheadline.weight(.bold)).foregroundStyle(.white)
                }
            }
            if let r = detail.runtimeFormatted, !r.isEmpty {
                metaPill(r)
            }
            if let s = detail.numberOfSeasons {
                metaPill("\(s) Season\(s == 1 ? "" : "s")")
            }
            if !detail.status.isEmpty {
                statusBadge(detail.status)
            }
        }
    }

    private func metaPill(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.white.opacity(0.75))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Color.white.opacity(0.10), in: Capsule())
    }

    private func statusBadge(_ status: String) -> some View {
        let (color, icon) = statusInfo(status)
        return Label(status, systemImage: icon)
            .font(.caption2.weight(.bold))
            .foregroundStyle(color)
            .padding(.horizontal, 7).padding(.vertical, 4)
            .background(color.opacity(0.18), in: Capsule())
    }

    private func statusInfo(_ status: String) -> (Color, String) {
        switch status {
        case "Returning Series": return (.green, "arrow.clockwise")
        case "Ended", "Canceled": return (.red, "xmark.circle")
        case "In Production", "Post Production": return (.orange, "wrench")
        case "Released": return (Color.accentCyan, "checkmark.circle")
        default: return (.gray, "circle")
        }
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 10) {
            watchlistButton
            if inWatchlist { notifyButton }
            shareButton
        }
        .padding(.top, 4)
    }

    private var watchlistButton: some View {
        Button { store.toggleWatchlist(item) } label: {
            Label(inWatchlist ? "Saved" : "Add to Watchlist",
                  systemImage: inWatchlist ? "checkmark" : "plus")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(inWatchlist ? .white : .black)
                .padding(.horizontal, 18).padding(.vertical, 12)
                .background(
                    inWatchlist
                    ? AnyShapeStyle(Color.white.opacity(0.15))
                    : AnyShapeStyle(Color.white),
                    in: Capsule()
                )
                .overlay(
                    Capsule().stroke(Color.white.opacity(inWatchlist ? 0.3 : 0), lineWidth: 1)
                )
        }
    }

    private var notifyButton: some View {
        Button {
            store.toggleNotification(for: item, nextAirDate: detail.nextEpisodeAirDate)
        } label: {
            Image(systemName: notifOn ? "bell.fill" : "bell")
                .font(.body.weight(.semibold))
                .foregroundStyle(notifOn ? .yellow : .white)
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.12), in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
        }
    }

    private var shareButton: some View {
        Button {
            let text = "\(item.title) — Check it out on WatchHub!"
            let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let vc = scene.windows.first?.rootViewController {
                vc.present(av, animated: true)
            }
        } label: {
            Image(systemName: "square.and.arrow.up")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.12), in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
        }
    }

    private func gradientFor(_ type: MediaType) -> [Color] {
        switch type {
        case .movie: return [Color(red: 0.45, green: 0.12, blue: 0.58), Color(red: 0.08, green: 0.04, blue: 0.20)]
        case .tvShow: return [Color(red: 0.08, green: 0.25, blue: 0.55), Color(red: 0.04, green: 0.10, blue: 0.28)]
        case .anime: return [Color(red: 0.72, green: 0.12, blue: 0.32), Color(red: 0.20, green: 0.04, blue: 0.14)]
        }
    }
}
