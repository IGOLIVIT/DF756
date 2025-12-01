//
//  AppTheme.swift
//  DF756
//
//  Theme Configuration:
//  • PrimaryBlue (#0D5EEA) - Main UI elements, backgrounds
//  • DeepPurple (#5A2D82) - Secondary elements, gradients
//  • NeonPink (#FF2D98) - Accents, highlights, glow effects
//
//  All colors defined in Assets.xcassets for easy modification
//  Includes reusable components: NeonButton, NeonCard, FloatingParticle
//

import SwiftUI

struct AppTheme {
    static let primaryBlue = Color("PrimaryBlue")
    static let deepPurple = Color("DeepPurple")
    static let neonPink = Color("NeonPink")
    
    static let backgroundGradient = LinearGradient(
        colors: [primaryBlue, deepPurple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let cardGradient = LinearGradient(
        colors: [deepPurple.opacity(0.6), primaryBlue.opacity(0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentGradient = LinearGradient(
        colors: [neonPink, primaryBlue],
        startPoint: .leading,
        endPoint: .trailing
    )
}

struct NeonButton: View {
    let title: String
    let action: () -> Void
    var gradient: LinearGradient = AppTheme.accentGradient
    var width: CGFloat = 280
    var height: CGFloat = 60
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: width, height: height)
                .background(gradient)
                .cornerRadius(16)
                .shadow(color: AppTheme.neonPink.opacity(0.4), radius: 12, x: 0, y: 6)
        }
    }
}

struct NeonCard: View {
    let content: AnyView
    var width: CGFloat = 320
    var height: CGFloat = 180
    
    var body: some View {
        content
            .frame(width: width, height: height)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppTheme.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(AppTheme.neonPink.opacity(0.3), lineWidth: 2)
                    )
            )
            .shadow(color: AppTheme.deepPurple.opacity(0.4), radius: 8, x: 0, y: 4)
    }
}

struct FloatingParticle: View {
    let size: CGFloat
    let delay: Double
    @State private var isAnimating = false
    
    var body: some View {
        Circle()
            .fill(AppTheme.neonPink.opacity(0.6))
            .frame(width: size, height: size)
            .blur(radius: 3)
            .offset(y: isAnimating ? -800 : 800)
            .onAppear {
                withAnimation(
                    Animation.linear(duration: Double.random(in: 8...12))
                        .repeatForever(autoreverses: false)
                        .delay(delay)
                ) {
                    isAnimating = true
                }
            }
    }
}

struct NeonGlow: ViewModifier {
    let color: Color
    let radius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.6), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.4), radius: radius * 2, x: 0, y: 0)
    }
}

extension View {
    func neonGlow(color: Color = AppTheme.neonPink, radius: CGFloat = 8) -> some View {
        modifier(NeonGlow(color: color, radius: radius))
    }
}

