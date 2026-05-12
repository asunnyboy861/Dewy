import SwiftUI
import StoreKit

struct ProUpgradeView: View {
    @State private var isPurchasing = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    private let storeKit = StoreKitService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "leaf.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.adaptiveGreen)

                    Text("Upgrade to Dewy Pro")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.textPrimary)

                    Text("One-time purchase. No subscriptions.")
                        .font(.subheadline)
                        .foregroundStyle(.textSecondary)

                    VStack(alignment: .leading, spacing: 16) {
                        ProFeatureRow(icon: "infinity", title: "Unlimited Plants", description: "No 3-plant limit")
                        ProFeatureRow(icon: "leaf.fill", title: "Fertilize Reminders", description: "Track feeding schedule")
                        ProFeatureRow(icon: "brain.head.profile", title: "Smart Schedule", description: "AI-powered watering suggestions")
                        ProFeatureRow(icon: "icloud.fill", title: "iCloud Sync", description: "Sync across all your devices")
                        ProFeatureRow(icon: "calendar", title: "Care Calendar", description: "Visual care history")
                        ProFeatureRow(icon: "square.and.arrow.up", title: "Data Export", description: "JSON & CSV export")
                        ProFeatureRow(icon: "bell.badge.fill", title: "Custom Notifications", description: "Set your preferred time")
                    }
                    .padding()
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    if let product = storeKit.product {
                        Button {
                            Task { await purchase() }
                        } label: {
                            if isPurchasing {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            } else {
                                Text("Buy for \(product.displayPrice)")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            }
                        }
                        .background(Color.adaptiveBlue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .disabled(isPurchasing)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.alertRed)
                    }

                    Button("Restore Purchases") {
                        Task { await storeKit.restorePurchases() }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.adaptiveBlue)
                }
                .padding()
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func purchase() async {
        isPurchasing = true
        let success = await storeKit.purchasePro()
        isPurchasing = false
        if success {
            dismiss()
        } else if let error = storeKit.errorMessage {
            errorMessage = error
        }
    }
}

struct ProFeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.adaptiveBlue)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(.textPrimary)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
    }
}
