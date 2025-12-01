//
//  ContentView.swift
//  Water Eject
//
//  Created by Daniil Mukashev on 2025-11-29.
//

import SwiftUI
import UIKit
import AVFoundation

struct ContentView: View {
    @StateObject private var audioEngine = AudioEngine()
    @State private var isEjecting = false
    @State private var buttonScale: CGFloat = 1.0
    @State private var currentRoast: String = ""
    @State private var elapsedTime: Int = 0
    @State private var timer: Timer?
    @State private var showVolumeWarning = false
    @State private var selectedPattern: VibrationPattern = .pulsing  // Current pattern during cycle
    @State private var showCompletionScreen = false
    @State private var completionRoast: String = ""
    @State private var idleButtonPulse: CGFloat = 1.0

    // Roast messages that rotate
    let roastMessages = [
        "Dropped it in the toilet again? 🚽",
        "Let me guess... shower selfie? 🤳",
        "Your phone isn't waterproof, genius 🤦",
        "Nice going, butterfingers 💧",
        "Pool party went wrong? 🏊",
        "Still taking underwater pics? 📸",
        "This is like the 5th time this week 😤",
        "Maybe get a waterproof case? 🤔",
        "Texting while crying again? 😭",
        "Spilled your drink on it, didn't you? 🥤",
        "Another water incident? Seriously? 🙄",
        "Maybe don't take it to the beach 🏖️",
        "Your clumsiness is impressive 👏",
        "At least you found this app 🎉"
    ]

    // Completion roast messages
    let completionRoasts = [
        "There you go! Try not to drop it again... (we know you will) 😏",
        "All done! Maybe learn to hold things? Just a thought 🤷",
        "Speaker saved! Your clumsiness level: EXPERT 🏆",
        "Success! Now please be more careful... who am I kidding 🙄",
        "Water ejected! Your phone survived... THIS time 💀",
        "Done! Breaking news: You still can't handle liquids 📰",
        "Clean! But we both know you'll be back tomorrow 👋",
        "Fixed! Consider keeping it in rice permanently? 🍚",
        "Complete! Your phone's fine, your dignity... not so much 😅",
        "Finished! Maybe switch to a Nokia 3310? 📱",
        "All clear! Time to find new ways to break it 🎯",
        "Success! Your phone's tougher than your grip 💪",
        "Done! Share this with your clumsy friends (you know who) 📤"
    ]

    var body: some View {
        ZStack {
            // Cyberpunk gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.0, blue: 0.15),   // Deep purple-black
                    Color(red: 0.1, green: 0.0, blue: 0.2),     // Dark purple
                    Color(red: 0.0, green: 0.05, blue: 0.15)    // Deep blue-black
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Neon accent glows
            GeometryReader { geometry in
                ZStack {
                    // Top neon pink glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.3), Color.purple.opacity(0.15), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(width: 400, height: 400)
                        .offset(x: -50, y: -80)
                        .blur(radius: 80)

                    // Bottom neon cyan glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.25), Color.blue.opacity(0.12), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 220
                            )
                        )
                        .frame(width: 440, height: 440)
                        .offset(x: geometry.size.width - 150, y: geometry.size.height - 150)
                        .blur(radius: 90)
                }
            }

            // Floating particles during cleaning
            if isEjecting {
                GeometryReader { geometry in
                    ZStack {
                        ForEach(0..<12, id: \.self) { index in
                            FloatingParticle(
                                x: CGFloat.random(in: 0...geometry.size.width),
                                y: CGFloat.random(in: 0...geometry.size.height),
                                delay: Double(index) * 0.3,
                                color: index % 2 == 0 ? Color.cyan : Color(red: 1.0, green: 0.0, blue: 0.5)
                            )
                        }
                    }
                }
                .transition(.opacity)
            }

