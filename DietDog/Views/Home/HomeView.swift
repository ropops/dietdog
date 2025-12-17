import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: ConvexAuthenticationManager
    @State private var showProfile = false
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.4, green: 0.8, blue: 0.6), // Greenish
                    Color(red: 0.9, green: 0.6, blue: 0.4), // Orangeish
                    Color(red: 0.8, green: 0.5, blue: 0.9)  // Purplish
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .overlay(Color.black.opacity(0.05)) // Subtle overlay for contrast
            
            VStack(spacing: 20) {
                // 1. Header
                HeaderView(showProfile: $showProfile)
                
                ScrollView {
                    VStack(spacing: 40) {
                        // 2. Calorie Dashboard
                        CalorieDashboardView()
                        
                        // 3. Carousel
                        NutrientCarouselView()
                        
                        // Spacer to push content up if needed or allow scroll
                        Spacer(minLength: 50)
                    }
                    .padding(.top, 20)
                }
            }
        }
        .sheet(isPresented: $showProfile) {
            ProfileView(authManager: authManager, isPresented: $showProfile)
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(ConvexAuthenticationManager())
}
