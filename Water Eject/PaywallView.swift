//
//  PaywallView.swift
//  Water Eject
//
//  Hard paywall with cyberpunk design - must purchase to continue
//

import SwiftUI
import StoreKit

struct PaywallView: View {
    @Binding var hasAccess: Bool
    @StateObject private var store = StoreKitManager()
    @State private var selectedProductID: String = StoreKitManager.weeklySubscriptionID
    @State private var isProcessing = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var showError = false
    @State private var errorMessage = ""

    let features: [Feature] = [
        Feature(icon: "drop.fill", title: "Unlimited Water Ejections", color: .cyan),
        Feature(icon: "waveform.path", title: "All 5 Audio Patterns", color: .pink),
        Feature(icon: "speaker.wave.3.fill", title: "165Hz Optimal Frequency", color: .cyan),
        Feature(icon: "arrow.clockwise", title: "Regular Updates", color: .pink),
        Feature(icon: "crown.fill", title: "Premium Access", color: .cyan)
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

                AmbientParticle(delay: 1.5, color: Color(red: 1.0, green: 0.0, blue: 0.5))
                    .offset(x: 130, y: -150)

                AmbientParticle(delay: 3.0, color: Color.cyan)
                    .offset(x: -100, y: 100)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 60)

                    // App icon/logo with pulse
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.3),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 160, height: 160)
                            .blur(radius: 30)
                            .scaleEffect(pulseScale)

                        Image(systemName: "drop.fill")
                            .font(.system(size: 70, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.0, green: 1.0, blue: 1.0),
                                        Color(red: 1.0, green: 0.0, blue: 0.5)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.8), radius: 20, x: 0, y: 0)
                    }
                    .padding(.bottom, 30)

                    // Title
                    VStack(spacing: 12) {
                        Text("Unlock Premium")
                            .font(.system(size: 36, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.4), radius: 15, x: 0, y: 0)

                        Text("Save your device from water damage")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.bottom, 40)

                    // Features list
                    VStack(spacing: 16) {
                        ForEach(features, id: \.title) { feature in
                            FeatureRow(feature: feature)
                        }
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 40)

                    // Pricing options
                    if store.isLoading && store.products.isEmpty {
                        // Loading state
                        VStack(spacing: 16) {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Color(red: 0.0, green: 1.0, blue: 1.0)))
                                .scaleEffect(1.5)

                            Text("Loading offers...")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .frame(height: 200)
                    } else if store.products.isEmpty {
                        // No products available
                        Text("Unable to load products. Please check your internet connection.")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .frame(height: 200)
                    } else {
                        // Show pricing cards
                        VStack(spacing: 16) {
                            ForEach(store.products, id: \.id) { product in
                                PricingCard(
                                    product: product,
                                    isSelected: selectedProductID == product.id,
                                    onTap: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedProductID = product.id
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 28)
                    }

                    Spacer()
                        .frame(height: 30)

                    // Purchase button
                    VStack(spacing: 16) {
                        Button(action: {
                            handlePurchase()
                        }) {
                            HStack(spacing: 12) {
                                if isProcessing {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(1.2)
                                } else {
                                    Image(systemName: "lock.open.fill")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundColor(.white)

                                    Text("Continue")
                                        .font(.system(size: 22, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 62)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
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
                                    .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.6), radius: 20, x: 0, y: 10)
                            )
                        }
                        .disabled(isProcessing || store.products.isEmpty)
                        .opacity((isProcessing || store.products.isEmpty) ? 0.7 : 1.0)
                        .padding(.horizontal, 28)

                        // Restore purchases button
                        Button(action: {
                            handleRestore()
                        }) {
                            Text("Restore Purchases")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.6))
                                .underline()
                        }
                        .disabled(isProcessing)

                        // Subscription info for selected plan
                        if let selectedProduct = store.products.first(where: { $0.id == selectedProductID }) {
                            subscriptionInfoText(for: selectedProduct)
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.5))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                                .padding(.top, 8)
                        }

                        // Legal text
                        VStack(spacing: 8) {
                            Text("Secure payment with App Store")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.5))

                            HStack(spacing: 16) {
                                Button("Terms") {
                                    // Handle terms - add your terms URL
                                    if let url = URL(string: "https://yourwebsite.com/terms") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.4))

                                Text("•")
                                    .foregroundColor(.white.opacity(0.3))

                                Button("Privacy") {
                                    // Handle privacy - add your privacy URL
                                    if let url = URL(string: "https://yourwebsite.com/privacy") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.4))
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 50)
                }
            }

            // Error alert overlay
            if showError {
                VStack {
                    Spacer()
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(Color(red: 1.0, green: 0.0, blue: 0.5))
                        Text(errorMessage)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.9))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(red: 1.0, green: 0.0, blue: 0.5), lineWidth: 1.5)
                            )
                    )
                    .padding(.horizontal, 28)
                    .padding(.bottom, 50)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .onAppear {
            // Start pulse animation
            withAnimation(
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
            ) {
                pulseScale = 1.2
            }
        }
        .onChange(of: store.hasAccess) { oldValue, newValue in
            if newValue {
                // User has active subscription
                hasAccess = true
            }
        }
    }

    // MARK: - Purchase Handling

    private func handlePurchase() {
        guard let product = store.products.first(where: { $0.id == selectedProductID }) else {
            showErrorMessage("Product not available")
            return
        }

        isProcessing = true

        Task {
            do {
                let success = try await store.purchase(product)

                if success {
                    // Purchase successful
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        hasAccess = true
                    }
                }
            } catch {
                // Show error
                showErrorMessage(error.localizedDescription)
            }

            isProcessing = false
        }
    }

    private func handleRestore() {
        isProcessing = true

        Task {
            do {
                try await store.restorePurchases()

                // Check if user has access after restore
                if store.hasAccess {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        hasAccess = true
                    }
                } else {
                    showErrorMessage("No previous purchases found")
                }
            } catch {
                showErrorMessage("Restore failed. Please try again.")
            }

            isProcessing = false
        }
    }

    private func showErrorMessage(_ message: String) {
        errorMessage = message
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showError = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showError = false
            }
        }
    }

    // MARK: - Subscription Info

    @ViewBuilder
    private func subscriptionInfoText(for product: Product) -> some View {
        if product.id == StoreKitManager.weeklySubscriptionID {
            Text("3-day free trial, then \(product.displayPrice)/week. Cancel anytime.")
        } else {
            Text("Billed annually at \(product.displayPrice). Cancel anytime.")
        }
    }
}

