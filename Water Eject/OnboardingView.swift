//
//  OnboardingView.swift
//  Water Eject
//
//  Onboarding screens with cyberpunk design
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    @State private var currentPage = 0
    @State private var pageAnimating = false

    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "drop.fill",
            title: "Water Ejection",
            description: "Got your phone wet? We use scientifically-proven sound frequencies to push water out of your speakers.",
            accentColor: .cyan
        ),
        OnboardingPage(
            icon: "waveform.path",
            title: "165Hz Magic",
            description: "Our algorithm cycles through optimal frequencies (150-300Hz) with 165Hz being 94% effective at water removal.",
            accentColor: .pink
        ),
        OnboardingPage(
            icon: "timer",
            title: "60 Second Clean",
            description: "Just 60 seconds of powerful audio vibrations to completely eject water from your device speakers.",
            accentColor: .cyan
        ),
        OnboardingPage(
            icon: "speaker.wave.3.fill",
            title: "Max Volume Required",
            description: "For best results, turn your volume to maximum before starting the water ejection process.",
            accentColor: .pink
        )
    ]

    var body: some View {
        ZStack {
            // Cyberpunk gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.0, blue: 0.15),
                    Color(red: 0.1, green: 0.0, blue: 0.2),
                    Color(red: 0.0, green: 0.05, blue: 0.15)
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

            // Ambient particles
            ZStack {
                AmbientParticle(delay: 0.0, color: Color.cyan)
                    .offset(x: -120, y: -200)

                AmbientParticle(delay: 1.0, color: Color(red: 1.0, green: 0.0, blue: 0.5))
                    .offset(x: 130, y: -150)

                AmbientParticle(delay: 2.0, color: Color.cyan)
                    .offset(x: -100, y: 100)

                AmbientParticle(delay: 3.0, color: Color(red: 1.0, green: 0.0, blue: 0.5))
                    .offset(x: 110, y: 150)
            }

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)

                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ?
                                  LinearGradient(
                                    colors: [Color(red: 0.0, green: 1.0, blue: 1.0), Color(red: 1.0, green: 0.0, blue: 0.5)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                  ) :
                                  LinearGradient(
                                    colors: [Color.white.opacity(0.3), Color.white.opacity(0.3)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                  )
                            )
                            .frame(width: index == currentPage ? 32 : 8, height: 8)
                            .shadow(color: index == currentPage ? Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.6) : Color.clear, radius: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                    }
                }
                .padding(.bottom, 40)

                // Content pages
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)

                Spacer()
                    .frame(height: 40)

                // Navigation buttons
                VStack(spacing: 16) {
                    // Next/Get Started button
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            if currentPage < pages.count - 1 {
                                currentPage += 1
                            } else {
                                isOnboardingComplete = true
                            }
                        }
                    }) {
                        HStack(spacing: 10) {
                            Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            if currentPage == pages.count - 1 {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.0, green: 1.0, blue: 1.0),
                                            Color(red: 1.0, green: 0.0, blue: 0.5)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.5), radius: 15, x: 0, y: 0)
                        )
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 50)
            }
        }
    }
}

// Individual page content
struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var iconScale: CGFloat = 0.5
    @State private var iconOpacity: Double = 0.0
    @State private var textOffset: CGFloat = 30
    @State private var textOpacity: Double = 0.0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Animated icon with glow
            ZStack {
                // Glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                (page.accentColor == .cyan ?
                                 Color(red: 0.0, green: 1.0, blue: 1.0) :
                                 Color(red: 1.0, green: 0.0, blue: 0.5)).opacity(0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 30)

                // Icon
                Image(systemName: page.icon)
                    .font(.system(size: 90, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: page.accentColor == .cyan ? [
                                Color(red: 0.0, green: 1.0, blue: 1.0),
                                Color(red: 1.0, green: 0.0, blue: 0.5)
                            ] : [
                                Color(red: 1.0, green: 0.0, blue: 0.5),
                                Color(red: 0.0, green: 1.0, blue: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(
                        color: (page.accentColor == .cyan ?
                               Color(red: 0.0, green: 1.0, blue: 1.0) :
                               Color(red: 1.0, green: 0.0, blue: 0.5)).opacity(0.8),
                        radius: 20, x: 0, y: 0
                    )
            }
            .scaleEffect(iconScale)
            .opacity(iconOpacity)
            .padding(.bottom, 50)

            // Title
            Text(page.title)
                .font(.system(size: 38, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .shadow(
                    color: (page.accentColor == .cyan ?
                           Color(red: 0.0, green: 1.0, blue: 1.0) :
                           Color(red: 1.0, green: 0.0, blue: 0.5)).opacity(0.4),
                    radius: 15, x: 0, y: 0
                )
                .padding(.bottom, 20)
                .offset(y: textOffset)
                .opacity(textOpacity)

            // Description
            Text(page.description)
                .font(.system(size: 19, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, 40)
                .offset(y: textOffset)
                .opacity(textOpacity)

            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                iconScale = 1.0
                iconOpacity = 1.0
            }

            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                textOffset = 0
                textOpacity = 1.0
            }
        }
    }
}

// Data model for onboarding pages
struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let accentColor: AccentColorType

    enum AccentColorType {
        case cyan, pink
    }
}

#Preview {
    OnboardingView(isOnboardingComplete: .constant(false))
}
