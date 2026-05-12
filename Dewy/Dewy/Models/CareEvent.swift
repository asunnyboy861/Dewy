import Foundation
import SwiftData

@Model
final class CareEvent {
    @Attribute(.unique) var id: UUID
    var type: CareType
    var date: Date
    var note: String?
    var createdAt: Date

    var plant: Plant?

    init(type: CareType, date: Date = Date(), note: String? = nil, plant: Plant? = nil) {
        self.id = UUID()
        self.type = type
        self.date = date
        self.note = note
        self.createdAt = Date()
        self.plant = plant
    }
}
