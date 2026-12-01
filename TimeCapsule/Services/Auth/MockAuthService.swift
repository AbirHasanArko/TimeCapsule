import Foundation

/// Mock authentication service with password verification for unit tests and previews.
public final class MockAuthService: AuthServiceProtocol, @unchecked Sendable {
    private static let persistedUserKey = "com.timecapsule.mock.currentUser"
    public private(set) var currentUser: UserProfile?
    private var credentials: [String: (password: String, profile: UserProfile)] = [:]
    
    public init(autoLogin: Bool = false) {
        if autoLogin {
            if let data = UserDefaults.standard.data(forKey: Self.persistedUserKey),
               let savedUser = try? JSONDecoder().decode(UserProfile.self, from: data) {
                self.currentUser = savedUser
            } else {
                let demoUser = UserProfile(
                    id: "demo_user",
                    email: "traveler@timecapsule.app",
                    displayName: "Time Traveler"
                )
                self.currentUser = demoUser
                Self.persistUser(demoUser)
            }
        }
    }
    
    public func signIn(email: String, password: String) async throws -> UserProfile {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let record = credentials[normalizedEmail], record.password == password else {
            throw NSError(
                domain: "MockAuthService",
                code: 17004,
                userInfo: [NSLocalizedDescriptionKey: "Incorrect email or password. Please check your credentials and try again."]
            )
        }
        self.currentUser = record.profile
        return record.profile
    }
    
    public func signUp(email: String, password: String, displayName: String?) async throws -> UserProfile {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if credentials[normalizedEmail] != nil {
            throw NSError(
                domain: "MockAuthService",
                code: 17007,
                userInfo: [NSLocalizedDescriptionKey: "An account with this email already exists. Try signing in instead."]
            )
        }
        let user = UserProfile(
            id: "user_\(normalizedEmail)",
            email: normalizedEmail,
            displayName: displayName ?? "Traveler"
        )
        credentials[normalizedEmail] = (password: password, profile: user)
        self.currentUser = user
        return user
    }
    
    public func sendPasswordReset(email: String) async throws {}
    
    public func signOut() throws {
        self.currentUser = nil
        UserDefaults.standard.removeObject(forKey: Self.persistedUserKey)
    }
    
    private static func persistUser(_ user: UserProfile) {
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: persistedUserKey)
        }
    }
}