// MARK: - Pricing Card

struct PricingCard: View {
    let product: Product
    let isSelected: Bool
    let onTap: () -> Void

    @State private var isWeekly: Bool = false

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                // Trial badge for weekly only
                if isWeekly {
                    HStack {
                        Spacer()
                        Text("3-DAY FREE TRIAL")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(.black)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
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
                            )
                            .shadow(color: Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.5), radius: 10)
                        Spacer()
                    }
                    .padding(.top, -20)
                    .padding(.bottom, 12)
                }

                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(isSelected ?
                                  Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.2) :
                                  Color.white.opacity(0.1)
                            )
                            .frame(width: 50, height: 50)

                        Image(systemName: isWeekly ? "calendar" : "calendar.badge.clock")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(isSelected ?
                                           Color(red: 0.0, green: 1.0, blue: 1.0) :
                                           .white.opacity(0.6)
                            )
                    }

                    // Plan details
                    VStack(alignment: .leading, spacing: 4) {
                        Text(product.displayName)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Text(isWeekly ? "Then \(product.displayPrice)/week" : "\(product.displayPrice)/year")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }

                    Spacer()

                    // Price
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(product.displayPrice)
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)

                        if !isWeekly {
                            Text("Best Value")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.0, blue: 0.5))
                        }
                    }

                    // Selection indicator
                    ZStack {
                        Circle()
                            .stroke(isSelected ?
                                   Color(red: 0.0, green: 1.0, blue: 1.0) :
                                   Color.white.opacity(0.3),
                                   lineWidth: 2
                            )
                            .frame(width: 24, height: 24)

                        if isSelected {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.0, green: 1.0, blue: 1.0),
                                            Color(red: 1.0, green: 0.0, blue: 0.5)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 14, height: 14)
                        }
                    }
                }
                .padding(20)
            }
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black.opacity(isSelected ? 0.5 : 0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isSelected ?
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.0, green: 1.0, blue: 1.0),
                                        Color(red: 1.0, green: 0.0, blue: 0.5)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ) :
                                LinearGradient(
                                    colors: [Color.white.opacity(0.2), Color.white.opacity(0.2)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
            )
            .shadow(
                color: isSelected ? Color(red: 0.0, green: 1.0, blue: 1.0).opacity(0.3) : Color.clear,
                radius: isSelected ? 20 : 0,
                x: 0,
                y: 10
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            isWeekly = product.id == StoreKitManager.weeklySubscriptionID
        }
    }
}

// Feature row component
struct FeatureRow: View {
    let feature: Feature

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        (feature.color == .cyan ?
                         Color(red: 0.0, green: 1.0, blue: 1.0) :
                         Color(red: 1.0, green: 0.0, blue: 0.5)).opacity(0.2)
                    )
                    .frame(width: 48, height: 48)

                Image(systemName: feature.icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(
                        feature.color == .cyan ?
                        Color(red: 0.0, green: 1.0, blue: 1.0) :
                        Color(red: 1.0, green: 0.0, blue: 0.5)
                    )
            }

            // Text
            Text(feature.title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)

            Spacer()

            // Checkmark
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color(red: 0.0, green: 1.0, blue: 1.0))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

// Feature data model
struct Feature {
    let icon: String
    let title: String
    let color: ColorType

    enum ColorType {
        case cyan, pink
    }
}

#Preview {
    PaywallView(hasAccess: .constant(false))
}
