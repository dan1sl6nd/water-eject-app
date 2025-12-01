//
//  RippleView.swift
//  Water Eject
//
//  Ripple animation component for visual feedback
//

import SwiftUI

struct RippleView: View {
    let delay: Double
    let colors: [Color]
    @State private var animate = false

    init(delay: Double, colors: [Color] = [Color.cyan, Color(red: 1.0, green: 0.0, blue: 0.5)]) {
        self.delay = delay
        self.colors = colors
    }

    var body: some View {
        ZStack {
            // Outer ripple with neon gradient
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            colors[0].opacity(0.6),
                            colors[1].opacity(0.4),
                            colors[0].opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
                .frame(width: 250, height: 250)
                .scaleEffect(animate ? 1.8 : 1.0)
                .opacity(animate ? 0 : 0.8)
                .blur(radius: animate ? 4 : 0)

            // Inner glow pulse
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            colors[1].opacity(0.25),
                            colors[0].opacity(0.15),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 100,
                        endRadius: 150
                    )
                )
                .frame(width: 250, height: 250)
                .scaleEffect(animate ? 1.6 : 1.0)
                .opacity(animate ? 0 : 0.6)
        }
        .onAppear {
            withAnimation(
                .easeOut(duration: 2.5)
                .repeatForever(autoreverses: false)
                .delay(delay)
            ) {
                animate = true
            }
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        RippleView(delay: 0)
        RippleView(delay: 0.4)
        RippleView(delay: 0.8)
    }
}
