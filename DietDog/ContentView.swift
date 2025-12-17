
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authManager: ConvexAuthenticationManager

    var body: some View {
        if authManager.isAuthenticated {
            HomeView()
                .environmentObject(authManager)
        } else {
            ZStack {
                // Background Color
                Color(red: 0.0, green: 0.45, blue: 0.95) // Vivid Blue
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Spacer()
                    
                    // Logo
                    // Assuming 'theDog' is added to Assets and is rendered as white.
                    // If the SVG is black, we use .renderingMode(.template) and .foregroundColor(.white)
                    Image("theDog")
                        .resizable()
                        .renderingMode(.template)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 160, height: 160)
                        .foregroundColor(.white)
                        .padding(.bottom, 20)
                    
                    // Welcome Text
                    VStack(spacing: 4) {
                        Text("Welcome to")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("DietDog")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                 // Action to start Auth
                VStack(spacing: 12) {
                    Button(action: {
                        authManager.startAppleLogin()
                    }) {
                        HStack {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 22))
                            Text("Continue with Apple")
                                .font(.system(size: 19, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white.opacity(0.25))
                        .cornerRadius(28)
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                        )
                    }
                    
                    Button(action: {
                        authManager.startGoogleLogin()
                    }) {
                        HStack {
                            // Using a globe as placeholder for Google G, or just text
                            Image(systemName: "globe") 
                                .font(.system(size: 20))
                            Text("Continue with Google")
                                .font(.system(size: 19, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(red: 0.26, green: 0.52, blue: 0.96)) // Google Blue-ish
                        .cornerRadius(28)
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 10)
                    
                    // Footer
                    Text("If you proceed, it means you agree to our [Terms and Conditions](https://example.com) and have read our [Privacy Policy](https://example.com).")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 30)
                        .tint(.white) // Links color
                }
            }
            .alert(item: $authManager.errorMessage) { message in
                Alert(title: Text("Error"), message: Text(message), dismissButton: .default(Text("OK")))
            }
        }
    }
}

extension String: @retroactive Identifiable {
    public var id: String { self }
}

#Preview {
    ContentView()
}
