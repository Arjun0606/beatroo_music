//
//  AuthenticationManager.swift
//  Beatroo
//
//  Manages Firebase Authentication
//

import Foundation
import FirebaseAuth
import AuthenticationServices
import CryptoKit
import SwiftUI

class AuthenticationManager: ObservableObject {
    static let shared = AuthenticationManager()
    
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = true
    @Published var currentUserUID: String?
    @Published var authError: String?
    
    // For Apple Sign In
    private var currentNonce: String?
    
    private init() {
        checkAuthState()
    }
    
    func configure() {
        // Add auth state listener
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.isAuthenticated = user != nil
            self?.currentUserUID = user?.uid
            
            if let uid = user?.uid {
                // Load user data
                Task {
                    await UserManager.shared.loadUser(uid: uid)
                }
            }
        }
    }
    
    func checkAuthState() {
        isLoading = true
        if let user = Auth.auth().currentUser {
            isAuthenticated = true
            currentUserUID = user.uid
            
            // Load user data
            Task {
                await UserManager.shared.loadUser(uid: user.uid)
                isLoading = false
            }
        } else {
            isAuthenticated = false
            currentUserUID = nil
            isLoading = false
        }
    }
    
    // MARK: - Email/Password Authentication
    
    func signUp(email: String, password: String, username: String, displayName: String) async throws {
        do {
            // Check if username is available
            let isAvailable = await FirestoreManager.shared.isUsernameAvailable(username)
            guard isAvailable else {
                throw AuthError.usernameAlreadyTaken
            }
            
            // Create Firebase Auth account
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let uid = result.user.uid
            
            // Create user document in Firestore
            let user = User(uid: uid, username: username, displayName: displayName, email: email)
            try await FirestoreManager.shared.createUser(user)
            
            // Update state
            await MainActor.run {
                self.isAuthenticated = true
                self.currentUserUID = uid
            }
            
            print("✅ User created successfully: \(uid)")
        } catch let error as NSError {
            print("❌ Sign up error: \(error.localizedDescription)")
            throw mapAuthError(error)
        }
    }
    
    func signIn(email: String, password: String) async throws {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            let uid = result.user.uid
            
            await MainActor.run {
                self.isAuthenticated = true
                self.currentUserUID = uid
            }
            
            print("✅ User signed in successfully: \(uid)")
        } catch let error as NSError {
            print("❌ Sign in error: \(error.localizedDescription)")
            throw mapAuthError(error)
        }
    }
    
    // MARK: - Apple Sign In
    
    func startAppleSignIn() -> ASAuthorizationAppleIDRequest {
        let nonce = randomNonceString()
        currentNonce = nonce
        
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
        
        return request
    }
    
    func handleAppleSignIn(result: Result<ASAuthorization, Error>) async throws {
        switch result {
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                throw AuthError.appleSignInFailed
            }
            
            guard let nonce = currentNonce else {
                throw AuthError.appleSignInFailed
            }
            
            guard let appleIDToken = appleIDCredential.identityToken else {
                throw AuthError.appleSignInFailed
            }
            
            guard let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
                throw AuthError.appleSignInFailed
            }
            
            let credential = OAuthProvider.credential(
                withProviderID: "apple.com",
                idToken: idTokenString,
                rawNonce: nonce
            )
            
            let result = try await Auth.auth().signIn(with: credential)
            let uid = result.user.uid
            
            // Check if user exists in Firestore
            let userExists = await FirestoreManager.shared.userExists(uid: uid)
            
            if !userExists {
                // Create new user
                let email = appleIDCredential.email ?? "\(uid)@privaterelay.appleid.com"
                let fullName = appleIDCredential.fullName
                let displayName = [fullName?.givenName, fullName?.familyName]
                    .compactMap { $0 }
                    .joined(separator: " ")
                let username = "user_\(uid.prefix(8))"
                
                let user = User(
                    uid: uid,
                    username: username,
                    displayName: displayName.isEmpty ? "Music Lover" : displayName,
                    email: email
                )
                try await FirestoreManager.shared.createUser(user)
            }
            
            await MainActor.run {
                self.isAuthenticated = true
                self.currentUserUID = uid
            }
            
            print("✅ Apple Sign In successful: \(uid)")
            
        case .failure(let error):
            print("❌ Apple Sign In error: \(error.localizedDescription)")
            throw AuthError.appleSignInFailed
        }
    }
    
    // MARK: - Sign Out
    
    func signOut() throws {
        do {
            try Auth.auth().signOut()
            
            await MainActor.run {
                self.isAuthenticated = false
                self.currentUserUID = nil
            }
            
            // Clear user data
            UserManager.shared.clearUser()
            
            print("✅ User signed out successfully")
        } catch {
            print("❌ Sign out error: \(error.localizedDescription)")
            throw AuthError.signOutFailed
        }
    }
    
    // MARK: - Password Reset
    
    func resetPassword(email: String) async throws {
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            print("✅ Password reset email sent to \(email)")
        } catch {
            print("❌ Password reset error: \(error.localizedDescription)")
            throw AuthError.passwordResetFailed
        }
    }
    
    // MARK: - Helper Methods
    
    private func mapAuthError(_ error: NSError) -> AuthError {
        guard let errorCode = AuthErrorCode.Code(rawValue: error.code) else {
            return .unknown
        }
        
        switch errorCode {
        case .invalidEmail:
            return .invalidEmail
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .wrongPassword:
            return .wrongPassword
        case .userNotFound:
            return .userNotFound
        case .networkError:
            return .networkError
        default:
            return .unknown
        }
    }
    
    // Apple Sign In nonce generation
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
        }
        
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        
        let nonce = randomBytes.map { byte in
            charset[Int(byte) % charset.count]
        }
        
        return String(nonce)
    }
    
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap {
            String(format: "%02x", $0)
        }.joined()
        
        return hashString
    }
}

// MARK: - Auth Errors

enum AuthError: LocalizedError {
    case invalidEmail
    case emailAlreadyInUse
    case weakPassword
    case wrongPassword
    case userNotFound
    case usernameAlreadyTaken
    case networkError
    case appleSignInFailed
    case signOutFailed
    case passwordResetFailed
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Please enter a valid email address."
        case .emailAlreadyInUse:
            return "This email is already registered. Please sign in instead."
        case .weakPassword:
            return "Password must be at least 6 characters long."
        case .wrongPassword:
            return "Incorrect password. Please try again."
        case .userNotFound:
            return "No account found with this email."
        case .usernameAlreadyTaken:
            return "This username is already taken. Please choose another."
        case .networkError:
            return "Network error. Please check your connection."
        case .appleSignInFailed:
            return "Apple Sign In failed. Please try again."
        case .signOutFailed:
            return "Failed to sign out. Please try again."
        case .passwordResetFailed:
            return "Failed to send password reset email."
        case .unknown:
            return "An unknown error occurred. Please try again."
        }
    }
}

