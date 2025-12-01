//
//  PatternShiftGame.swift
//  DF756
//

import SwiftUI

struct PatternShiftGameView: View {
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
                    gameTitle: "Neon Pattern Shift",
                    gameIcon: "square.grid.3x3.fill",
                    gameDescription: "Find the tile that breaks the pattern",
                    onDifficultySelected: { difficulty in
                        selectedDifficulty = difficulty
                        showingGame = true
                    },
                    onBack: {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            } else if let difficulty = selectedDifficulty, showingGame {
                PatternShiftGamePlayView(
                    difficulty: difficulty,
                    onComplete: { level, timeSpent in
                        gameState.completeLevel(
                            game: "PatternShift",
                            difficulty: difficulty,
                            level: level,
                            timeSpent: timeSpent,
                            reward: (type: .energyCrystals, amount: level * 10)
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

struct PatternShiftGamePlayView: View {
    let difficulty: Difficulty
    let onComplete: (Int, TimeInterval) -> Void
    let onBack: () -> Void
    
    @State private var currentLevel = 1
    @State private var tiles: [TileData] = []
    @State private var isAnimating = false
    @State private var score = 0
    @State private var timeRemaining: Double = 30.0
    @State private var timer: Timer?
    @State private var startTime: Date?
    @State private var showingResult = false
    @State private var gameResult: GameResult?
    @State private var isGameActive = false
    @State private var showingInstructions = false
    
    private var gridSize: Int {
        switch difficulty {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        }
    }
    
    private var animationSpeed: Double {
        switch difficulty {
        case .easy: return 2.0
        case .medium: return 1.5
        case .hard: return 1.0
        }
    }
    
    var body: some View {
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
                        
                        Text("Score: \(score)")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.neonPink)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Image(systemName: "timer")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                        Text("\(Int(timeRemaining))")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(width: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                Spacer()
                
                // Game Grid
                let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: gridSize)
                
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(tiles) { tile in
                        TileView(tile: tile, animationSpeed: animationSpeed)
                            .onTapGesture {
                                handleTileTap(tile)
                            }
                    }
                }
                .padding(20)
                
                Spacer()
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
                    gameTitle: "Neon Pattern Shift",
                    instructions: [
                        InstructionStep(
                            icon: "square.grid.3x3.fill",
                            title: "Spot the Difference",
                            description: "You'll see a grid of colorful tiles. All tiles pulse and rotate, but they're not all the same!"
                        ),
                        InstructionStep(
                            icon: "eye.fill",
                            title: "Find the Odd One",
                            description: "One tile has a different color from all the others. Your job is to find it quickly!"
                        ),
                        InstructionStep(
                            icon: "hand.tap.fill",
                            title: "Tap to Select",
                            description: "Tap the tile that looks different. Correct = +10 points. Wrong = -5 points."
                        ),
                        InstructionStep(
                            icon: "timer",
                            title: "Beat the Clock",
                            description: "You have 30 seconds per level. Complete 5 levels to win! Grid gets bigger each level."
                        )
                    ],
                    onClose: {
                        showingInstructions = false
                    }
                )
            }
        }
        .onAppear {
            setupLevel()
            startTime = Date()
        }
        .onDisappear {
            isGameActive = false
            timer?.invalidate()
            timer = nil
        }
    }
    
    private func setupLevel() {
        timer?.invalidate()
        timer = nil
        tiles.removeAll()
        timeRemaining = 30.0
        isGameActive = true
        
        let totalTiles = gridSize * gridSize
        let differentIndex = Int.random(in: 0..<totalTiles)
        
        let colors: [Color] = [AppTheme.primaryBlue, AppTheme.deepPurple, AppTheme.neonPink]
        let normalColor = colors.randomElement()!
        var differentColor = colors.randomElement()!
        while differentColor == normalColor {
            differentColor = colors.randomElement()!
        }
        
        for i in 0..<totalTiles {
            tiles.append(TileData(
                id: i,
                color: i == differentIndex ? differentColor : normalColor,
                isDifferent: i == differentIndex
            ))
        }
        
        withAnimation(.easeIn(duration: 0.3)) {
            isAnimating = true
        }
        
        startTimer()
    }
    
    private func handleTileTap(_ tile: TileData) {
        guard isGameActive else { return }
        
        if tile.isDifferent {
            score += 10 * currentLevel
            
            if currentLevel < 5 {
                currentLevel += 1
                timer?.invalidate()
                timer = nil
                isGameActive = false
                // Small delay before setting up next level
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.setupLevel()
                }
            } else {
                // Level completed
                timer?.invalidate()
                timer = nil
                isGameActive = false
                gameResult = GameResult(
                    success: true,
                    level: currentLevel,
                    score: score,
                    reward: RewardData(
                        type: .energyCrystals,
                        amount: currentLevel * 10,
                        icon: "star.fill"
                    )
                )
                showingResult = true
            }
        } else {
            score = max(0, score - 5)
        }
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [self] _ in
            DispatchQueue.main.async {
                guard isGameActive else {
                    timer?.invalidate()
                    return
                }
                
                timeRemaining -= 0.1
                
                if timeRemaining <= 0 {
                    timer?.invalidate()
                    isGameActive = false
                    gameResult = GameResult(
                        success: false,
                        level: currentLevel,
                        score: score,
                        reward: RewardData(
                            type: .energyCrystals,
                            amount: score / 10,
                            icon: "star.fill"
                        )
                    )
                    showingResult = true
                }
            }
        }
    }
}

struct TileData: Identifiable {
    let id: Int
    let color: Color
    let isDifferent: Bool
}

struct TileView: View {
    let tile: TileData
    let animationSpeed: Double
    
    @State private var isPulsing = false
    @State private var rotation: Double = 0
    
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    colors: [tile.color, tile.color.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .aspectRatio(1, contentMode: .fit)
            .scaleEffect(isPulsing ? 1.05 : 1.0)
            .rotationEffect(.degrees(rotation))
            .neonGlow(color: tile.color, radius: 6)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: animationSpeed)
                    .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
                
                withAnimation(
                    .linear(duration: animationSpeed * 2)
                    .repeatForever(autoreverses: false)
                ) {
                    rotation = 360
                }
            }
    }
}

