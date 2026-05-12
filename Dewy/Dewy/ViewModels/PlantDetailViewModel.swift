import Foundation
import SwiftData
import WidgetKit

@MainActor
@Observable
final class PlantDetailViewModel {
    var smartSuggestion: SmartScheduleEngine.ScheduleSuggestion?
    var showSuggestionApplied = false

    private var modelContext: ModelContext?

    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func analyzeSchedule(for plant: Plant) {
        smartSuggestion = SmartScheduleEngine.shared.analyzeWateringPattern(plant: plant)
    }

    func applySuggestion(for plant: Plant) {
        guard let suggestion = smartSuggestion else { return }
        guard let modelContext else { return }

        plant.waterIntervalDays = suggestion.suggestedInterval
        plant.nextWaterDate = (plant.lastWateredDate ?? Date()).adding(days: suggestion.suggestedInterval)

        try? modelContext.save()
        showSuggestionApplied = true

        Task {
            await NotificationService.shared.cancelReminder(for: plant)
            let hour = UserDefaults.standard.integer(forKey: "notification_hour")
            let minute = UserDefaults.standard.integer(forKey: "notification_minute")
            await NotificationService.shared.scheduleWateringReminder(for: plant, hour: hour, minute: minute)
            WidgetCenter.shared.reloadAllTimelines()
        }

        analyzeSchedule(for: plant)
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

        analyzeSchedule(for: plant)
    }

    func fertilizePlant(_ plant: Plant) {
        guard StoreKitService.shared.isPro else { return }
        guard !plant.isFedToday else { return }
        guard let modelContext else { return }

        let event = CareEvent(type: .fertilize, plant: plant)
        modelContext.insert(event)

        plant.lastFedDate = Date()
        if let feedInterval = plant.feedIntervalDays {
            plant.nextFeedDate = Date().adding(days: feedInterval)
        }

        try? modelContext.save()

        Task {
            await NotificationService.shared.cancelReminder(for: plant)
            let hour = UserDefaults.standard.integer(forKey: "notification_hour")
            let minute = UserDefaults.standard.integer(forKey: "notification_minute")
            await NotificationService.shared.scheduleFeedReminder(for: plant, hour: hour, minute: minute)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func updatePlant(_ plant: Plant, name: String? = nil, species: String? = nil, waterIntervalDays: Int? = nil, feedIntervalDays: Int? = nil, lightNeed: LightNeed? = nil, roomName: String? = nil, notes: String? = nil, photoData: Data? = nil) {
        guard let modelContext else { return }

        if let name { plant.name = name }
        if let species { plant.species = species }
        if let waterIntervalDays {
            plant.waterIntervalDays = waterIntervalDays
            plant.nextWaterDate = (plant.lastWateredDate ?? Date()).adding(days: waterIntervalDays)
        }
        if let feedIntervalDays {
            plant.feedIntervalDays = feedIntervalDays
            plant.nextFeedDate = Date().adding(days: feedIntervalDays)
        }
        if let lightNeed { plant.lightNeed = lightNeed }
        if let roomName { plant.roomName = roomName }
        if let notes { plant.notes = notes }
        if let photoData { plant.photoData = photoData }

        try? modelContext.save()

        Task {
            await NotificationService.shared.cancelReminder(for: plant)
            let hour = UserDefaults.standard.integer(forKey: "notification_hour")
            let minute = UserDefaults.standard.integer(forKey: "notification_minute")
            await NotificationService.shared.scheduleWateringReminder(for: plant, hour: hour, minute: minute)
            if plant.isPro {
                await NotificationService.shared.scheduleFeedReminder(for: plant, hour: hour, minute: minute)
            }
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func deletePlant(_ plant: Plant) {
        guard let modelContext else { return }
        modelContext.delete(plant)
        try? modelContext.save()

        Task {
            await NotificationService.shared.cancelReminder(for: plant)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func careEvents(for plant: Plant) -> [CareEvent] {
        plant.careEvents.sorted { $0.date > $1.date }
    }

    func eventsForMonth(for plant: Plant, date: Date) -> [CareEvent] {
        let calendar = Calendar.current
        return plant.careEvents.filter { calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
    }
}
