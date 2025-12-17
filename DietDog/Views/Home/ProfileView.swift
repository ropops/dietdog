import SwiftUI

struct ProfileView: View {
    @ObservedObject var authManager: ConvexAuthenticationManager
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Profile Image Placeholder
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 120)
                    .foregroundColor(.gray)
                    .padding(.top, 40)
                
                // User Info
                VStack(spacing: 10) {
                    Text(authManager.userName.isEmpty ? "Dog Lover" : authManager.userName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(authManager.userEmail.isEmpty ? "woof@dietdog.app" : authManager.userEmail)
                        .font(.body)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Sign Out Button
                Button(action: {
                    authManager.logout()
                    isPresented = false
                }) {
                    Text("Sign Out")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView(authManager: ConvexAuthenticationManager(), isPresented: .constant(true))
}
