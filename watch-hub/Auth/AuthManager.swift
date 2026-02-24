import SwiftUI
import AuthenticationServices

// MARK: - Auth State
enum AuthState {
    case splash, onboarding, signIn, magicLink, authenticated
}

// MARK: - Auth Manager (Local mock — no backend)
@MainActor
final class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var authState: AuthState = .splash
    @Published var currentUser: AppUser?
    @Published var email = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var magicLinkSent = false

    private let hasSeenOnboardingKey = "hasSeenOnboarding"
    private let isLoggedInKey = "isLoggedIn"
    private let userNameKey = "userName"
    private let userEmailKey = "userEmail"
    private let userAvatarKey = "userAvatar"

    init() {
        checkInitialState()
    }

    private func checkInitialState() {
        let loggedIn = UserDefaults.standard.bool(forKey: isLoggedInKey)
        if loggedIn {
            let name = UserDefaults.standard.string(forKey: userNameKey) ?? "Cinephile"
            let email = UserDefaults.standard.string(forKey: userEmailKey) ?? ""
            let avatar = UserDefaults.standard.string(forKey: userAvatarKey)
            currentUser = AppUser(name: name, email: email, avatarURL: avatar, provider: .email)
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

    // MARK: - Email Magic Link
    func sendMagicLink() {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter your email"
            return
        }
        isLoading = true
        errorMessage = nil
        // Simulate network
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.isLoading = false
            self?.magicLinkSent = true
            self?.authState = .magicLink
        }
    }

    func confirmMagicLink() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self else { return }
            let user = AppUser(name: self.nameFromEmail(self.email), email: self.email, avatarURL: nil, provider: .email)
            self.completeLogin(user)
        }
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
        magicLinkSent = false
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
