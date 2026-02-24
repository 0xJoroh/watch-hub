import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeScreen()
                    .tag(0)
                    .toolbar(.hidden, for: .tabBar)
                SearchScreen()
                    .tag(1)
                    .toolbar(.hidden, for: .tabBar)
                WatchlistScreen()
                    .tag(2)
                    .toolbar(.hidden, for: .tabBar)
                SettingsScreen()
                    .tag(3)
                    .toolbar(.hidden, for: .tabBar)
            }
            .ignoresSafeArea()

            FloatingTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Floating Glass Tab Bar
struct FloatingTabBar: View {
    @Binding var selectedTab: Int

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill",      "Home"),
        ("magnifyingglass", "Explore"),
        ("bookmark.fill",   "Watchlist"),
        ("gearshape.fill",  "Settings")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                TabBarItem(
                    icon: tabs[i].icon,
                    label: tabs[i].label,
                    isSelected: selectedTab == i
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                        selectedTab = i
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                .shadow(color: .black.opacity(0.4), radius: 24, y: 8)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }
}

struct TabBarItem: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(LinearGradient.purpleCyan)
                            .frame(width: 42, height: 28)
                    }
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                        .foregroundStyle(isSelected ? .white : Color.subtitleGray)
                }
                Text(label)
                    .font(.system(size: 9, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? .white : Color.subtitleGray)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
