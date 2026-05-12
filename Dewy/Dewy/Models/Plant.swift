import Foundation
import SwiftData

@Model
final class Plant {
    @Attribute(.unique) var id: UUID
    var name: String
    var species: String
    @Attribute(.externalStorage) var photoData: Data?
    var waterIntervalDays: Int
    var feedIntervalDays: Int?
    var lastWateredDate: Date?
    var lastFedDate: Date?
    var nextWaterDate: Date
    var nextFeedDate: Date?
    var lightNeed: LightNeed
    var roomName: String?
    var notes: String?
    var createdAt: Date
    var isPro: Bool

    @Relationship(deleteRule: .cascade, inverse: \CareEvent.plant)
    var careEvents: [CareEvent] = []

    var isThirsty: Bool {
        nextWaterDate <= Date()
    }

    var isOverdue: Bool {
        nextWaterDate < Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
    }

    var isFedToday: Bool {
        guard let lastFed = lastFedDate else { return false }
        return Calendar.current.isDateInToday(lastFed)
    }

    var isWateredToday: Bool {
        guard let lastWatered = lastWateredDate else { return false }
        return Calendar.current.isDateInToday(lastWatered)
    }

    var daysUntilWater: Int {
        let calendar = Calendar.current
        let now = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: nextWaterDate)
        return calendar.dateComponents([.day], from: now, to: target).day ?? 0
    }

    init(
        name: String,
        species: String = "",
        photoData: Data? = nil,
        waterIntervalDays: Int = 7,
        feedIntervalDays: Int? = nil,
        lastWateredDate: Date? = nil,
        lastFedDate: Date? = nil,
        lightNeed: LightNeed = .medium,
        roomName: String? = nil,
        notes: String? = nil,
        isPro: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.species = species
        self.photoData = photoData
        self.waterIntervalDays = waterIntervalDays
        self.feedIntervalDays = feedIntervalDays
        self.lastWateredDate = lastWateredDate
        self.lastFedDate = lastFedDate
        self.lightNeed = lightNeed
        self.roomName = roomName
        self.notes = notes
        self.createdAt = Date()
        self.isPro = isPro
        self.nextWaterDate = Calendar.current.date(byAdding: .day, value: waterIntervalDays, to: Date()) ?? Date()
        if let feedInterval = feedIntervalDays {
            self.nextFeedDate = Calendar.current.date(byAdding: .day, value: feedInterval, to: Date())
        }
    }
}
