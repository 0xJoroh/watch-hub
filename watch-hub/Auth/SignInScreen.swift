import SwiftUI
import AuthenticationServices

struct SignInScreen: View {
    @EnvironmentObject var auth: AuthManager
    @FocusState private var emailFocused: Bool

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerArea
                    emailSection
                    dividerRow
                    socialButtons
                    footerText
                }
                .padding(.horizontal, 28)
            }
        }
    }

    private var headerArea: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.accentGold.opacity(0.10))
                    .frame(width: 80, height: 80)
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(LinearGradient.warmGlow)
            }
            Text("Welcome Back")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("Sign in to sync your watchlist")
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.top, 80)
        .padding(.bottom, 40)
    }

    private var emailSection: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "envelope.fill")
                    .foregroundStyle(emailFocused ? Color.accentGold : Color.textSecondary)
                    .font(.body)
                TextField("", text: $auth.email, prompt: Text("Your email").foregroundStyle(Color.textSecondary.opacity(0.7)))
                    .foregroundStyle(.white)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .focused($emailFocused)
                    .tint(.accentGold)
            }
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(emailFocused ? Color.accentGold.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 1)
            )

            Button(action: auth.sendOTP) {
                HStack(spacing: 8) {
                    if auth.isLoading {
                        ProgressView().tint(.black).scaleEffect(0.8)
                    }
                    Text("Send Verification Code")
                        .font(.headline.weight(.bold))
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(LinearGradient.warmGlow, in: Capsule())
            }
            .disabled(auth.isLoading)
            .opacity(auth.isLoading ? 0.7 : 1)

            if let err = auth.errorMessage {
                Text(err)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var dividerRow: some View {
        HStack(spacing: 16) {
            Rectangle().fill(Color.white.opacity(0.10)).frame(height: 1)
            Text("or").font(.caption).foregroundStyle(Color.textSecondary)
            Rectangle().fill(Color.white.opacity(0.10)).frame(height: 1)
        }
        .padding(.vertical, 28)
    }

    private var socialButtons: some View {
        VStack(spacing: 12) {
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                auth.handleAppleSignIn(result: result)
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 52)
            .clipShape(Capsule())

            Button(action: auth.signInWithGoogle) {
                HStack(spacing: 10) {
                    Image(systemName: "g.circle.fill")
                        .font(.title3)
                    Text("Continue with Google")
                        .font(.headline.weight(.semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1))
            }
        }
    }

    private var footerText: some View {
        VStack(spacing: 20) {
            Button(action: auth.continueAsGuest) {
                HStack(spacing: 6) {
                    Image(systemName: "person.crop.circle.dashed")
                        .font(.subheadline)
                    Text("Continue as Guest")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(Color.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.05), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1))
            }

            Text("By continuing, you agree to our Terms of Service and Privacy Policy.")
                .font(.caption2)
                .foregroundStyle(Color.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
        .padding(.bottom, 40)
    }
}
