import SwiftUI
import AuthenticationServices

// MARK: - Auth State
enum AuthState: Equatable {
    case splash, onboarding, signIn, otpVerify, authenticated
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
    @Published var generatedOTP = ""

    private let hasSeenOnboardingKey = "hasSeenOnboarding"
    private let isLoggedInKey = "isLoggedIn"
    private let userNameKey = "userName"
    private let userEmailKey = "userEmail"
    private let userAvatarKey = "userAvatar"

    init() { checkInitialState() }

    private func checkInitialState() {
        let loggedIn = UserDefaults.standard.bool(forKey: isLoggedInKey)
        if loggedIn {
            let name = UserDefaults.standard.string(forKey: userNameKey) ?? "Cinephile"
            let em = UserDefaults.standard.string(forKey: userEmailKey) ?? ""
            let avatar = UserDefaults.standard.string(forKey: userAvatarKey)
            currentUser = AppUser(name: name, email: em, avatarURL: avatar, provider: .email)
            authState = .authenticated
        } else {
            let hasSeen = UserDefaults.standard.bool(forKey: hasSeenOnboardingKey)
            authState = hasSeen ? .signIn : .splash
        }
    }

    func finishSplash() {
        let hasSeen = UserDefaults.standard.bool(forKey: hasSeenOnboardingKey)
        withAnimation(.easeInOut(duration: 0.5)) {
            authState = hasSeen ? .signIn : .onboarding
        }
    }

    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: hasSeenOnboardingKey)
        withAnimation(.easeInOut(duration: 0.4)) {
            authState = .signIn
        }
    }

    // MARK: - Email OTP
    func sendOTP() {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.contains("@") else {
            errorMessage = "Please enter a valid email"
            return
        }
        isLoading = true
        errorMessage = nil
        otpCode = ""
        // Generate a 6-digit code (in production this would be server-side)
        let code = String(format: "%06d", Int.random(in: 0...999999))
        generatedOTP = code
        NSLog("[Auth] OTP generated for %@: %@", trimmed, code)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.isLoading = false
            withAnimation(.easeInOut(duration: 0.4)) {
                self?.authState = .otpVerify
            }
        }
    }

    func verifyOTP() {
        guard otpCode.count == 6 else {
            errorMessage = "Enter the full 6-digit code"
            return
        }
        isLoading = true
        errorMessage = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self else { return }
            if self.otpCode == self.generatedOTP {
                let user = AppUser(name: self.nameFromEmail(self.email), email: self.email, avatarURL: nil, provider: .email)
                self.completeLogin(user)
            } else {
                self.isLoading = false
                self.errorMessage = "Invalid code. Please try again."
            }
        }
    }

    func resendOTP() {
        let code = String(format: "%06d", Int.random(in: 0...999999))
        generatedOTP = code
        otpCode = ""
        errorMessage = nil
        NSLog("[Auth] OTP resent: %@", code)
    }

    // MARK: - Apple Sign In
    func handleAppleSignIn(result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            if let cred = auth.credential as? ASAuthorizationAppleIDCredential {
                let name = [cred.fullName?.givenName, cred.fullName?.familyName]
                    .compactMap { $0 }.joined(separator: " ")
                let user = AppUser(
                    name: name.isEmpty ? "Apple User" : name,
                    email: cred.email ?? "",
                    avatarURL: nil,
                    provider: .apple
                )
                completeLogin(user)
            }
        case .failure(let error):
            NSLog("[Auth] Apple sign in error: %@", error.localizedDescription)
            errorMessage = "Apple sign in failed"
        }
    }

    // MARK: - Google Sign In (Mock)
    func signInWithGoogle() {
        isLoading = true
        errorMessage = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            let user = AppUser(name: "Google User", email: "user@gmail.com", avatarURL: nil, provider: .google)
            self?.completeLogin(user)
        }
    }

    // MARK: - Sign Out
    func signOut() {
        UserDefaults.standard.set(false, forKey: isLoggedInKey)
        currentUser = nil
        email = ""
        otpCode = ""
        generatedOTP = ""
        errorMessage = nil
        withAnimation(.easeInOut(duration: 0.4)) {
            authState = .signIn
        }
    }

    // MARK: - Helpers
    private func completeLogin(_ user: AppUser) {
        currentUser = user
        isLoading = false
        UserDefaults.standard.set(true, forKey: isLoggedInKey)
        UserDefaults.standard.set(user.name, forKey: userNameKey)
        UserDefaults.standard.set(user.email, forKey: userEmailKey)
        UserDefaults.standard.set(user.avatarURL, forKey: userAvatarKey)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            authState = .authenticated
        }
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
