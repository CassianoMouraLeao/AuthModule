import Foundation

/// Protocol that defines authentication operations.
/// The main app (BTW-ios) provides the concrete implementation
/// using Firebase, keeping this module free of any Firebase dependency.
///
/// This demonstrates the **Dependency Inversion Principle**:
/// - AuthModule defines the contract (protocol)
/// - BTW-ios provides the implementation (FirebaseAuthService)
public protocol AuthServiceProtocol: AnyObject {

    /// Sign in with Google. The implementation handles the Google Sign-In SDK + Firebase Auth.
    /// - Parameter presentingViewController: The UIViewController to present the Google Sign-In flow.
    func signInWithGoogle(presenting viewController: Any) async throws -> AuthUser

    /// Sign out the current user.
    func signOut() throws

    /// Returns the currently signed-in user, if any.
    var currentUser: AuthUser? { get }

    /// Whether a user is currently authenticated.
    var isAuthenticated: Bool { get }
}
