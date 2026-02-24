import SwiftUI

struct DetailSeasonsSection: View {
    let seasons: [TVSeason]
    @State private var selectedSeason: TVSeason?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "list.bullet.rectangle.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentCyan)
                Text("Seasons")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(seasons) { season in
                        SeasonCard(season: season, isSelected: selectedSeason?.id == season.id)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedSeason = selectedSeason?.id == season.id ? nil : season
                                }
                            }
                    }
                }
                .padding(.horizontal, 20)
            }

            if let season = selectedSeason {
                seasonDetail(season)
                    .padding(.horizontal, 20)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private func seasonDetail(_ season: TVSeason) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(season.name)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
            HStack(spacing: 16) {
                Label("\(season.episodeCount) episodes", systemImage: "play.rectangle.on.rectangle")
                    .font(.caption).foregroundStyle(Color.subtitleGray)
                if season.airDate != nil {
                    Label(season.airDateFormatted, systemImage: "calendar")
                        .font(.caption).foregroundStyle(Color.subtitleGray)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
    }
}

struct SeasonCard: View {
    let season: TVSeason
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            posterView
            Text(season.name)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text("\(season.episodeCount) eps")
                .font(.caption2).foregroundStyle(Color.subtitleGray)
        }
        .frame(width: 90)
        .padding(8)
        .background(isSelected ? Color.accentIndigo.opacity(0.15) : Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius)
                .strokeBorder(isSelected ? Color.accentCyan : Color.white.opacity(0.08), lineWidth: isSelected ? 1.5 : 0.8)
        )
    }

    private var posterView: some View {
        Group {
            if let url = season.posterURL.flatMap(URL.init) {
                AsyncImage(url: url) { phase in
                    if case .success(let img) = phase {
                        img.resizable().scaledToFill()
                            .frame(width: 74, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else {
                        fallbackPoster
                    }
                }
            } else {
                fallbackPoster
            }
        }
    }

    private var fallbackPoster: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.white.opacity(0.07))
            .frame(width: 74, height: 100)
            .overlay(Image(systemName: "tv").foregroundStyle(Color.subtitleGray))
    }
}
