import Foundation
import SwiftUI

/// ViewModel that manages the authentication flow state.
@MainActor
public final class AuthViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published public var authState: AuthState = .unauthenticated
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    @Published public var showError: Bool = false

    // MARK: - Properties

    private var authService: AuthServiceProtocol?

    /// Callback triggered when authentication succeeds.
    public var onAuthSuccess: ((AuthUser) -> Void)?

    /// Callback triggered when user chooses to continue as guest.
    public var onGuestAccess: (() -> Void)?

    // MARK: - UserDefaults Keys

    private static let isLoggedInKey = "isUserLoggedIn"
    private static let userDataKey = "cachedAuthUser"

    // MARK: - Init

    public init() {}

    // MARK: - Configuration

    /// Injects the auth service implementation from the main app.
    public func configure(with service: AuthServiceProtocol) {
        self.authService = service

        // Check if user is already authenticated
        if let user = service.currentUser {
            authState = .authenticated(user)
        }
    }

    // MARK: - Auth Actions

    /// Initiates Google Sign-In flow.
    /// - Parameter viewController: The presenting UIViewController (passed as Any to avoid UIKit import in the module).
    public func signInWithGoogle(presenting viewController: Any) {
        guard let service = authService else {
            showErrorMessage("Auth service not configured")
            return
        }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let user = try await service.signInWithGoogle(presenting: viewController)
                authState = .authenticated(user)
                saveUserSession(user)
                onAuthSuccess?(user)
            } catch {
                showErrorMessage(error.localizedDescription)
            }
            isLoading = false
        }
    }

    /// Continue without account (guest mode).
    public func continueAsGuest() {
        let guest = AuthUser.guest()
        authState = .authenticated(guest)
        saveUserSession(guest)
        onGuestAccess?()
    }

    /// Sign out the current user.
    public func signOut() {
        try? authService?.signOut()
        authState = .unauthenticated
        clearUserSession()
    }

    // MARK: - Session Persistence

    private func saveUserSession(_ user: AuthUser) {
        UserDefaults.standard.set(true, forKey: Self.isLoggedInKey)
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: Self.userDataKey)
        }
    }

    private func clearUserSession() {
        UserDefaults.standard.set(false, forKey: Self.isLoggedInKey)
        UserDefaults.standard.removeObject(forKey: Self.userDataKey)
    }

    /// Checks if user was previously logged in.
    public static func isLoggedIn() -> Bool {
        UserDefaults.standard.bool(forKey: isLoggedInKey)
    }

    /// Loads cached user data from previous session.
    public static func cachedUser() -> AuthUser? {
        guard let data = UserDefaults.standard.data(forKey: userDataKey) else { return nil }
        return try? JSONDecoder().decode(AuthUser.self, from: data)
    }

    // MARK: - Error Handling

    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
}
