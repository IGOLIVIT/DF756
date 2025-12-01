//
//  ShardDropGame.swift
//  DF756
//

import SwiftUI

struct ShardDropGameView: View {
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
                    gameTitle: "Shard Drop Harmony",
                    gameIcon: "diamond.fill",
                    gameDescription: "Tap falling shapes when they reach the bottom zone",
                    onDifficultySelected: { difficulty in
                        selectedDifficulty = difficulty
                        showingGame = true
                    },
                    onBack: {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            } else if let difficulty = selectedDifficulty, showingGame {
                ShardDropGamePlayView(
                    difficulty: difficulty,
                    onComplete: { level, timeSpent in
                        gameState.completeLevel(
                            game: "ShardDrop",
                            difficulty: difficulty,
                            level: level,
                            timeSpent: timeSpent,
                            reward: (type: .pulseFragments, amount: level * 12)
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

struct ShardDropGamePlayView: View {
    let difficulty: Difficulty
    let onComplete: (Int, TimeInterval) -> Void
    let onBack: () -> Void
    
    @State private var currentLevel = 1
    @State private var shards: [ShardData] = []
    @State private var receptacles: [ReceptacleData] = []
    @State private var score = 0
    @State private var shardsMatched = 0
    @State private var requiredMatches = 15
    @State private var lives = 3
    @State private var startTime: Date?
    @State private var showingResult = false
    @State private var gameResult: GameResult?
    @State private var draggedShard: ShardData?
    @State private var spawnTimer: Timer?
    @State private var isGameActive = false
    @State private var showingInstructions = false
    
    private var dropSpeed: Double {
        switch difficulty {
        case .easy: return 4.0
        case .medium: return 3.0
        case .hard: return 2.5
        }
    }
    
    private var numberOfLanes: Int {
        switch difficulty {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        }
    }
    
    private let shardShapes: [String] = ["diamond.fill", "triangle.fill", "circle.fill", "square.fill", "hexagon.fill"]
    private let shardColors: [Color] = [AppTheme.primaryBlue, AppTheme.neonPink, AppTheme.deepPurple]
    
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
                            
                            Text("\(shardsMatched)/\(requiredMatches)")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.neonPink)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 6) {
                            ForEach(0..<lives, id: \.self) { _ in
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(AppTheme.neonPink)
                            }
                        }
                        .frame(width: 60)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                    
                    Spacer()
                }
                
                // Game Area
                ZStack {
                    // Tap zone indicator (top 70% height)
                    Rectangle()
                        .fill(AppTheme.neonPink.opacity(0.05))
                        .frame(height: geometry.size.height * 0.3)
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "hand.tap.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(AppTheme.neonPink.opacity(0.3))
                                Text("TAP ZONE")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundColor(AppTheme.neonPink.opacity(0.4))
                            }
                        )
                        .position(x: geometry.size.width / 2, y: geometry.size.height - geometry.size.height * 0.15 - 100)
                    
                    // Receptacles at bottom
                    HStack(spacing: 8) {
                        ForEach(receptacles) { receptacle in
                            ReceptacleView(receptacle: receptacle)
                        }
                    }
                    .padding(.horizontal, 20)
                    .position(x: geometry.size.width / 2, y: geometry.size.height - 120)
                    
                    // Falling shards (on top for better tap detection)
                    ForEach(shards) { shard in
                        ShardView(shard: shard)
                            .position(shard.position)
                            .onTapGesture {
                                handleShardTap(shard: shard, geometry: geometry)
                            }
                    }
                }
                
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
                        gameTitle: "Shard Drop Harmony",
                        instructions: [
                            InstructionStep(
                                icon: "diamond.fill",
                                title: "Falling Shapes",
                                description: "Geometric shapes fall down in lanes. Each shape falls toward its matching container at the bottom."
                            ),
                            InstructionStep(
                                icon: "hand.tap.fill",
                                title: "Tap in the Pink Zone",
                                description: "When a shape enters the pink TAP ZONE at the bottom, tap it! The shape is already in the correct lane, just tap it in time."
                            ),
                            InstructionStep(
                                icon: "heart.fill",
                                title: "Don't Miss!",
                                description: "You have 3 lives. If a shape reaches the bottom without being tapped, you lose a life. Tap too early = small penalty."
                            ),
                            InstructionStep(
                                icon: "target",
                                title: "Complete Levels",
                                description: "Tap the required number of shapes to advance. Higher levels are faster and have more lanes!"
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
        receptacles.removeAll()
        shards.removeAll()
        shardsMatched = 0
        
        let screenWidth = UIScreen.main.bounds.width
        let receptacleWidth = (screenWidth - 40 - CGFloat((numberOfLanes - 1) * 8)) / CGFloat(numberOfLanes)
        
        // Create receptacles
        let availableShapes = Array(shardShapes.prefix(numberOfLanes))
        for i in 0..<numberOfLanes {
            let color = shardColors[i % shardColors.count]
            receptacles.append(ReceptacleData(
                id: i,
                shape: availableShapes[i],
                color: color,
                width: receptacleWidth
            ))
        }
        
        requiredMatches = 15 + (currentLevel - 1) * 3
        spawnShards()
    }
    
    private func spawnShards() {
        let spawnInterval = dropSpeed / Double(numberOfLanes)
        
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [self] timer in
            DispatchQueue.main.async {
                guard isGameActive else {
                    spawnTimer?.invalidate()
                    return
                }
                
                // Check completion conditions
                if shardsMatched >= requiredMatches {
                    spawnTimer?.invalidate()
                    completeLevel()
                    return
                }
                
                if lives <= 0 {
                    spawnTimer?.invalidate()
                    failLevel()
                    return
                }
                
                // Spawn new shard - it should fall in the lane matching its receptacle
                let screenWidth = UIScreen.main.bounds.width
                let laneWidth = screenWidth / CGFloat(numberOfLanes)
                
                // Pick a random receptacle and make the shard fall in that receptacle's lane
                let randomReceptacleIndex = Int.random(in: 0..<receptacles.count)
                guard randomReceptacleIndex < receptacles.count else { return }
                let receptacle = receptacles[randomReceptacleIndex]
                
                // Position the shard in the same lane as the receptacle
                let xPosition = laneWidth * CGFloat(randomReceptacleIndex) + laneWidth / 2
                
                let shard = ShardData(
                    id: UUID(),
                    shape: receptacle.shape,
                    color: receptacle.color,
                    position: CGPoint(x: xPosition, y: 100),
                    lane: randomReceptacleIndex,
                    speed: dropSpeed
                )
                
                shards.append(shard)
                animateShard(shard)
            }
        }
    }
    
