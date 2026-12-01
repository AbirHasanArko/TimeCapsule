import Foundation

#if canImport(FirebaseAuth)
import FirebaseAuth

/// Production Firebase Authentication Service
public final class FirebaseAuthService: AuthServiceProtocol, @unchecked Sendable {
    public init() {}
    
    public var currentUser: UserProfile? {
        guard let user = Auth.auth().currentUser else { return nil }
        return UserProfile(
            id: user.uid,
            email: user.email ?? "",
            displayName: user.displayName
        )
    }
    
    public func signIn(email: String, password: String) async throws -> UserProfile {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        do {
            let result = try await Auth.auth().signIn(withEmail: normalizedEmail, password: password)
            return UserProfile(
                id: result.user.uid,
                email: result.user.email ?? normalizedEmail,
                displayName: result.user.displayName
            )
        } catch {
            throw Self.mapError(error)
        }
    }
    
    public func signUp(email: String, password: String, displayName: String?) async throws -> UserProfile {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        do {
            let result = try await Auth.auth().createUser(withEmail: normalizedEmail, password: password)
            if let displayName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !displayName.isEmpty {
                let changeRequest = result.user.createProfileChangeRequest()
                changeRequest.displayName = displayName
                try await changeRequest.commitChanges()
            }
            return UserProfile(
                id: result.user.uid,
                email: result.user.email ?? normalizedEmail,
                displayName: displayName
            )
        } catch {
            throw Self.mapError(error)
        }
    }
    
    public func sendPasswordReset(email: String) async throws {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        do {
            try await Auth.auth().sendPasswordReset(withEmail: normalizedEmail)
        } catch {
            throw Self.mapError(error)
        }
    }
    
    public func signOut() throws {
        try Auth.auth().signOut()
    }
    
    private static func mapError(_ error: Error) -> NSError {
        let nsError = error as NSError
        let code = AuthErrorCode(rawValue: nsError.code)
        let message: String
        switch code {
        case .wrongPassword, .invalidCredential, .userNotFound:
            message = "Incorrect email or password. Please check your credentials and try again."
        case .invalidEmail:
            message = "Please enter a valid email address."
        case .emailAlreadyInUse:
            message = "An account with this email already exists. Try signing in instead."
        case .weakPassword:
            message = "Password is too weak. Please choose at least 6 characters."
        case .networkError:
            message = "Network error. Please check your internet connection and try again."
        case .tooManyRequests:
            message = "Too many unsuccessful attempts. Please wait a moment and try again."
        default:
            message = nsError.localizedDescription
        }
        return NSError(domain: "FirebaseAuthService", code: nsError.code, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
#else
/// Fallback wrapper when FirebaseAuth SDK is not yet linked in Xcode SPM.
public final class FirebaseAuthService: AuthServiceProtocol, @unchecked Sendable {
    public var currentUser: UserProfile? = nil
    
    public init() {}
    
    public func signIn(email: String, password: String) async throws -> UserProfile {
        throw NSError(
            domain: "FirebaseAuthService",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "FirebaseAuth SDK not linked. Please add FirebaseAuth via Swift Package Manager."]
        )
    }
    
    public func signUp(email: String, password: String, displayName: String?) async throws -> UserProfile {
        throw NSError(
            domain: "FirebaseAuthService",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "FirebaseAuth SDK not linked. Please add FirebaseAuth via Swift Package Manager."]
        )
    }
    
    public func sendPasswordReset(email: String) async throws {
        throw NSError(
            domain: "FirebaseAuthService",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "FirebaseAuth SDK not linked."]
        )
    }
    
    public func signOut() throws {}
}
#endif
