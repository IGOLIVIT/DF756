//
//  GameData.swift
//  DF756
//

import Foundation
import SwiftUI
import Combine

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
}

enum RewardType: String, Codable {
    case energyCrystals = "Energy Crystals"
    case neonShards = "Neon Shards"
    case pulseFragments = "Pulse Fragments"
}

struct GameProgress: Codable {
    var totalTimePlayed: TimeInterval = 0
    var gamesCompleted: Int = 0
    var difficultiesCompleted: Set<String> = []
    
    // Rewards collected
    var energyCrystals: Int = 0
    var neonShards: Int = 0
    var pulseFragments: Int = 0
    
    // Level progress for each game
    var patternShiftProgress: [String: Int] = [:] // Difficulty -> highest level
    var pulseReactionProgress: [String: Int] = [:]
    var shardDropProgress: [String: Int] = [:]
}

class GameState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
    
    @Published var progress: GameProgress {
        didSet {
            saveProgress()
        }
    }
    
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        
        if let data = UserDefaults.standard.data(forKey: "gameProgress"),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = GameProgress()
        }
    }
    
    private func saveProgress() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: "gameProgress")
        }
    }
    
    func resetProgress() {
        progress = GameProgress()
        UserDefaults.standard.removeObject(forKey: "gameProgress")
    }
    
    func completeLevel(game: String, difficulty: Difficulty, level: Int, timeSpent: TimeInterval, reward: (type: RewardType, amount: Int)) {
        progress.totalTimePlayed += timeSpent
        progress.gamesCompleted += 1
        progress.difficultiesCompleted.insert("\(game)-\(difficulty.rawValue)")
        
        // Update rewards
        switch reward.type {
        case .energyCrystals:
            progress.energyCrystals += reward.amount
        case .neonShards:
            progress.neonShards += reward.amount
        case .pulseFragments:
            progress.pulseFragments += reward.amount
        }
        
        // Update level progress
        let key = difficulty.rawValue
        switch game {
        case "PatternShift":
            progress.patternShiftProgress[key] = max(progress.patternShiftProgress[key] ?? 0, level)
        case "PulseReaction":
            progress.pulseReactionProgress[key] = max(progress.pulseReactionProgress[key] ?? 0, level)
        case "ShardDrop":
            progress.shardDropProgress[key] = max(progress.shardDropProgress[key] ?? 0, level)
        default:
            break
        }
    }
    
    func getHighestLevel(game: String, difficulty: Difficulty) -> Int {
        let key = difficulty.rawValue
        switch game {
        case "PatternShift":
            return progress.patternShiftProgress[key] ?? 0
        case "PulseReaction":
            return progress.pulseReactionProgress[key] ?? 0
        case "ShardDrop":
            return progress.shardDropProgress[key] ?? 0
        default:
            return 0
        }
    }
    
    func getTotalProgress() -> Double {
        let maxLevels = 30.0 // 3 games * 3 difficulties * ~3 levels average
        let completed = Double(progress.gamesCompleted)
        return min(completed / maxLevels, 1.0)
    }
}

