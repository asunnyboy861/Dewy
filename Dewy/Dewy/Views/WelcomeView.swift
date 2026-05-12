import SwiftUI

struct WelcomeView: View {
    var onAddPlant: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "leaf.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.adaptiveGreen)

            VStack(spacing: 8) {
                Text("Welcome to Dewy")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.textPrimary)

                Text("Your plant watering companion.\nNever forget to water again.")
                    .font(.body)
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 16) {
                FeaturePreviewRow(icon: "drop.fill", color: .adaptiveBlue, text: "Smart watering reminders")
                FeaturePreviewRow(icon: "leaf.fill", color: .adaptiveGreen, text: "Track all your plants")
                FeaturePreviewRow(icon: "widget.small", color: .warmYellow, text: "Home Screen widget")
                FeaturePreviewRow(icon: "lock.shield.fill", color: .adaptiveBlue, text: "100% offline, zero tracking")
            }
            .padding()
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button(action: onAddPlant) {
                Label("Add Your First Plant", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(.adaptiveBlue)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()
        }
        .padding(24)
    }
}

struct FeaturePreviewRow: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 28)

            Text(text)
                .font(.body)
                .foregroundStyle(.textPrimary)
        }
    }
}
