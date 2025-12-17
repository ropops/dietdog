import SwiftUI

struct HeaderView: View {
    @Binding var showProfile: Bool
    
    var body: some View {
        HStack {
            Spacer() // Push content to center/right if needed
            
            Text("DietDog")
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundColor(.white)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: {
                    showProfile = true
                }) {
                    Image(systemName: "person")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                
                Image(systemName: "bell")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10) // Adjust for safe area in parent
    }
}

#Preview {
    ZStack {
        Color.blue
        HeaderView(showProfile: .constant(false))
    }
}
