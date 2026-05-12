import WidgetKit
import SwiftUI
import SwiftData

struct ThirstyPlant: Codable, Identifiable {
    let id: String
    let name: String
    let isOverdue: Bool
}

struct DewyWidgetEntry: TimelineEntry {
    let date: Date
    let thirstyPlants: [ThirstyPlant]
    let allHappy: Bool
}

struct DewyProvider: TimelineProvider {
    func placeholder(in context: Context) -> DewyWidgetEntry {
        DewyWidgetEntry(date: Date(), thirstyPlants: [
            ThirstyPlant(id: "1", name: "Monstera", isOverdue: false),
            ThirstyPlant(id: "2", name: "Snake Plant", isOverdue: true)
        ], allHappy: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (DewyWidgetEntry) -> Void) {
        let entry = loadEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DewyWidgetEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: AppConstants.widgetRefreshHours, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func loadEntry() -> DewyWidgetEntry {
        let schema = Schema([Plant.self, CareEvent.self])
        guard let container = try? ModelContainer(for: schema) else {
            return DewyWidgetEntry(date: Date(), thirstyPlants: [], allHappy: true)
        }

        let context = container.mainContext
        let descriptor = FetchDescriptor<Plant>(sortBy: [SortDescriptor(\.nextWaterDate)])

        guard let plants = try? context.fetch(descriptor) else {
            return DewyWidgetEntry(date: Date(), thirstyPlants: [], allHappy: true)
        }

        let thirsty = plants.filter { $0.isThirsty }.map {
            ThirstyPlant(id: $0.id.uuidString, name: $0.name, isOverdue: $0.isOverdue)
        }

        return DewyWidgetEntry(
            date: Date(),
            thirstyPlants: thirsty,
            allHappy: thirsty.isEmpty
        )
    }
}
