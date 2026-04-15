import Foundation

/// Represents the current authentication state of the app.
public enum AuthState: Equatable {
    /// User has not been determined yet (app launching).
    case loading
    /// User is not authenticated.
    case unauthenticated
    /// User is authenticated with their data.
    case authenticated(AuthUser)

    public var isAuthenticated: Bool {
        if case .authenticated = self { return true }
        return false
    }

    public var user: AuthUser? {
        if case .authenticated(let user) = self { return user }
        return nil
    }
}
