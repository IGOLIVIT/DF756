//
//  OnboardingView.swift
//  DF756
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var gameState: GameState
    @State private var currentPage = 0
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            
            // Background particles
            ForEach(0..<15, id: \.self) { index in
                FloatingParticle(
                    size: CGFloat.random(in: 6...16),
                    delay: Double(index) * 0.3
                )
                .offset(x: CGFloat.random(in: -150...150))
            }
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPage1()
                        .tag(0)
                    OnboardingPage2()
                        .tag(1)
                    OnboardingPage3()
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                
                if currentPage == 2 {
                    NeonButton(title: "Start Journey") {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                            gameState.hasCompletedOnboarding = true
                        }
                    }
                    .padding(.bottom, 60)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct OnboardingPage1: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(AppTheme.neonPink.opacity(0.3))
                    .frame(width: 180, height: 180)
                    .blur(radius: 20)
                
                Circle()
                    .stroke(AppTheme.neonPink, lineWidth: 3)
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(rotation))
                
                Circle()
                    .stroke(AppTheme.primaryBlue, lineWidth: 3)
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-rotation * 1.5))
                
                Circle()
                    .fill(AppTheme.accentGradient)
                    .frame(width: 60, height: 60)
                    .neonGlow()
            }
            .scaleEffect(scale)
            .opacity(opacity)
            
            Text("Journey Through")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(opacity)
            
            Text("An abstract realm of energy\nand neon light awaits")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .opacity(opacity)
                .padding(.horizontal, 40)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct OnboardingPage2: View {
    @State private var offset: CGFloat = 100
    @State private var opacity: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            ZStack {
                ForEach(0..<3, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.deepPurple.opacity(0.6), AppTheme.primaryBlue.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(Double(index) * 15))
                        .scaleEffect(pulseScale - CGFloat(index) * 0.1)
                        .neonGlow(color: AppTheme.primaryBlue)
                }
            }
            .offset(y: offset)
            .opacity(opacity)
            
            Text("Challenge Yourself")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(opacity)
            
            Text("Master patterns, reflexes,\nand harmony across dimensions")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .opacity(opacity)
                .padding(.horizontal, 40)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
                offset = 0
                opacity = 1.0
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true).delay(0.5)) {
                pulseScale = 1.15
            }
        }
    }
}

struct OnboardingPage3: View {
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0
    @State private var shimmer: Bool = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            HStack(spacing: 20) {
                ForEach(0..<3, id: \.self) { index in
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.accentGradient)
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: ["star.fill", "bolt.fill", "sparkles"][index])
                                .font(.system(size: 28))
                                .foregroundColor(.white)
                        }
                        .neonGlow()
                        
                        Text(["Energy", "Power", "Flow"][index])
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .offset(y: shimmer ? -10 : 10)
                    .animation(
                        .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                        value: shimmer
                    )
                }
            }
            .scaleEffect(scale)
            .opacity(opacity)
            
            Text("Collect Rewards")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(opacity)
            
            Text("Gather crystals, shards, and fragments\nto unlock new challenges")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .opacity(opacity)
                .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
                scale = 1.0
                opacity = 1.0
            }
            shimmer = true
        }
    }
}

