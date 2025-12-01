//
//  DF756App.swift
//  DF756
//
//  Echo Drift Quest Line - A neon-themed mini-games collection
//
//  ARCHITECTURE:
//  • Models/GameData.swift - Game state, progress tracking, rewards system
//  • Theme/AppTheme.swift - Color palette, reusable UI components, animations
//  • Views/OnboardingView.swift - 3 animated onboarding screens
//  • Views/HomeView.swift - Main hub with animated particles and game selection
//  • Views/SettingsView.swift - Statistics and progress reset
//  • Games/PatternShiftGame.swift - Pattern recognition mini-game
//  • Games/PulseReactionGame.swift - Timing-based reaction game
//  • Games/ShardDropGame.swift - Shape-matching falling objects game
//  • Components/GameComponents.swift - Shared UI components for games
//
//  FEATURES:
//  • Complete onboarding flow with smooth animations
//  • 3 fully functional mini-games with difficulty levels
//  • Progress tracking and reward system (Energy Crystals, Neon Shards, Pulse Fragments)
//  • Statistics screen with total playtime and achievements
//  • Consistent neon aesthetic with PrimaryBlue, DeepPurple, and NeonPink colors
//  • Responsive layouts that work on all iPhone sizes
//  • No external dependencies, user profiles, or permissions required
//

import SwiftUI

@main
struct DF756App: App {
    @StateObject private var gameState = GameState()
    
    var body: some Scene {
        WindowGroup {
            if gameState.hasCompletedOnboarding {
                HomeView()
                    .environmentObject(gameState)
            } else {
                OnboardingView()
                    .environmentObject(gameState)
            }
        }
    }
}
