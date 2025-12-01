//
//  GameComponents.swift
//  DF756
//

import SwiftUI

// Difficulty Selection View
struct DifficultySelectionView: View {
    let gameTitle: String
    let gameIcon: String
    let gameDescription: String
    let onDifficultySelected: (Difficulty) -> Void
    let onBack: () -> Void
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 30) {
            // Header
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .opacity(isAnimating ? 1 : 0)
            .offset(y: isAnimating ? 0 : -20)
            
            // Game Icon and Title
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppTheme.neonPink.opacity(0.3))
                        .frame(width: 120, height: 120)
                        .blur(radius: 15)
                    
                    Circle()
                        .fill(AppTheme.accentGradient)
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: gameIcon)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                }
                .neonGlow(color: AppTheme.neonPink, radius: 12)
                
                Text(gameTitle)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Text(gameDescription)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            .scaleEffect(isAnimating ? 1 : 0.8)
            .opacity(isAnimating ? 1 : 0)
            
            // Difficulty Buttons
            VStack(spacing: 16) {
                Text("Select Difficulty")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    DifficultyButton(
                        difficulty: difficulty,
                        delay: Double(Difficulty.allCases.firstIndex(of: difficulty) ?? 0) * 0.1
                    ) {
                        onDifficultySelected(difficulty)
                    }
                }
            }
            .opacity(isAnimating ? 1 : 0)
            .offset(y: isAnimating ? 0 : 30)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimating = true
            }
        }
    }
}

struct DifficultyButton: View {
    let difficulty: Difficulty
    let delay: Double
    let action: () -> Void
    
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    private var gradient: LinearGradient {
        switch difficulty {
        case .easy:
            return LinearGradient(
                colors: [AppTheme.primaryBlue.opacity(0.8), AppTheme.primaryBlue.opacity(0.6)],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .medium:
            return LinearGradient(
                colors: [AppTheme.deepPurple.opacity(0.8), AppTheme.primaryBlue.opacity(0.6)],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .hard:
            return LinearGradient(
                colors: [AppTheme.neonPink.opacity(0.8), AppTheme.deepPurple.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
    
    private var iconName: String {
        switch difficulty {
        case .easy: return "1.circle.fill"
        case .medium: return "2.circle.fill"
        case .hard: return "3.circle.fill"
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: iconName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text(difficulty.rawValue)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(20)
            .frame(width: 280)
            .background(gradient)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.3), radius: 12, x: 0, y: 6)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(delay)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

// Game Result View
struct GameResult {
    let success: Bool
    let level: Int
    let score: Int
    let reward: RewardData
}

struct RewardData {
    let type: RewardType
    let amount: Int
    let icon: String
}

struct GameResultView: View {
    let result: GameResult
    let onContinue: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var particlesAnimating = false
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .opacity(opacity)
            
            // Result card
            VStack(spacing: 30) {
                // Success/Failure Icon
                ZStack {
                    Circle()
                        .fill(result.success ? AppTheme.neonPink.opacity(0.3) : Color.red.opacity(0.3))
                        .frame(width: 120, height: 120)
                        .blur(radius: 15)
                        .scaleEffect(particlesAnimating ? 1.2 : 1.0)
                    
                    Circle()
                        .fill(
                            result.success ?
                            AppTheme.accentGradient :
                            LinearGradient(
                                colors: [Color.red, Color.orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: result.success ? "checkmark" : "xmark")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                }
                .neonGlow(color: result.success ? AppTheme.neonPink : Color.red, radius: 12)
                
                // Title
                Text(result.success ? "Level Complete!" : "Try Again")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Score
                VStack(spacing: 8) {
                    Text("Score")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("\(result.score)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.neonPink)
                        .neonGlow()
                }
                
                // Reward
                if result.reward.amount > 0 {
                    HStack(spacing: 12) {
                        Image(systemName: result.reward.icon)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(AppTheme.primaryBlue)
                            .neonGlow(color: AppTheme.primaryBlue, radius: 6)
                        
                        Text("+\(result.reward.amount) \(result.reward.type.rawValue)")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AppTheme.cardGradient)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(AppTheme.primaryBlue.opacity(0.4), lineWidth: 2)
                            )
                    )
                }
                
                // Continue Button
                NeonButton(title: "Continue") {
                    onContinue()
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.deepPurple.opacity(0.95), AppTheme.primaryBlue.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(AppTheme.neonPink.opacity(0.4), lineWidth: 2)
                    )
            )
            .shadow(color: AppTheme.deepPurple.opacity(0.6), radius: 20, x: 0, y: 10)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
            
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                particlesAnimating = true
            }
        }
    }
}

