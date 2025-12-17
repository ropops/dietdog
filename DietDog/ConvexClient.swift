import Foundation
import SwiftUI
import AuthenticationServices
import ConvexMobile

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

// NOTE: Ensure you have added the 'ConvexMobile' package to your target.

class ConvexAuthenticationManager: NSObject, ObservableObject {
    // Replace with your actual Convex Deployment URL
    private let convexURL = "https://first-quail-49.convex.cloud"
    var client: ConvexClient
    
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    @Published var userName: String = "User"
    @Published var userEmail: String = "user@example.com"
    
    override init() {
        self.client = ConvexClient(deploymentUrl: convexURL)
        super.init()
    }
    
    func startAppleLogin() {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func startGoogleLogin() {
        #if canImport(GoogleSignIn)
        // Ensure we are on a platform that supports UIKit for GoogleSignIn
        #if canImport(UIKit)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            self.errorMessage = "Could not find root view controller for Google Sign-In"
            return
        }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { signInResult, error in
            guard error == nil else {
                self.errorMessage = "Google Sign-In Error: \(error!.localizedDescription)"
                return
            }
            guard let user = signInResult?.user,
                  let idToken = user.idToken?.tokenString else {
                self.errorMessage = "Failed to get ID Token from Google"
                return
            }
            
            let name = user.profile?.name ?? ""
            let email = user.profile?.email ?? ""
            let userId = user.userID ?? ""
            
            print("Got Google Token: \(idToken.prefix(10))...")
            self.loginToConvexWithGoogle(token: idToken, userIdentifier: userId, name: name, email: email)
        }
        #else
        self.errorMessage = "Google Sign-In is only supported on iOS in this implementation."
        #endif
        
        #else
        self.errorMessage = "GoogleSignIn package not installed. Please add it to Xcode."
        #endif
    }
    
    func loginToConvex(token: String, userIdentifier: String, name: String?, email: String?) {
        Task {
            do {
                // Call 'auth:signInWithApple' with the token and user details
                let args: [String: String] = [
                    "token": token,
                    "userIdentifier": userIdentifier,
                    "name": name ?? "",
                    "email": email ?? ""
                ]
                
                let _ = try await client.action("auth:signInWithApple", with: args)
                
                await MainActor.run {
                    self.userName = name ?? "User"
                    self.userEmail = email ?? "No Email"
                    self.isAuthenticated = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to login to Convex: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func loginToConvexWithGoogle(token: String, userIdentifier: String, name: String?, email: String?) {
        Task {
            do {
                let args: [String: String] = [
                    "token": token,
                    "userIdentifier": userIdentifier,
                    "name": name ?? "",
                    "email": email ?? ""
                ]
                
                let _ = try await client.action("auth:signInWithGoogle", with: args)
                
                await MainActor.run {
                    self.userName = name ?? "User"
                    self.userEmail = email ?? "No Email"
                    self.isAuthenticated = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to login to Convex: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func logout() {
        DispatchQueue.main.async {
            self.isAuthenticated = false
            self.userName = ""
            self.userEmail = ""
        }
    }
}

extension ConvexAuthenticationManager: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            guard let identityToken = appleIDCredential.identityToken,
                  let tokenString = String(data: identityToken, encoding: .utf8) else {
                self.errorMessage = "Failed to fetch Identity Token"
                return
            }
            
            let userIdentifier = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let name = (fullName?.givenName ?? "") + " " + (fullName?.familyName ?? "")
            let email = appleIDCredential.email
            
            // Send token to Convex
            print("Got Apple Token for User: \(userIdentifier)")
            loginToConvex(token: tokenString, userIdentifier: userIdentifier, name: name.trimmingCharacters(in: .whitespaces), email: email)
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        self.errorMessage = error.localizedDescription
    }
}

extension ConvexAuthenticationManager: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        #if canImport(UIKit)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return UIWindow()
        }
        return windowScene.windows.first ?? UIWindow()
        #elseif canImport(AppKit)
        return NSApplication.shared.windows.first ?? NSWindow()
        #else
        fatalError("Unsupported platform")
        #endif
    }
}