            // Ambient particles on idle screen
            if !isEjecting {
                ZStack {
                    AmbientParticle(delay: 0.0, color: Color.cyan)
                        .offset(x: -120, y: -200)

                    AmbientParticle(delay: 1.0, color: Color(red: 1.0, green: 0.0, blue: 0.5))
                        .offset(x: 130, y: -150)

                    AmbientParticle(delay: 2.0, color: Color.cyan)
                        .offset(x: -100, y: 100)

                    AmbientParticle(delay: 3.0, color: Color(red: 1.0, green: 0.0, blue: 0.5))
                        .offset(x: 110, y: 150)

                    AmbientParticle(delay: 4.0, color: Color.cyan)
                        .offset(x: 0, y: -250)

                    AmbientParticle(delay: 5.0, color: Color(red: 1.0, green: 0.0, blue: 0.5))
                        .offset(x: -140, y: 0)
                }
            }

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 80)

                // Volume warning - prominent when shown
                if showVolumeWarning {
                    HStack(spacing: 12) {
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(red: 0.0, green: 1.0, blue: 1.0))

                        Text("Set volume to maximum")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.black.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color(red: 0.0, green: 1.0, blue: 1.0), Color(red: 1.0, green: 0.0, blue: 0.5)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 2
                                    )
                            )
                    )
                    .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.5), radius: 15, x: 0, y: 0)
                    .padding(.bottom, 30)
                    .transition(.opacity.combined(with: .scale))
                }

                Spacer()
                    .frame(height: 20)

                // Ensure roast appears on load
                Color.clear
                    .frame(height: 0)
                    .onAppear {
                        currentRoast = roastMessages.randomElement() ?? roastMessages[0]
                    }

                // Current pattern indicator (only when ejecting)
                if isEjecting {
                    VStack(spacing: 10) {
                        Image(systemName: selectedPattern.icon)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color(red: 1.0, green: 0.0, blue: 0.5))
                            .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.8), radius: 15, x: 0, y: 0)

                        Text("\(selectedPattern.rawValue)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .textCase(.uppercase)
                            .tracking(2)
                    }
                    .padding(.bottom, 25)
                    .transition(.opacity)
                }

                // Countdowns or instruction
                if isEjecting {
                    VStack(spacing: 30) {
                        // Total countdown
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                Image(systemName: "timer")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(Color(red: 0.0, green: 1.0, blue: 1.0))
                                    .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.8), radius: 15, x: 0, y: 0)

                                Text("\(60 - elapsedTime)")
                                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.6), radius: 20, x: 0, y: 0)
                                    .frame(width: 120, alignment: .leading)

                                Text("sec")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.7))
                            }

                            Text("TIME REMAINING")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                                .tracking(3)
                        }

                        // Next pattern countdown with progress bar
                        VStack(spacing: 14) {
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(Color(red: 1.0, green: 0.0, blue: 0.5))
                                    .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.8), radius: 15, x: 0, y: 0)
                                    .rotationEffect(.degrees(elapsedTime % 12 == 11 ? 360 : 0))
                                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: elapsedTime)

                                Text("\(12 - (elapsedTime % 12))")
                                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.5), radius: 15, x: 0, y: 0)
                                    .frame(width: 70, alignment: .leading)

                                Text("sec until next pattern")
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.7))
                            }

                            // Progress bar
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    // Background
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.black.opacity(0.5))
                                        .frame(height: 6)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                                        )

                                    // Progress
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(red: 1.0, green: 0.0, blue: 0.5),
                                                    Color(red: 0.0, green: 1.0, blue: 1.0)
                                                ],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(
                                            width: geometry.size.width * CGFloat(elapsedTime % 12) / 12.0,
                                            height: 6
                                        )
                                        .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.8), radius: 10, x: 0, y: 0)
                                        .animation(.linear(duration: 1.0), value: elapsedTime)
                                }
                            }
                            .frame(height: 6)
                            .padding(.horizontal, 45)
                        }
                    }
                    .padding(.bottom, 30)
                    .transition(.opacity)
                } else {
                    // Main instruction when idle
                    VStack(spacing: 12) {
                        Text("TAP TO EJECT WATER")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .tracking(2)
                            .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.5), radius: 15, x: 0, y: 0)

                        Text("Uses sound vibrations • 60 seconds")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.bottom, 40)
                    .transition(.opacity)
                }

                // Main button - Neon cyberpunk style
                ZStack {
                    // Animated ripples during ejecting
                    if isEjecting {
                        RippleView(delay: 0.0, colors: [Color.cyan, Color(red: 1.0, green: 0.0, blue: 0.5)])
                        RippleView(delay: 0.6, colors: [Color(red: 1.0, green: 0.0, blue: 0.5), Color.cyan])
                        RippleView(delay: 1.2, colors: [Color.cyan, Color(red: 1.0, green: 0.0, blue: 0.5)])
                        RippleView(delay: 1.8, colors: [Color(red: 1.0, green: 0.0, blue: 0.5), Color.cyan])
                    }

                    // Multiple neon glow layers with pulse when idle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: isEjecting ? [
                                    Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.5),
                                    Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.3),
                                    Color.clear
                                ] : [
                                    Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.4),
                                    Color.purple.opacity(0.2),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 180
                            )
                        )
                        .frame(width: 360, height: 360)
                        .scaleEffect(isEjecting ? 1.0 : idleButtonPulse)
                        .blur(radius: 40)

                    // Outer neon ring with pulse when idle
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: isEjecting ? [
                                    Color(red: 1.0, green: 0.0, blue: 0.5),
                                    Color(red: 0.0, green: 1.0, blue: 1.0),
                                    Color(red: 1.0, green: 0.0, blue: 0.5)
                                ] : [
                                    Color(red: 0.0, green: 1.0, blue: 1.0),
                                    Color.purple,
                                    Color(red: 0.0, green: 1.0, blue: 1.0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 260, height: 260)
                        .scaleEffect(isEjecting ? 1.0 : idleButtonPulse)
                        .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0), radius: 20, x: 0, y: 0)
                        .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5), radius: 20, x: 0, y: 0)

                    // Inner button
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.black.opacity(0.8),
                                    Color(red: 0.1, green: 0.0, blue: 0.2).opacity(0.9)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 125
                            )
                        )
                        .frame(width: 250, height: 250)
                        .overlay(
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.5),
                                            Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.5)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )

                    // Icon with gradient
                    Image(systemName: isEjecting ? "stop.circle.fill" : "drop.fill")
                        .font(.system(size: 95, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: isEjecting ? [
                                    Color(red: 1.0, green: 0.0, blue: 0.5),
                                    Color(red: 0.0, green: 1.0, blue: 1.0)
                                ] : [
                                    Color(red: 0.0, green: 1.0, blue: 1.0),
                                    Color(red: 1.0, green: 0.0, blue: 0.5)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.8), radius: 15, x: 0, y: 0)
                        .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.6), radius: 15, x: 0, y: 0)
                }
                .scaleEffect(buttonScale)
                .onTapGesture {
                    toggleWaterEject()
                }

                Spacer()
                    .frame(height: 50)

                // Roast message - secondary, at bottom (always visible)
                if !showVolumeWarning {
                    Text(currentRoast)
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 35)
                        .lineSpacing(5)
                        .shadow(color: Color(red: 1.0, green: 0.0, blue: 0.5).opacity(0.2), radius: 8, x: 0, y: 0)
                        .padding(.bottom, 60)
                        .transition(.opacity)
                }

                Spacer()
                    .frame(height: 20)
            }

            // Completion screen overlay
            if showCompletionScreen {
                CompletionView(
                    roastMessage: completionRoast,
                    onDismiss: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            showCompletionScreen = false
                        }
                    }
                )
                .transition(.scale.combined(with: .opacity))
                .zIndex(1)
            }
        }
        .onAppear {
            // Start idle button pulse animation
            withAnimation(
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
            ) {
                idleButtonPulse = 1.15
            }
        }
        .onDisappear {
            // Clean up timer when view disappears
            timer?.invalidate()
            timer = nil
        }
    }

    private func toggleWaterEject() {
        if isEjecting {
            stopWaterEject()
        } else {
            startWaterEject()
        }
    }

    private func startWaterEject() {
        // Show volume warning
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showVolumeWarning = true
        }

        // Hide warning after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                showVolumeWarning = false
            }
        }

        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isEjecting = true
            buttonScale = 0.95
        }

        // Reset timer and start with first pattern
        elapsedTime = 0
        selectedPattern = .pulsing  // Start with most effective

        // Start audio with initial pattern
        audioEngine.startWaterEject(preset: selectedPattern)

        // Start timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1

            // Cycle patterns every 12 seconds for comprehensive coverage
            if elapsedTime % 12 == 0 {
                cycleToNextPattern()
            }

            // Auto-stop at 60 seconds and show completion
            if elapsedTime >= 60 {
                stopWaterEject()
                // Show completion screen with roast
                completionRoast = completionRoasts.randomElement() ?? completionRoasts[0]
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    showCompletionScreen = true
                }

                // Auto-dismiss completion screen after 4 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        showCompletionScreen = false
                    }
                }
            }
        }
    }

    private func cycleToNextPattern() {
        let patterns = VibrationPattern.allCases
        if let currentIndex = patterns.firstIndex(of: selectedPattern) {
            let nextIndex = (currentIndex + 1) % patterns.count
            let nextPattern = patterns[nextIndex]

            // Visual feedback for pattern change
            let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
            impactFeedback.impactOccurred()

            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                selectedPattern = nextPattern
                // Pulse the button
                buttonScale = 0.92
            }

            // Reset button scale
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    buttonScale = 0.95
                }
            }

            // Update audio engine with new pattern
            audioEngine.updatePattern(to: nextPattern)
        }
    }

    private func stopWaterEject() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isEjecting = false
            buttonScale = 1.0
        }

        // Stop timer
        timer?.invalidate()
        timer = nil

        audioEngine.stopWaterEject()
    }
}

