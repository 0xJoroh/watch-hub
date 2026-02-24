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

    private var showAuthSheet: Bool {
        auth.authState == .signIn || auth.authState == .otpVerify || auth.authState == .onboarding
    }

    private var authSheetBinding: Binding<Bool> {
        Binding(
            get: { showAuthSheet },
            set: { isVisible in
                if !isVisible && showAuthSheet {
                    auth.continueAsGuest()
                }
            }
        )
    }

    var body: some View {
        Group {
            if auth.authState == .splash {
                SplashScreen()
            } else {
                MainTabView()
                    .sheet(isPresented: authSheetBinding) {
                        authSheetContent
                    }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: auth.authState)
    }

    @ViewBuilder
    private var authSheetContent: some View {
        switch auth.authState {
        case .signIn:
            SignInScreen()
        case .otpVerify:
            OTPVerifyScreen()
        default:
            SignInScreen()
        }
    }
}
