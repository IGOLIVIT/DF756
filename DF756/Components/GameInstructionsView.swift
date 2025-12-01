//
//  GameInstructionsView.swift
//  DF756
//

import SwiftUI

struct GameInstructionsView: View {
    let gameTitle: String
    let instructions: [InstructionStep]
    let onClose: () -> Void
    
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.85)
                .ignoresSafeArea()
                .opacity(opacity)
                .onTapGesture {
                    closeInstructions()
                }
            
            // Instructions card
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(AppTheme.neonPink)
                        
                        Text("How to Play")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Text(gameTitle)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.neonPink.opacity(0.8))
                    
                    Divider()
                        .background(AppTheme.neonPink.opacity(0.3))
                        .padding(.vertical, 8)
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(Array(instructions.enumerated()), id: \.offset) { index, instruction in
                            HStack(alignment: .top, spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(AppTheme.accentGradient)
                                        .frame(width: 40, height: 40)
                                    
                                    if let icon = instruction.icon {
                                        Image(systemName: icon)
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(.white)
                                    } else {
                                        Text("\(index + 1)")
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(instruction.title)
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    Text(instruction.description)
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.8))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                
                                Spacer()
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                    
                    // Close button
                    Button(action: closeInstructions) {
                        HStack {
                            Text("Got it!")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                        }
                        .frame(width: 200, height: 50)
                        .background(AppTheme.accentGradient)
                        .cornerRadius(25)
                        .shadow(color: AppTheme.neonPink.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .padding(.top, 10)
                }
                .padding(30)
            }
            .frame(maxWidth: 400)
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
            .padding(20)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
    
    private func closeInstructions() {
        withAnimation(.easeOut(duration: 0.2)) {
            scale = 0.8
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            onClose()
        }
    }
}

struct InstructionStep {
    let icon: String?
    let title: String
    let description: String
    
    init(icon: String? = nil, title: String, description: String) {
        self.icon = icon
        self.title = title
        self.description = description
    }
}

