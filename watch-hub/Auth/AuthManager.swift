import SwiftUI
import AuthenticationServices
@preconcurrency import Auth

// MARK: - Auth State
enum AuthState: Equatable {
    case splash, onboarding, signIn, otpVerify, authenticated, guest
}

// MARK: - Auth Manager
@MainActor
final class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var authState: AuthState = .splash
    @Published var currentUser: AppUser?
    @Published var email = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var otpCode = ""

    private let hasSeenOnboardingKey = "hasSeenOnboarding"
    private var authClient: AuthClient { SupabaseService.client }

    init() { checkInitialState() }

    var isGuest: Bool { authState == .guest }

    private func checkInitialState() {
        Task {
            if let session = try? await authClient.session {
                let user = mapUser(session.user)
                self.currentUser = user
                self.authState = .authenticated
            } else {
                let hasSeen = UserDefaults.standard.bool(forKey: hasSeenOnboardingKey)
                self.authState = hasSeen ? .signIn : .splash
            }
        }
    }

    func finishSplash() {
        let hasSeen = UserDefaults.standard.bool(forKey: hasSeenOnboardingKey)
        withAnimation(.easeInOut(duration: 0.5)) {
            authState = hasSeen ? .signIn : .onboarding
        }
    }

    func continueAsGuest() {
        UserDefaults.standard.set(true, forKey: hasSeenOnboardingKey)
        withAnimation(.easeInOut(duration: 0.4)) { authState = .guest }
    }

    func showSignIn() {
        withAnimation(.easeInOut(duration: 0.4)) { authState = .signIn }
    }

    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: hasSeenOnboardingKey)
        withAnimation(.easeInOut(duration: 0.4)) { authState = .signIn }
    }

    // MARK: - Email OTP
    func sendOTP() {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.contains("@") else {
            errorMessage = "Please enter a valid email"; return
        }
        isLoading = true
        errorMessage = nil
        otpCode = ""
        Task {
            do {
                try await authClient.signInWithOTP(email: trimmed)
                NSLog("[Auth] OTP sent to %@", trimmed)
                self.isLoading = false
                withAnimation(.easeInOut(duration: 0.4)) { self.authState = .otpVerify }
            } catch {
                NSLog("[Auth] OTP send error: %@", error.localizedDescription)
                self.isLoading = false
                self.errorMessage = "Failed to send code. Try again."
            }
        }
    }

    func verifyOTP() {
        guard otpCode.count == 6 else {
            errorMessage = "Enter the full 6-digit code"; return
        }
        isLoading = true
        errorMessage = nil
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        Task {
            do {
                let session = try await authClient.verifyOTP(
                    email: trimmedEmail,
                    token: otpCode,
                    type: .email
                )
                NSLog("[Auth] OTP verified for %@", trimmedEmail)
                let user = mapUser(session.user)
                self.currentUser = user
                self.isLoading = false
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    self.authState = .authenticated
                }
            } catch {
                NSLog("[Auth] OTP verify error: %@", error.localizedDescription)
                self.isLoading = false
                self.errorMessage = "Invalid code. Please try again."
            }
        }
    }

    func resendOTP() {
        otpCode = ""
        errorMessage = nil
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        Task {
            do {
                try await authClient.signInWithOTP(email: trimmed)
                NSLog("[Auth] OTP resent to %@", trimmed)
            } catch {
                self.errorMessage = "Failed to resend. Try again."
            }
        }
    }

    // MARK: - Apple Sign In
    func handleAppleSignIn(result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            guard let cred = auth.credential as? ASAuthorizationAppleIDCredential,
                  let idTokenData = cred.identityToken,
                  let idToken = String(data: idTokenData, encoding: .utf8) else {
                errorMessage = "Could not get Apple ID token"; return
            }
            let name = [cred.fullName?.givenName, cred.fullName?.familyName]
                .compactMap { $0 }.joined(separator: " ")
            isLoading = true
            Task {
                do {
                    let session = try await authClient.signInWithIdToken(
                        credentials: .init(provider: .apple, idToken: idToken)
                    )
                    NSLog("[Auth] Apple sign in success")
                    var user = mapUser(session.user)
                    if !name.isEmpty {
                        user = AppUser(name: name, email: user.email, avatarURL: user.avatarURL, provider: .apple)
                    }
                    self.currentUser = user
                    self.isLoading = false
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        self.authState = .authenticated
                    }
                } catch {
                    NSLog("[Auth] Apple sign in error: %@", error.localizedDescription)
                    self.isLoading = false
                    self.errorMessage = "Apple sign in failed"
                }
            }
        case .failure(let error):
            NSLog("[Auth] Apple cancelled: %@", error.localizedDescription)
        }
    }

    // MARK: - Google (requires GoogleSignIn SDK)
    func signInWithGoogle() {
        errorMessage = "Google Sign-In requires additional SDK configuration."
    }

    // MARK: - Sign Out
    func signOut() {
        Task {
            try? await authClient.signOut()
            self.currentUser = nil
            self.email = ""
            self.otpCode = ""
            self.errorMessage = nil
            withAnimation(.easeInOut(duration: 0.4)) { self.authState = .signIn }
        }
    }

    func signOutToGuest() {
        Task {
            try? await authClient.signOut()
            self.currentUser = nil
            self.email = ""
            self.otpCode = ""
            self.errorMessage = nil
            withAnimation(.easeInOut(duration: 0.4)) { self.authState = .guest }
        }
    }

    // MARK: - Helpers
    private func mapUser(_ user: Supabase.User) -> AppUser {
        let meta = user.userMetadata
        let name = meta["full_name"]?.value as? String
            ?? meta["name"]?.value as? String
            ?? nameFromEmail(user.email ?? "")
        let avatar = meta["avatar_url"]?.value as? String
        let providerStr = user.appMetadata["provider"]?.value as? String ?? "email"
        let provider: AuthProvider = providerStr.contains("apple") ? .apple
            : providerStr.contains("google") ? .google : .email
        return AppUser(name: name, email: user.email ?? "", avatarURL: avatar, provider: provider)
    }

    private func nameFromEmail(_ email: String) -> String {
        let local = email.components(separatedBy: "@").first ?? "User"
        return local.capitalized
    }
}

// MARK: - User Model
struct AppUser {
    let name: String
    let email: String
    let avatarURL: String?
    let provider: AuthProvider
}

enum AuthProvider: String {
    case apple, google, email
    var displayName: String {
        switch self {
        case .apple: return "Apple"
        case .google: return "Google"
        case .email: return "Email"
        }
    }
}
