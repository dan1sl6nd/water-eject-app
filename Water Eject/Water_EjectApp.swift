//
//  Water_EjectApp.swift
//  Water Eject
//
//  Created by Daniil Mukashev on 2025-11-29.
//

import SwiftUI

@main
struct Water_EjectApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasAccess") private var hasAccess = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                if !hasCompletedOnboarding {
                    // Show onboarding first
                    OnboardingView(isOnboardingComplete: $hasCompletedOnboarding)
                        .transition(.opacity)
                } else if !hasAccess {
                    // Show paywall after onboarding
                    PaywallView(hasAccess: $hasAccess)
                        .transition(.opacity)
                } else {
                    // Show main app after both onboarding and paywall
                    ContentView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: hasCompletedOnboarding)
            .animation(.easeInOut(duration: 0.3), value: hasAccess)
        }
    }
}
