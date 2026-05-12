import SwiftUI

struct WateringStatusBadge: View {
    let plant: Plant

    var body: some View {
        Group {
            if plant.isWateredToday {
                Label("Watered today", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.adaptiveGreen)
            } else if plant.isOverdue {
                Label("Overdue", systemImage: "exclamationmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.alertRed)
            } else if plant.isThirsty {
                Label("Thirsty", systemImage: "drop.fill")
                    .font(.caption)
                    .foregroundStyle(.adaptiveBlue)
            } else {
                Label(plant.daysUntilWater.daysText, systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.textSecondary)
            }
        }
    }
}
