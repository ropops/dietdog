import Foundation
import SwiftUI
import AuthenticationServices
// Note: You must add the Convex Swift package: https://github.com/getconvex/convex-swift
// import Convex

// Mocking ConvexClient for now if package is missing so code compiles, 
// but user should replace with real import.
// Delete this conditionally if you have the package.
#if canImport(Convex)
import Convex
#else
// Placeholder if package is not yet added
class ConvexClient {
    let deploymentUrl: String
    init(deploymentUrl: String) { self.deploymentUrl = deploymentUrl }
    func action(_ name: String, args: [String: Any]) async throws -> Any? { return nil }
}
#endif

class ConvexAuthenticationManager: NSObject, ObservableObject {
    // Replace with your actual Convex Deployment URL
    private let convexURL = "https://REPLACE_WITH_YOUR_CONVEX_URL.convex.cloud"
    var client: ConvexClient
    
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    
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
    
    func loginToConvex(token: String, userIdentifier: String, name: String?, email: String?) {
        Task {
            do {
                // Call 'auth:signInWithApple' with the token and user details
                let args: [String: Any] = [
                    "token": token,
                    "userIdentifier": userIdentifier,
                    "name": name ?? "",
                    "email": email ?? ""
                ]
                
                let _ = try await client.action("auth:signInWithApple", args: args)
                
                await MainActor.run {
                    self.isAuthenticated = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to login to Convex: \(error.localizedDescription)"
                }
            }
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
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return UIWindow()
        }
        return windowScene.windows.first ?? UIWindow()
    }
}
