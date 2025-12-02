//
//  StoreKitManager.swift
//  Water Eject
//
//  Manages StoreKit 2 purchases and subscriptions
//

import StoreKit
import SwiftUI
import Combine

@MainActor
class StoreKitManager: ObservableObject {
    // Product IDs - IMPORTANT: Update these with your actual App Store Connect product IDs
    static let weeklySubscriptionID = "com.dan1sland.watereject.weekly"
    static let yearlySubscriptionID = "com.dan1sland.watereject.yearly"

    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProductIDs = Set<String>()
    @Published private(set) var isLoading = false
    @Published var hasAccess = false

    private var updateListenerTask: Task<Void, Error>?

    init() {
        // Start listening for transaction updates
        updateListenerTask = listenForTransactions()

        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Product Loading

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }

        do {
            // Load products from App Store
            let loadedProducts = try await Product.products(for: [
                StoreKitManager.weeklySubscriptionID,
                StoreKitManager.yearlySubscriptionID
            ])

            // Sort: Weekly first, then Yearly
            products = loadedProducts.sorted { product1, product2 in
                if product1.id == StoreKitManager.weeklySubscriptionID {
                    return true
                } else if product2.id == StoreKitManager.weeklySubscriptionID {
                    return false
                }
                return false
            }

            print("✅ Loaded \(products.count) products")
            for product in products {
                print("  - \(product.displayName): \(product.displayPrice)")
            }
        } catch {
            print("❌ Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase Handling

    func purchase(_ product: Product) async throws -> Bool {
        isLoading = true
        defer { isLoading = false }

        print("🛒 Starting purchase for: \(product.displayName)")

        // Attempt purchase
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            // Verify the transaction
            let transaction = try checkVerified(verification)

            // Update purchased products
            await updatePurchasedProducts()

            // Finish the transaction
            await transaction.finish()

            print("✅ Purchase successful: \(product.displayName)")
            return true

        case .userCancelled:
            print("⚠️ User cancelled purchase")
            return false

        case .pending:
            print("⏳ Purchase pending (Ask to Buy)")
            return false

        @unknown default:
            print("❌ Unknown purchase result")
            return false
        }
    }

    // MARK: - Restore Purchases

    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }

        print("🔄 Restoring purchases...")

        // Sync with App Store
        try await AppStore.sync()

        // Update purchased products
        await updatePurchasedProducts()

        print("✅ Restore complete")
    }

    // MARK: - Transaction Verification

    nonisolated private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            // Failed verification, don't provide access
            throw StoreError.failedVerification
        case .verified(let safe):
            // Verification successful
            return safe
        }
    }

    // MARK: - Update Purchased Products

    func updatePurchasedProducts() async {
        var purchasedIDs = Set<String>()

        // Iterate through all transactions
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)

                // Check if transaction is active
                if transaction.revocationDate == nil {
                    purchasedIDs.insert(transaction.productID)
                }
            } catch {
                print("❌ Transaction verification failed: \(error)")
            }
        }

        // Update published properties
        self.purchasedProductIDs = purchasedIDs
        self.hasAccess = !purchasedIDs.isEmpty

        print("📦 Active subscriptions: \(purchasedIDs)")
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Error> {
        return Task {
            // Listen for transaction updates
            for await result in Transaction.updates {
                do {
                    let transaction = try checkVerified(result)

                    // Update purchased products
                    await updatePurchasedProducts()

                    // Finish the transaction
                    await transaction.finish()
                } catch {
                    print("❌ Transaction update failed: \(error)")
                }
            }
        }
    }

    // MARK: - Subscription Status

    func subscriptionStatus(for product: Product) async -> Product.SubscriptionInfo.Status? {
        guard let subscription = product.subscription else {
            return nil
        }

        do {
            let statuses = try await subscription.status
            return statuses.first
        } catch {
            print("❌ Failed to get subscription status: \(error)")
            return nil
        }
    }

    // MARK: - Helper Methods

    func product(for id: String) -> Product? {
        return products.first(where: { $0.id == id })
    }

    func isPurchased(_ product: Product) -> Bool {
        return purchasedProductIDs.contains(product.id)
    }
}

// MARK: - Store Errors

enum StoreError: Error {
    case failedVerification
    case productNotFound

    var localizedDescription: String {
        switch self {
        case .failedVerification:
            return "Transaction verification failed"
        case .productNotFound:
            return "Product not found"
        }
    }
}
