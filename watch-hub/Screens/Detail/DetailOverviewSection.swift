import SwiftUI

struct DetailOverviewSection: View {
    let overview: String
    let tagline: String
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Overview", systemImage: "doc.text")
                .font(.headline)
                .padding(.horizontal, 20)

            Text(overview)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(expanded ? nil : 4)
                .padding(.horizontal, 20)

            Button(expanded ? "Show less" : "Read more") {
                withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
            }
            .font(.caption.bold())
            .foregroundStyle(Color.accentIndigo)
            .padding(.horizontal, 20)
        }
    }
}
