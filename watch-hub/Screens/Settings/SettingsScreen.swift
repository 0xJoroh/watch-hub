import SwiftUI

struct SettingsScreen: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Notifications") {
                    Label("Push Notifications", systemImage: "bell.badge")
                    Label("Email Alerts", systemImage: "envelope")
                }
                Section("Preferences") {
                    Label("Default Media Type", systemImage: "slider.horizontal.3")
                    Label("Language", systemImage: "globe")
                }
                Section("About") {
                    Label("Version 1.0", systemImage: "info.circle")
                    Label("Privacy Policy", systemImage: "hand.raised")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
        }
    }
}
