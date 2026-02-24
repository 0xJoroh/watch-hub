import SwiftUI

struct OTPVerifyScreen: View {
    @EnvironmentObject var auth: AuthManager
    @FocusState private var focused: Bool
    @State private var shake = false
    @State private var resendCooldown = 30
    @State private var timer: Timer?

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerIcon
                    titleSection
                    otpInputSection
                    verifyButton
                    resendSection
                    Spacer(minLength: 40)
                    backButton
                }
                .padding(.horizontal, 28)
                .padding(.top, 80)
                .padding(.bottom, 40)
            }
        }
        .onAppear { startCooldown(); focused = true }
        .onDisappear { timer?.invalidate() }
    }

    // MARK: - Header Icon
    private var headerIcon: some View {
        ZStack {
            Circle()
                .fill(Color.accentGold.opacity(0.08))
                .frame(width: 100, height: 100)
            Circle()
                .fill(Color.accentGold.opacity(0.15))
                .frame(width: 70, height: 70)
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 30))
                .foregroundStyle(LinearGradient.warmGlow)
        }
        .padding(.bottom, 28)
    }

    // MARK: - Title
    private var titleSection: some View {
        VStack(spacing: 10) {
            Text("Enter Verification Code")
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("We sent a 6-digit code to")
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
            Text(auth.email)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.accentGold)
        }
        .padding(.bottom, 36)
    }

    // MARK: - OTP Input
    private var otpInputSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                ForEach(0..<6, id: \.self) { index in
                    OTPDigitBox(digit: digitAt(index), isActive: auth.otpCode.count == index)
                }
            }
            .offset(x: shake ? -8 : 0)

            // Hidden text field for keyboard input
            TextField("", text: $auth.otpCode)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($focused)
                .frame(width: 1, height: 1)
                .opacity(0.01)
                .onChange(of: auth.otpCode) { _, newVal in
                    let filtered = String(newVal.prefix(6).filter { $0.isNumber })
                    if filtered != newVal { auth.otpCode = filtered }
                }

            if let err = auth.errorMessage {
                Text(err)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .onAppear { withAnimation(.default.repeatCount(3)) { shake = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shake = false }
                    }
            }

            // Show code hint for demo
            Text("Demo code: \(auth.generatedOTP)")
                .font(.caption2)
                .foregroundStyle(Color.textSecondary.opacity(0.5))
                .padding(.top, 4)
        }
        .padding(.bottom, 28)
        .onTapGesture { focused = true }
    }

    // MARK: - Verify Button
    private var verifyButton: some View {
        Button(action: auth.verifyOTP) {
            HStack(spacing: 8) {
                if auth.isLoading {
                    ProgressView().tint(.black).scaleEffect(0.8)
                }
                Text("Verify & Sign In")
                    .font(.headline.weight(.bold))
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                auth.otpCode.count == 6
                    ? LinearGradient.warmGlow
                    : LinearGradient(colors: [Color.white.opacity(0.15)], startPoint: .leading, endPoint: .trailing),
                in: Capsule()
            )
        }
        .disabled(auth.otpCode.count < 6 || auth.isLoading)
        .padding(.bottom, 20)
    }

    // MARK: - Resend
    private var resendSection: some View {
        HStack(spacing: 4) {
            Text("Didn't get the code?")
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
            if resendCooldown > 0 {
                Text("Resend in \(resendCooldown)s")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textSecondary.opacity(0.6))
            } else {
                Button("Resend") {
                    auth.resendOTP()
                    startCooldown()
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.accentGold)
            }
        }
    }

    // MARK: - Back
    private var backButton: some View {
        Button {
            auth.errorMessage = nil
            auth.otpCode = ""
            withAnimation { auth.authState = .signIn }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "arrow.left")
                Text("Back to Sign In")
            }
            .font(.subheadline)
            .foregroundStyle(Color.textSecondary)
        }
        .padding(.top, 20)
    }

    // MARK: - Helpers
    private func digitAt(_ index: Int) -> String {
        guard index < auth.otpCode.count else { return "" }
        let i = auth.otpCode.index(auth.otpCode.startIndex, offsetBy: index)
        return String(auth.otpCode[i])
    }

    private func startCooldown() {
        resendCooldown = 30
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            DispatchQueue.main.async {
                if resendCooldown > 0 { resendCooldown -= 1 }
                else { timer?.invalidate() }
            }
        }
    }
}

// MARK: - OTP Digit Box
struct OTPDigitBox: View {
    let digit: String
    let isActive: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    isActive ? Color.accentGold : (digit.isEmpty ? Color.white.opacity(0.08) : Color.accentGold.opacity(0.4)),
                    lineWidth: isActive ? 2 : 1
                )
            Text(digit)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: 48, height: 56)
        .scaleEffect(isActive ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isActive)
    }
}
