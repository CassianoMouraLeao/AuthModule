import SwiftUI

/// The main login screen. This is the public entry point of the AuthModule.
public struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()

    private let authService: AuthServiceProtocol?
    private let onAuthenticated: ((AuthUser) -> Void)?
    private let onGuestAccess: (() -> Void)?

    /// Creates a LoginView.
    /// - Parameters:
    ///   - authService: The auth service implementation (e.g., FirebaseAuthService).
    ///   - onAuthenticated: Called when user successfully signs in.
    ///   - onGuestAccess: Called when user taps "Continue without account".
    public init(
        authService: AuthServiceProtocol? = nil,
        onAuthenticated: ((AuthUser) -> Void)? = nil,
        onGuestAccess: (() -> Void)? = nil
    ) {
        self.authService = authService
        self.onAuthenticated = onAuthenticated
        self.onGuestAccess = onGuestAccess
    }

    public var body: some View {
        ZStack {
            // Background
            backgroundView

            VStack(spacing: 0) {
                Spacer()

                // Logo & Welcome
                headerSection
                    .padding(.bottom, 48)

                // Sign-in buttons
                buttonsSection
                    .padding(.horizontal, 32)

                Spacer()

                // Footer
                footerSection
                    .padding(.bottom, 32)
            }

            // Loading overlay
            if viewModel.isLoading {
                loadingOverlay
            }
        }
        .onAppear {
            if let service = authService {
                viewModel.configure(with: service)
            }
            viewModel.onAuthSuccess = onAuthenticated
            viewModel.onGuestAccess = onGuestAccess
        }
        .alert("Sign In Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "An error occurred")
        }
    }

    // MARK: - Background

    private var backgroundView: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            // Top gradient accent
            VStack {
                EllipticalGradient(
                    colors: [
                        .cyan.opacity(0.15),
                        .blue.opacity(0.08),
                        .clear
                    ],
                    center: .top,
                    startRadiusFraction: 0.0,
                    endRadiusFraction: 0.7
                )
                .frame(height: 400)
                .ignoresSafeArea()

                Spacer()
            }

            // Bottom gradient
            VStack {
                Spacer()

                LinearGradient(
                    colors: [.clear, .cyan.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
                .ignoresSafeArea()
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 20) {
            // App icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .shadow(color: .cyan.opacity(0.4), radius: 16, x: 0, y: 8)

                Image(systemName: "person.crop.circle.badge.checkmark")
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 8) {
                Text("Welcome to BTW")
                    .font(.title.weight(.bold))
                    .foregroundStyle(.primary)

                Text("Sign in to access your portfolio\nand personalize your experience")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }
        }
    }

    // MARK: - Buttons Section

    private var buttonsSection: some View {
        VStack(spacing: 16) {
            // Google Sign-In button
            GoogleSignInButton {
                signInWithGoogle()
            }

            // Divider
            HStack(spacing: 16) {
                Rectangle()
                    .fill(Color(.separator))
                    .frame(height: 1)

                Text("or")
                    .font(.caption)
                    .foregroundStyle(.tertiary)

                Rectangle()
                    .fill(Color(.separator))
                    .frame(height: 1)
            }
            .padding(.vertical, 4)

            // Continue without account
            Button {
                viewModel.continueAsGuest()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 16, weight: .medium))

                    Text("Continue without account")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: 8) {
            Text("By continuing, you agree to our")
                .font(.caption2)
                .foregroundStyle(.quaternary)

            HStack(spacing: 4) {
                Text("Terms of Service")
                    .underline()
                Text("and")
                Text("Privacy Policy")
                    .underline()
            }
            .font(.caption2)
            .foregroundStyle(.tertiary)
        }
    }

    // MARK: - Loading Overlay

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.2)
                    .tint(.white)

                Text("Signing in...")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
            }
            .padding(32)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    // MARK: - Actions

    private func signInWithGoogle() {
        // Get the root UIViewController to present Google Sign-In
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return
        }

        // Find the topmost presented view controller
        var topVC = rootVC
        while let presented = topVC.presentedViewController {
            topVC = presented
        }

        viewModel.signInWithGoogle(presenting: topVC)
    }
}
