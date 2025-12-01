//
//  HomeView.swift
//  DF756
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var gameState: GameState
    @State private var showingPatternShift = false
    @State private var showingPulseReaction = false
    @State private var showingShardDrop = false
    @State private var showingSettings = false
    @State private var isAnimating = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                // Animated background particles
                ForEach(0..<20, id: \.self) { index in
                    FloatingParticle(
                        size: CGFloat.random(in: 4...12),
                        delay: Double(index) * 0.4
                    )
                    .offset(x: CGFloat.random(in: -180...180))
                }
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 12) {
                            Text("Quest Hub")
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .neonGlow()
                            
                            // Progress indicator
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Journey Progress")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                    Text("\(Int(gameState.getTotalProgress() * 100))%")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(AppTheme.neonPink)
                                }
                                .padding(.horizontal, 20)
                                
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(AppTheme.deepPurple.opacity(0.4))
                                            .frame(height: 8)
                                        
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(AppTheme.accentGradient)
                                            .frame(width: geometry.size.width * gameState.getTotalProgress(), height: 8)
                                            .neonGlow()
                                    }
                                }
                                .frame(height: 8)
                                .padding(.horizontal, 20)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 60)
                        .opacity(isAnimating ? 1 : 0)
                        .offset(y: isAnimating ? 0 : -20)
                        
                        // Mini-games section
                        VStack(spacing: 24) {
                            // Neon Pattern Shift
                            GameCard(
                                title: "Neon Pattern Shift",
                                description: "Identify the shifting anomaly",
                                icon: "square.grid.3x3.fill",
                                accentColor: AppTheme.primaryBlue,
                                delay: 0.1
                            ) {
                                showingPatternShift = true
                            }
                            
                            // Pulse Reaction Trail
                            GameCard(
                                title: "Pulse Reaction Trail",
                                description: "Perfect timing, perfect harmony",
                                icon: "waveform.path",
                                accentColor: AppTheme.neonPink,
                                delay: 0.2
                            ) {
                                showingPulseReaction = true
                            }
                            
                            // Shard Drop Harmony
                            GameCard(
                                title: "Shard Drop Harmony",
                                description: "Match the falling shards",
                                icon: "diamond.fill",
                                accentColor: AppTheme.deepPurple,
                                delay: 0.3
                            ) {
                                showingShardDrop = true
                            }
                        }
                        .opacity(isAnimating ? 1 : 0)
                        .offset(y: isAnimating ? 0 : 30)
                        
                        // Settings button
                        NeonButton(title: "Settings", action: {
                            showingSettings = true
                        }, gradient: LinearGradient(
                            colors: [AppTheme.deepPurple.opacity(0.8), AppTheme.primaryBlue.opacity(0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .padding(.top, 10)
                        .opacity(isAnimating ? 1 : 0)
                        .offset(y: isAnimating ? 0 : 30)
                        
                        Spacer(minLength: 40)
                    }
                }
                
                // Navigation links (hidden)
                NavigationLink(destination: PatternShiftGameView(), isActive: $showingPatternShift) {
                    EmptyView()
                }
                NavigationLink(destination: PulseReactionGameView(), isActive: $showingPulseReaction) {
                    EmptyView()
                }
                NavigationLink(destination: ShardDropGameView(), isActive: $showingShardDrop) {
                    EmptyView()
                }
                NavigationLink(destination: SettingsView(), isActive: $showingSettings) {
                    EmptyView()
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimating = true
            }
        }
    }
}

struct GameCard: View {
    let title: String
    let description: String
    let icon: String
    let accentColor: Color
    let delay: Double
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var scale: CGFloat = 0.9
    @State private var opacity: Double = 0
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.3))
                        .frame(width: 70, height: 70)
                        .blur(radius: 8)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [accentColor, accentColor.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(description)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppTheme.neonPink)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppTheme.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(accentColor.opacity(0.4), lineWidth: 2)
                    )
            )
            .shadow(color: accentColor.opacity(0.3), radius: 12, x: 0, y: 6)
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
        .padding(.horizontal, 20)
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

