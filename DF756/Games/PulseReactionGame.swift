//
//  PulseReactionGame.swift
//  DF756
//

import SwiftUI

struct PulseReactionGameView: View {
    @EnvironmentObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedDifficulty: Difficulty?
    @State private var showingGame = false
    
    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            
            ForEach(0..<12, id: \.self) { index in
                FloatingParticle(
                    size: CGFloat.random(in: 4...10),
                    delay: Double(index) * 0.4
                )
                .offset(x: CGFloat.random(in: -150...150))
            }
            
            if selectedDifficulty == nil {
                DifficultySelectionView(
                    gameTitle: "Pulse Reaction Trail",
                    gameIcon: "waveform.path",
                    gameDescription: "Tap orbs at the perfect moment",
                    onDifficultySelected: { difficulty in
                        selectedDifficulty = difficulty
                        showingGame = true
                    },
                    onBack: {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            } else if let difficulty = selectedDifficulty, showingGame {
                PulseReactionGamePlayView(
                    difficulty: difficulty,
                    onComplete: { level, timeSpent in
                        gameState.completeLevel(
                            game: "PulseReaction",
                            difficulty: difficulty,
                            level: level,
                            timeSpent: timeSpent,
                            reward: (type: .neonShards, amount: level * 15)
                        )
                        selectedDifficulty = nil
                        showingGame = false
                    },
                    onBack: {
                        selectedDifficulty = nil
                        showingGame = false
                    }
                )
            }
        }
        .navigationBarHidden(true)
    }
}

struct PulseReactionGamePlayView: View {
    let difficulty: Difficulty
    let onComplete: (Int, TimeInterval) -> Void
    let onBack: () -> Void
    
    @State private var currentLevel = 1
    @State private var orbs: [OrbData] = []
    @State private var targetZones: [TargetZone] = []
    @State private var score = 0
    @State private var hits = 0
    @State private var misses = 0
    @State private var requiredHits = 10
    @State private var startTime: Date?
    @State private var showingResult = false
    @State private var gameResult: GameResult?
    @State private var spawnTimer: Timer?
    @State private var isGameActive = false
    @State private var showingInstructions = false
    
    private var orbSpeed: Double {
        switch difficulty {
        case .easy: return 3.0
        case .medium: return 2.0
        case .hard: return 1.5
        }
    }
    
