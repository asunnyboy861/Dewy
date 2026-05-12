import WidgetKit
import SwiftUI

struct DewyWidgetEntryView: View {
    let entry: DewyWidgetEntry

    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(spacing: 8) {
            if entry.allHappy {
                Image(systemName: "leaf.circle.fill")
                    .font(.title)
                    .foregroundStyle(.green)
                Text("All plants happy!")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Image(systemName: "drop.fill")
                    .font(.title)
                    .foregroundStyle(.blue)
                Text("\(entry.thirstyPlants.count) plant\(entry.thirstyPlants.count == 1 ? "" : "s") need water")
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
            }
        }
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }

    private var mediumView: some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Image(systemName: entry.allHappy ? "leaf.circle.fill" : "drop.fill")
                    .font(.title2)
                    .foregroundStyle(entry.allHappy ? .green : .blue)

                if entry.allHappy {
                    Text("All happy!")
                        .font(.caption)
                        .bold()
                } else {
                    Text("\(entry.thirstyPlants.count) thirsty")
                        .font(.caption)
                        .bold()
                }
            }
            .frame(maxWidth: .infinity)

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                if entry.allHappy {
                    Text("No plants need water right now")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(entry.thirstyPlants.prefix(3)) { plant in
                        HStack(spacing: 4) {
                            Image(systemName: plant.isOverdue ? "exclamationmark.circle.fill" : "drop.fill")
                                .font(.caption2)
                                .foregroundStyle(plant.isOverdue ? .red : .blue)
                            Text(plant.name)
                                .font(.caption)
                                .lineLimit(1)
                        }
                    }
                    if entry.thirstyPlants.count > 3 {
                        Text("+\(entry.thirstyPlants.count - 3) more")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(.systemBackground)
        }
    }
}
