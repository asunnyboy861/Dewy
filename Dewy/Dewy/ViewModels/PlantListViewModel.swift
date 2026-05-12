import Foundation
import SwiftData
import WidgetKit

@MainActor
@Observable
final class PlantListViewModel {
    var thirstyPlants: [Plant] = []
    var happyPlants: [Plant] = []
    var showProUpgrade = false
    var showOverdueAlert = false
    var overduePlantNames: [String] = []

    private var modelContext: ModelContext?

    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func loadPlants() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<Plant>(sortBy: [SortDescriptor(\.nextWaterDate)])
        guard let plants = try? modelContext.fetch(descriptor) else { return }

        thirstyPlants = plants.filter { $0.isThirsty }.sorted { $0.nextWaterDate < $1.nextWaterDate }
        happyPlants = plants.filter { !$0.isThirsty }.sorted { $0.nextWaterDate < $1.nextWaterDate }

        let overdue = plants.filter { $0.isOverdue }
        if !overdue.isEmpty {
            overduePlantNames = overdue.map { $0.name }
            showOverdueAlert = true
        }
    }

    func waterPlant(_ plant: Plant) {
        guard !plant.isWateredToday else { return }
        guard let modelContext else { return }

        let event = CareEvent(type: .water, plant: plant)
        modelContext.insert(event)

        plant.lastWateredDate = Date()
        plant.nextWaterDate = Date().adding(days: plant.waterIntervalDays)

        try? modelContext.save()

        Task {
            await NotificationService.shared.cancelReminder(for: plant)
            let hour = UserDefaults.standard.integer(forKey: "notification_hour")
            let minute = UserDefaults.standard.integer(forKey: "notification_minute")
            await NotificationService.shared.scheduleWateringReminder(for: plant, hour: hour, minute: minute)
            WidgetCenter.shared.reloadAllTimelines()
        }

        loadPlants()
    }

    func canAddPlant() -> Bool {
        guard let modelContext else { return true }
        let isPro = StoreKitService.shared.isPro
        if isPro { return true }
        let count = (try? modelContext.fetchCount(FetchDescriptor<Plant>())) ?? 0
        return count < AppConstants.freePlantLimit
    }

    func plantCount() -> Int {
        guard let modelContext else { return 0 }
        return (try? modelContext.fetchCount(FetchDescriptor<Plant>())) ?? 0
    }

    func deletePlant(_ plant: Plant) {
        guard let modelContext else { return }
        modelContext.delete(plant)
        try? modelContext.save()

        Task {
            await NotificationService.shared.cancelReminder(for: plant)
            WidgetCenter.shared.reloadAllTimelines()
        }

        loadPlants()
    }
}