// Completion screen component
struct CompletionView: View {
    let roastMessage: String
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            // Dark overlay with blur
            Color.black.opacity(0.95)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Main completion card
                VStack(spacing: 30) {
                    // Success icon with glow
                    ZStack {
                        Circle()
                            .fill(Color.cyan.opacity(0.25))
                            .frame(width: 150, height: 150)
                            .blur(radius: 30)

                        Circle()
                            .fill(Color.cyan)
                            .frame(width: 100, height: 100)

                        Image(systemName: "checkmark")
                            .font(.system(size: 50, weight: .heavy))
                            .foregroundColor(.black)
                    }
                    .padding(.top, 40)

                    // Title
                    VStack(spacing: 12) {
                        Text("All Clean!")
                            .font(.system(size: 52, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)

                        Text("Speaker is ready to go ✨")
                            .font(.system(size: 19, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }

                    // Roast message card
                    Text(roastMessage)
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .lineSpacing(7)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 28)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.cyan.opacity(0.15),
                                            Color.cyan.opacity(0.08)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1.5)
                                )
                        )
                        .padding(.horizontal, 25)
                        .padding(.bottom, 50)
                }
                .background(
                    RoundedRectangle(cornerRadius: 32)
                        .fill(Color(white: 0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 32)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .padding(.horizontal, 25)
                .shadow(color: Color.cyan.opacity(0.2), radius: 30, x: 0, y: 15)

                Spacer()
            }
        }
    }
}