    private func animateShard(_ shard: ShardData) {
        guard let index = shards.firstIndex(where: { $0.id == shard.id }) else { return }
        guard index < shards.count else { return }
        
        let targetY = UIScreen.main.bounds.height - 120
        
        withAnimation(.linear(duration: dropSpeed)) {
            if index < shards.count {
                shards[index].position.y = targetY
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + dropSpeed) { [self] in
            guard isGameActive else { return }
            
            if let stillExists = shards.firstIndex(where: { $0.id == shard.id }) {
                guard stillExists < shards.count else { return }
                let wasMatched = shards[stillExists].wasMatched
                shards.remove(at: stillExists)
                
                if !wasMatched && lives > 0 {
                    lives -= 1
                }
            }
        }
    }
    
    private func handleShardTap(shard: ShardData, geometry: GeometryProxy) {
        guard let index = shards.firstIndex(where: { $0.id == shard.id }) else { return }
        guard index < shards.count else { return }
        guard isGameActive else { return }
        
        let shardY = shard.position.y
        
        // Check if shard is in the tap zone (bottom 30% of screen)
        let minTapHeight = geometry.size.height * 0.7
        
        if shardY < minTapHeight {
            // Too early - penalize for tapping too early
            score = max(0, score - 5)
            return
        }
        
        // Since shards now fall in the correct lane, any tap in the zone is correct!
        // Correct tap!
        score += 15 * currentLevel
        shardsMatched += 1
        if index < shards.count {
            shards[index].wasMatched = true
            shards.remove(at: index)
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
            lives = 3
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
                    type: .pulseFragments,
                    amount: currentLevel * 12,
                    icon: "bolt.fill"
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
                type: .pulseFragments,
                amount: score / 15,
                icon: "bolt.fill"
            )
        )
        showingResult = true
    }
}

struct ShardData: Identifiable {
    let id: UUID
    let shape: String
    let color: Color
    var position: CGPoint
    let lane: Int
    let speed: Double
    var wasMatched: Bool = false
}

struct ReceptacleData: Identifiable {
    let id: Int
    let shape: String
    let color: Color
    let width: CGFloat
}

struct ShardView: View {
    let shard: ShardData
    
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            Circle()
                .fill(shard.color.opacity(0.3))
                .frame(width: 50, height: 50)
                .blur(radius: 6)
            
            Image(systemName: shard.shape)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(shard.color)
                .rotationEffect(.degrees(rotation))
        }
        .neonGlow(color: shard.color, radius: 6)
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct ReceptacleView: View {
    let receptacle: ReceptacleData
    
    @State private var isPulsing = false
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(receptacle.color.opacity(0.2))
                    .frame(width: receptacle.width, height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(receptacle.color.opacity(0.6), lineWidth: 2)
                    )
                    .scaleEffect(isPulsing ? 1.05 : 1.0)
                
                Image(systemName: receptacle.shape)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(receptacle.color.opacity(0.7))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

