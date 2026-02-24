import SwiftUI

struct DetailOverviewSection: View {
    let overview: String
    let tagline: String
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "doc.text.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentCyan)
                Text("Overview")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 20)

            Text(overview)
                .font(.subheadline)
                .foregroundStyle(Color.subtitleGray)
                .lineLimit(expanded ? nil : 4)
                .padding(.horizontal, 20)
                .animation(.easeInOut(duration: 0.2), value: expanded)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
            } label: {
                HStack(spacing: 4) {
                    Text(expanded ? "Show less" : "Read more")
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.accentCyan)
            }
            .padding(.horizontal, 20)
        }
    }
}