// Floating particle component for cleaning process
struct FloatingParticle: View {
    let x: CGFloat
    let y: CGFloat
    let delay: Double
    let color: Color

    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(color.opacity(0.4))
            .frame(width: 3, height: 3)
            .blur(radius: 1)
            .position(x: x, y: y + offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 3.0)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    offset = -40
                }

                withAnimation(
                    .easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    opacity = 0.6
                }
            }
    }
}

// Ambient particle component for idle screen
struct AmbientParticle: View {
    let delay: Double
    let color: Color

    @State private var animateY: CGFloat = 0
    @State private var animateX: CGFloat = 0
    @State private var opacity: Double = 0.2
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.6), color.opacity(0.3), Color.clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 6
                )
            )
            .frame(width: 12, height: 12)
            .scaleEffect(scale)
            .offset(x: animateX, y: animateY)
            .opacity(opacity)
            .shadow(color: color.opacity(0.5), radius: 8, x: 0, y: 0)
            .onAppear {
                // Slow vertical float
                withAnimation(
                    .easeInOut(duration: 5.0)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    animateY = -40
                }

                // Gentle horizontal drift
                withAnimation(
                    .easeInOut(duration: 4.5)
                    .repeatForever(autoreverses: true)
                    .delay(delay + 0.5)
                ) {
                    animateX = 25
                }

                // Breathing opacity
                withAnimation(
                    .easeInOut(duration: 2.5)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    opacity = 0.6
                }

                // Gentle scale pulse
                withAnimation(
                    .easeInOut(duration: 3.5)
                    .repeatForever(autoreverses: true)
                    .delay(delay + 1.0)
                ) {
                    scale = 1.5
                }
            }
    }
}

#Preview {
    ContentView()
}
