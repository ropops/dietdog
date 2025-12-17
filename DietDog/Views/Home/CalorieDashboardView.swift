import SwiftUI

struct CalorieDashboardView: View {
    // Mock Data
    let eaten: Int = 1450
    let goal: Int = 2500
    let burned: Int = 450
    
    var remaining: Int {
        goal - eaten + burned
    }
    
    var progress: CGFloat {
        let total = CGFloat(goal + burned)
        return total > 0 ? CGFloat(eaten) / total : 0
    }
    
    var body: some View {
        HStack(spacing: 30) {
            // Eaten
            VStack(spacing: 5) {
                Text("\(eaten)")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                Text("EATEN")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // Donut Chart
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 8)
                    .frame(width: 160, height: 160)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 160, height: 160)
                
                VStack(spacing: 5) {
                    Text("\(remaining)")
                        .font(.system(size: 48, weight: .bold, design: .serif)) // Distinctive font
                        .foregroundColor(.white)
                    Text("KCAL LEFT")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            
            // Burned
            VStack(spacing: 5) {
                Text("\(burned)")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                Text("BURNED")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.vertical, 30)
    }
}

#Preview {
    ZStack {
        LinearGradient(gradient: Gradient(colors: [Color.green, Color.blue]), startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
        CalorieDashboardView()
    }
}
