import XCTest
@testable import AuthModule

final class AuthModuleTests: XCTestCase {

    // MARK: - AuthUser Tests

    func testGuestUser() {
        let guest = AuthUser.guest()

        XCTAssertTrue(guest.isAnonymous)
        XCTAssertEqual(guest.displayName, "Guest User")
        XCTAssertNil(guest.email)
        XCTAssertNil(guest.photoURL)
    }

    func testUserInitials() {
        let user = AuthUser(
            uid: "1",
            displayName: "Cassiano Leao",
            email: "test@test.com",
            photoURL: nil
        )
        XCTAssertEqual(user.initials, "CL")
    }

    func testUserInitialsSingleName() {
        let user = AuthUser(
            uid: "1",
            displayName: "Cassiano",
            email: nil,
            photoURL: nil
        )
        XCTAssertEqual(user.initials, "CA")
    }

    func testUserFirstName() {
        let user = AuthUser(
            uid: "1",
            displayName: "Cassiano Leao",
            email: nil,
            photoURL: nil
        )
        XCTAssertEqual(user.firstName, "Cassiano")
    }

    func testUserFirstNameNil() {
        let user = AuthUser(
            uid: "1",
            displayName: nil,
            email: nil,
            photoURL: nil
        )
        XCTAssertEqual(user.firstName, "User")
    }

    // MARK: - AuthState Tests

    func testAuthStateUnauthenticated() {
        let state = AuthState.unauthenticated
        XCTAssertFalse(state.isAuthenticated)
        XCTAssertNil(state.user)
    }

    func testAuthStateAuthenticated() {
        let user = AuthUser.guest()
        let state = AuthState.authenticated(user)
        XCTAssertTrue(state.isAuthenticated)
        XCTAssertNotNil(state.user)
    }

    func testAuthStateLoading() {
        let state = AuthState.loading
        XCTAssertFalse(state.isAuthenticated)
        XCTAssertNil(state.user)
    }

    // MARK: - AuthViewModel Tests

    @MainActor
    func testInitialState() {
        let viewModel = AuthViewModel()
        XCTAssertEqual(viewModel.authState, .unauthenticated)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }

    @MainActor
    func testContinueAsGuest() {
        let viewModel = AuthViewModel()
        var callbackCalled = false
        viewModel.onGuestAccess = { callbackCalled = true }

        viewModel.continueAsGuest()

        XCTAssertTrue(viewModel.authState.isAuthenticated)
        XCTAssertTrue(viewModel.authState.user?.isAnonymous ?? false)
        XCTAssertTrue(callbackCalled)
    }

    @MainActor
    func testSignOut() {
        let viewModel = AuthViewModel()
        viewModel.continueAsGuest()

        viewModel.signOut()

        XCTAssertEqual(viewModel.authState, .unauthenticated)
        XCTAssertFalse(AuthViewModel.isLoggedIn())
    }

    // MARK: - AuthUser Codable Tests

    func testUserEncodeDecode() throws {
        let user = AuthUser(
            uid: "123",
            displayName: "Test User",
            email: "test@email.com",
            photoURL: URL(string: "https://example.com/photo.jpg"),
            isAnonymous: false
        )

        let data = try JSONEncoder().encode(user)
        let decoded = try JSONDecoder().decode(AuthUser.self, from: data)

        XCTAssertEqual(user, decoded)
    }
}