    private var numberOfLanes: Int {
        switch difficulty {
        case .easy: return 2
        case .medium: return 3
        case .hard: return 4
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Button(action: onBack) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                        }
                        
                        Button(action: { showingInstructions = true }) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(AppTheme.neonPink)
                                .frame(width: 44, height: 44)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 4) {
                            Text("Level \(currentLevel)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Hits: \(hits)/\(requiredHits)")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.neonPink)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 4) {
                            Text("Score")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            Text("\(score)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .frame(width: 60)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                    
                    Spacer()
                }
                
                // Game Area
                ZStack {
                    // Target zones
                    ForEach(targetZones) { zone in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [AppTheme.neonPink.opacity(0.6), AppTheme.neonPink.opacity(0.2)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 4
                            )
                            .frame(width: 80, height: 80)
                            .position(zone.position)
                            .neonGlow(color: AppTheme.neonPink, radius: 8)
                    }
                    
                    // Orbs
                    ForEach(orbs) { orb in
                        OrbView(orb: orb)
                            .position(orb.position)
                            .onTapGesture {
                                handleOrbTap(orb, geometry: geometry)
                            }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                if showingResult, let result = gameResult {
                    GameResultView(
                        result: result,
                        onContinue: {
                            showingResult = false
                            onComplete(currentLevel, Date().timeIntervalSince(startTime ?? Date()))
                        }
                    )
                }
                
                if showingInstructions {
                    GameInstructionsView(
                        gameTitle: "Pulse Reaction Trail",
                        instructions: [
                            InstructionStep(
                                icon: "circle.fill",
                                title: "Glowing Orbs",
                                description: "Energy orbs slide down toward pink target zones at the bottom of the screen."
                            ),
                            InstructionStep(
                                icon: "hand.tap.fill",
                                title: "Perfect Timing",
                                description: "Tap an orb exactly when it reaches the pink target zone. Closer to the center = more points!"
                            ),
                            InstructionStep(
                                icon: "star.fill",
                                title: "Scoring System",
                                description: "Perfect hit (inside zone) = 20 points. Good hit (near zone) = 10 points. Miss = -5 points."
                            ),
                            InstructionStep(
                                icon: "exclamationmark.triangle.fill",
                                title: "Don't Miss Too Much",
                                description: "If an orb reaches the bottom untapped, you get a miss. 10 misses and the game ends!"
                            )
                        ],
                        onClose: {
                            showingInstructions = false
                        }
                    )
                }
            }
        }
        .onAppear {
            setupLevel()
            startTime = Date()
        }
        .onDisappear {
            isGameActive = false
            spawnTimer?.invalidate()
            spawnTimer = nil
        }
    }
    
    private func setupLevel() {
        // Stop existing timer
        spawnTimer?.invalidate()
        spawnTimer = nil
        
        isGameActive = true
        targetZones.removeAll()
        orbs.removeAll()
        hits = 0
        misses = 0
        
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let gameHeight = screenHeight - 200
        
        // Create target zones
        for i in 0..<numberOfLanes {
            let x = screenWidth / CGFloat(numberOfLanes + 1) * CGFloat(i + 1)
            let y = gameHeight * 0.7 + 100
            targetZones.append(TargetZone(id: i, position: CGPoint(x: x, y: y)))
        }
        
        requiredHits = 10 + (currentLevel - 1) * 2
        spawnOrbs()
    }
    
    private func spawnOrbs() {
        spawnTimer = Timer.scheduledTimer(withTimeInterval: orbSpeed, repeats: true) { [self] timer in
            DispatchQueue.main.async {
                guard isGameActive else {
                    spawnTimer?.invalidate()
                    return
                }
                
                if hits >= requiredHits {
                    spawnTimer?.invalidate()
                    completeLevel()
                    return
                }
                
                if misses >= 10 {
                    spawnTimer?.invalidate()
                    failLevel()
                    return
                }
                
                guard let zone = targetZones.randomElement() else { return }
                
                let orb = OrbData(
                    id: UUID(),
                    targetPosition: zone.position,
                    speed: orbSpeed
                )
                
                orbs.append(orb)
                animateOrb(orb)
            }
        }
    }
    
    private func animateOrb(_ orb: OrbData) {
        guard let index = orbs.firstIndex(where: { $0.id == orb.id }) else { return }
        guard index < orbs.count else { return }
        
        withAnimation(.linear(duration: orbSpeed)) {
            if index < orbs.count {
                orbs[index].position = orbs[index].targetPosition
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + orbSpeed) { [self] in
            guard isGameActive else { return }
            
            if let stillExists = orbs.firstIndex(where: { $0.id == orb.id }) {
                guard stillExists < orbs.count else { return }
                let wasHit = orbs[stillExists].wasHit
                orbs.remove(at: stillExists)
                if !wasHit {
                    misses += 1
                }
            }
        }
    }
    
    private func handleOrbTap(_ orb: OrbData, geometry: GeometryProxy) {
        guard let index = orbs.firstIndex(where: { $0.id == orb.id }) else { return }
        
        // Check if orb is near target zone
        let distance = sqrt(
            pow(orb.position.x - orb.targetPosition.x, 2) +
            pow(orb.position.y - orb.targetPosition.y, 2)
        )
        
        if distance < 60 {
            // Perfect hit
            score += 20 * currentLevel
            hits += 1
            orbs[index].wasHit = true
            orbs.remove(at: index)
        } else if distance < 120 {
            // Good hit
            score += 10 * currentLevel
            hits += 1
            orbs[index].wasHit = true
            orbs.remove(at: index)
        } else {
            // Miss
            score = max(0, score - 5)
        }
    }
    
    private func completeLevel() {
        guard isGameActive else { return }
        
        // Stop timer first
        spawnTimer?.invalidate()
        spawnTimer = nil
        isGameActive = false
        
        if currentLevel < 5 {
            currentLevel += 1
            // Small delay before setting up next level
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.setupLevel()
            }
        } else {
            gameResult = GameResult(
                success: true,
                level: currentLevel,
                score: score,
                reward: RewardData(
                    type: .neonShards,
                    amount: currentLevel * 15,
                    icon: "sparkles"
                )
            )
            showingResult = true
        }
    }
    
    private func failLevel() {
        guard isGameActive else { return }
        
        // Stop timer first
        spawnTimer?.invalidate()
        spawnTimer = nil
        isGameActive = false
        
        gameResult = GameResult(
            success: false,
            level: currentLevel,
            score: score,
            reward: RewardData(
                type: .neonShards,
                amount: score / 20,
                icon: "sparkles"
            )
        )
        showingResult = true
    }
}

struct OrbData: Identifiable {
    let id: UUID
    var position: CGPoint = CGPoint(x: UIScreen.main.bounds.width / 2, y: 100)
    let targetPosition: CGPoint
    let speed: Double
    var wasHit: Bool = false
}

struct TargetZone: Identifiable {
    let id: Int
    let position: CGPoint
}

struct OrbView: View {
    let orb: OrbData
    
    @State private var isPulsing = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.primaryBlue.opacity(0.3))
                .frame(width: 50, height: 50)
                .blur(radius: 8)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppTheme.primaryBlue, AppTheme.deepPurple],
                        center: .center,
                        startRadius: 5,
                        endRadius: 25
                    )
                )
                .frame(width: 40, height: 40)
                .scaleEffect(isPulsing ? 1.2 : 1.0)
            
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 12, height: 12)
        }
        .neonGlow(color: AppTheme.primaryBlue, radius: 10)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

