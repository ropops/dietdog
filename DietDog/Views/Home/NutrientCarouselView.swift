import SwiftUI

struct NutrientCarouselView: View {
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 15) {
                // Macros Card (Main)
                MacroCard()
                
                // Hydration Card
                InfoCard(title: "Hydration", value: "1.2 L", icon: "drop.fill", color: .blue)
                
                // Vitamins (Placeholder)
                InfoCard(title: "Vitamin D", value: "400 IU", icon: "sun.max.fill", color: .orange)
                 InfoCard(title: "Vitamin C", value: "90 mg", icon: "leaf.fill", color: .green)
            }
            .padding(.horizontal, 20)
        }
    }
}

struct MacroCard: View {
    // Mock Data
    let carbsTotal = 359
    let carbsEaten = 271
    
    let proteinTotal = 143
    let proteinEaten = 207
    
    let fatTotal = 96
    let fatEaten = 133
    
    var body: some View {
        VStack(spacing: 15) {
            HStack(spacing: 20) {
                NutrientProgress(title: "Carbs", current: carbsEaten, total: carbsTotal, color: .orange)
                NutrientProgress(title: "Protein", current: proteinEaten, total: proteinTotal, color: .purple)
                NutrientProgress(title: "Fat", current: fatEaten, total: fatTotal, color: .blue)
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        .frame(width: 320) // Fixed width for carousel
    }
}

struct NutrientProgress: View {
    let title: String
    let current: Int
    let total: Int
    let color: Color
    
    var progress: CGFloat {
        let val = CGFloat(current) / CGFloat(total)
        return min(val, 1.0)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.black)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 6)
                    
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * progress, height: 6)
                }
            }
            .frame(height: 6)
            
            Text("\(current) / \(total)g")
                .font(.caption2)
                .foregroundColor(.gray)
        }
    }
}

struct InfoCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 20))
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .frame(width: 140, height: 110)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    ZStack {
        Color(white: 0.95)
        NutrientCarouselView()
    }
}
