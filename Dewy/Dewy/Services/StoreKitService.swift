import Foundation
import StoreKit

@MainActor
@Observable
final class StoreKitService {
    static let shared = StoreKitService()

    var isPro: Bool = false
    var isLoading = false
    var product: Product?
    var errorMessage: String?

    nonisolated(unsafe) private var transactionListener: Task<Void, Never>?

    private init() {
        transactionListener = listenForTransactions()
        Task { await loadProduct(); await updateProStatus() }
    }

    deinit {
        transactionListener?.cancel()
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = result {
                    await self.updateProStatus()
                    await transaction.finish()
                }
            }
        }
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [AppConstants.proProductId])
            product = products.first
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func purchasePro() async -> Bool {
        guard let product else {
            await loadProduct()
            guard let product else { return false }
            return await purchase(product: product)
        }
        return await purchase(product: product)
    }

    private func purchase(product: Product) async -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await updateProStatus()
                    await transaction.finish()
                    return true
                case .unverified:
                    errorMessage = "Purchase verification failed"
                    return false
                }
            case .pending:
                errorMessage = "Purchase is pending approval"
                return false
            case .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updateProStatus()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateProStatus() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if transaction.productID == AppConstants.proProductId {
                    isPro = transaction.revocationDate == nil
                    return
                }
            }
        }
        isPro = false
    }
}
