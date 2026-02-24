import SwiftUI
import UserNotifications

@main
struct WatchHubApp: App {
    @StateObject private var watchlistStore = WatchlistStore()
    @StateObject private var mediaVM = MediaViewModel()
    @StateObject private var auth = AuthManager.shared

    init() {
        UNUserNotificationCenter.current().delegate = NotificationService.shared
    }

    var body: some Scene {
        WindowGroup {
            RootRouter()
                .environmentObject(watchlistStore)
                .environmentObject(mediaVM)
                .environmentObject(auth)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootRouter: View {
    @EnvironmentObject var auth: AuthManager

    var body: some View {
        Group {
            switch auth.authState {
            case .splash:
                SplashScreen()
            case .onboarding:
                OnboardingScreen()
            case .signIn:
                SignInScreen()
            case .otpVerify:
                OTPVerifyScreen()
            case .authenticated:
                MainTabView()
            case .guest:
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: auth.authState)
    }
}
