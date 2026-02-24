import SwiftUI

struct DetailInfoBar: View {
    let detail: MediaDetail

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(chips, id: \.label) { chip in
                    infoChip(icon: chip.icon, label: chip.label, value: chip.value)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private struct Chip: Equatable {
        let icon: String; let label: String; let value: String
    }

    private var chips: [Chip] {
        var result: [Chip] = []
        if !detail.item.releaseDateFormatted.isEmpty, detail.item.releaseDateFormatted != "TBA" {
            result.append(.init(icon: "calendar", label: "Release", value: detail.item.releaseDateFormatted))
        }
        if let rt = detail.runtimeFormatted {
            result.append(.init(icon: "clock", label: "Runtime", value: rt))
        }
        if let seasons = detail.numberOfSeasons {
            result.append(.init(icon: "tv", label: "Seasons", value: "\(seasons)"))
        }
        if let eps = detail.numberOfEpisodes {
            result.append(.init(icon: "list.number", label: "Episodes", value: "\(eps)"))
        }
        // Deduplicate genres
        var seen = Set<String>()
        for genre in detail.genres {
            if seen.insert(genre).inserted {
                result.append(.init(icon: "tag", label: "Genre", value: genre))
            }
        }
        return result
    }

    private func infoChip(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color.accentCyan)
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color.subtitleGray)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
    }
}
