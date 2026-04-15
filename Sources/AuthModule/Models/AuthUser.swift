import Foundation

/// Represents an authenticated user. This is a Firebase-free model
/// that can be created from any auth provider.
public struct AuthUser: Equatable, Codable {
    public let uid: String
    public let displayName: String?
    public let email: String?
    public let photoURL: URL?
    public let isAnonymous: Bool

    public init(
        uid: String,
        displayName: String?,
        email: String?,
        photoURL: URL?,
        isAnonymous: Bool = false
    ) {
        self.uid = uid
        self.displayName = displayName
        self.email = email
        self.photoURL = photoURL
        self.isAnonymous = isAnonymous
    }

    /// Returns the user's initials from their display name.
    public var initials: String {
        guard let name = displayName, !name.isEmpty else { return "?" }
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }

    /// Returns the user's first name.
    public var firstName: String {
        guard let name = displayName else { return "User" }
        return String(name.split(separator: " ").first ?? "User")
    }

    /// A guest user for "Continue without account" flow.
    public static func guest() -> AuthUser {
        AuthUser(
            uid: "guest_\(UUID().uuidString)",
            displayName: "Guest User",
            email: nil,
            photoURL: nil,
            isAnonymous: true
        )
    }
}
