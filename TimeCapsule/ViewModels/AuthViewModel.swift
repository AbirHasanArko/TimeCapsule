import SwiftUI
import Combine
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

/// ViewModel managing production Firebase Authentication (sign in, registration, password reset, and session sync).
@MainActor
public final class AuthViewModel: ObservableObject {
    @Published public var email: String = ""
    @Published public var password: String = ""
    @Published public var confirmPassword: String = ""
    @Published public var displayName: String = ""
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String? = nil
    @Published public var infoMessage: String? = nil
    @Published public var isAuthenticated: Bool = false
    @Published public var currentUser: UserProfile? = nil
    
    private let authService: AuthServiceProtocol
    #if canImport(FirebaseAuth)
    private var authStateHandle: AuthStateDidChangeListenerHandle?
    #endif
    
    public init(authService: AuthServiceProtocol = FirebaseAuthService()) {
        self.authService = authService
        if let user = authService.currentUser {
            self.currentUser = user
            self.isAuthenticated = true
        }
        
        #if canImport(FirebaseAuth)
        if authService is FirebaseAuthService {
            self.authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, firebaseUser in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if let firebaseUser {
                        self.currentUser = UserProfile(
                            id: firebaseUser.uid,
                            email: firebaseUser.email ?? "",
                            displayName: firebaseUser.displayName
                        )
                        self.isAuthenticated = true
                    } else {
                        self.currentUser = nil
                        self.isAuthenticated = false
                    }
                }
            }
        }
        #endif
    }
    
    deinit {
        #if canImport(FirebaseAuth)
        if let handle = authStateHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
        #endif
    }
    
    public var isValidForm: Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedEmail.isEmpty &&
            trimmedEmail.contains("@") &&
            trimmedEmail.contains(".") &&
            password.count >= 6
    }
    
    /// Clears transient fields before presenting the registration sheet so Login state never leaks into Sign Up.
    public func prepareForRegistration() {
        password = ""
        confirmPassword = ""
        displayName = ""
        errorMessage = nil
        infoMessage = nil
    }
    
    public func signIn() async {
        infoMessage = nil
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanPassword = password.replacingOccurrences(of: "\n", with: "")
        
        guard !cleanEmail.isEmpty, cleanEmail.contains("@"), cleanEmail.contains("."), cleanPassword.count >= 6 else {
            errorMessage = "Please enter a valid email address and a password of at least 6 characters."
            HapticFeedback.shared.error()
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.signIn(email: cleanEmail, password: cleanPassword)
            self.currentUser = user
            self.isAuthenticated = true
            self.password = ""
            HapticFeedback.shared.success()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.shared.error()
        }
        
        isLoading = false
    }
    
    public func signUp() async {
        infoMessage = nil
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanPassword = password.replacingOccurrences(of: "\n", with: "")
        let cleanConfirm = confirmPassword.replacingOccurrences(of: "\n", with: "")
        
        guard !cleanEmail.isEmpty, cleanEmail.contains("@"), cleanEmail.contains("."), cleanPassword.count >= 6 else {
            errorMessage = "Please enter a valid email address and a password of at least 6 characters."
            HapticFeedback.shared.error()
            return
        }
        
        guard cleanPassword == cleanConfirm else {
            errorMessage = "Passwords do not match. Please re-enter your password."
            HapticFeedback.shared.error()
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.signUp(
                email: cleanEmail,
                password: cleanPassword,
                displayName: displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : displayName
            )
            self.currentUser = user
            self.isAuthenticated = true
            self.password = ""
            self.confirmPassword = ""
            HapticFeedback.shared.success()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.shared.error()
        }
        
        isLoading = false
    }
    
    public func sendPasswordReset() async {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmedEmail.isEmpty, trimmedEmail.contains("@") else {
            errorMessage = "Enter your email address above first to receive a password reset link."
            infoMessage = nil
            HapticFeedback.shared.error()
            return
        }
        
        isLoading = true
        errorMessage = nil
        infoMessage = nil
        
        do {
            try await authService.sendPasswordReset(email: trimmedEmail)
            self.infoMessage = "Password reset link sent to \(trimmedEmail). Check your inbox."
            HapticFeedback.shared.success()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.shared.error()
        }
        
        isLoading = false
    }
    
    public func signOut() {
        do {
            try authService.signOut()
            self.currentUser = nil
            self.isAuthenticated = false
            self.email = ""
            self.password = ""
            self.confirmPassword = ""
            self.displayName = ""
            self.errorMessage = nil
            self.infoMessage = nil
            HapticFeedback.shared.light()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}
