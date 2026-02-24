import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                NavigationStack { HomeScreen(selectedTab: $selectedTab) }.tag(0).toolbar(.hidden, for: .tabBar)
                NavigationStack { SearchScreen() }.tag(1).toolbar(.hidden, for: .tabBar)
                NavigationStack { WatchlistScreen() }.tag(2).toolbar(.hidden, for: .tabBar)
                NavigationStack { SettingsScreen() }.tag(3).toolbar(.hidden, for: .tabBar)
            }
            .ignoresSafeArea()

            GlassTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Glass Tab Bar
struct GlassTabBar: View {
    @Binding var selectedTab: Int

    private let tabs: [(icon: String, iconFill: String, label: String)] = [
        ("house",        "house.fill",        "Home"),
        ("magnifyingglass", "sparkle.magnifyingglass", "Explore"),
        ("bookmark",     "bookmark.fill",     "Saved"),
        ("person",       "person.fill",       "Profile")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                GlassTabItem(
                    icon: selectedTab == i ? tabs[i].iconFill : tabs[i].icon,
                    label: tabs[i].label,
                    isSelected: selectedTab == i
                ) {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
                        selectedTab = i
                    }
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color.white.opacity(0.12), lineWidth: 0.8))
                .shadow(color: .black.opacity(0.45), radius: 28, y: 10)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
}

struct GlassTabItem: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(LinearGradient.warmGlow)
                            .frame(width: 46, height: 30)
                    }
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                        .foregroundStyle(isSelected ? .black : Color.textSecondary)
                }
                .frame(height: 30)
                Text(label)
                    .font(.system(size: 9, weight: isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? Color.accentGold : Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
