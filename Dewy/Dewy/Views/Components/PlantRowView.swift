import SwiftUI

struct PlantRowView: View {
    let plant: Plant
    var onWater: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            if let photoData = plant.photoData,
               let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Image(systemName: "leaf.fill")
                    .font(.title2)
                    .foregroundStyle(.adaptiveGreen)
                    .frame(width: 48, height: 48)
                    .background(Color.adaptiveGreen.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(plant.name)
                    .font(.headline)
                    .foregroundStyle(.textPrimary)

                if !plant.species.isEmpty {
                    Text(plant.species)
                        .font(.subheadline)
                        .foregroundStyle(.textSecondary)
                        .lineLimit(1)
                }

                WateringStatusBadge(plant: plant)
            }

            Spacer()

            if plant.isThirsty && !plant.isWateredToday {
                Button {
                    onWater?()
                } label: {
                    Image(systemName: "drop.fill")
                        .font(.body)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.adaptiveBlue)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            } else if plant.isWateredToday {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.adaptiveGreen)
            }
        }
        .padding(.vertical, 4)
    }
}
