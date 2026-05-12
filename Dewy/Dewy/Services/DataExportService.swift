import Foundation
import SwiftData

@MainActor
final class DataExportService {
    static let shared = DataExportService()

    private init() {}

    func exportAsJSON(plants: [Plant]) throws -> URL {
        let data = try JSONEncoder().encode(plants.map { PlantExport(from: $0) })
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("dewy_export_\(Int(Date().timeIntervalSince1970)).json")
        try data.write(to: url)
        return url
    }

    func exportAsCSV(plants: [Plant]) throws -> URL {
        var csv = "Name,Species,Water Interval,Last Watered,Next Water,Light Need,Room,Notes\n"
        for plant in plants {
            let lastWatered = plant.lastWateredDate.map { DateFormatters.shortDate.string(from: $0) } ?? ""
            let nextWater = DateFormatters.shortDate.string(from: plant.nextWaterDate)
            csv += "\"\(plant.name)\",\"\(plant.species)\",\(plant.waterIntervalDays),\"\(lastWatered)\",\"\(nextWater)\",\"\(plant.lightNeed.displayName)\",\"\(plant.roomName ?? "")\",\"\(plant.notes ?? "")\"\n"
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("dewy_export_\(Int(Date().timeIntervalSince1970)).csv")
        try csv.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}

struct PlantExport: Codable {
    let name: String
    let species: String
    let waterIntervalDays: Int
    let feedIntervalDays: Int?
    let lastWateredDate: Date?
    let lastFedDate: Date?
    let nextWaterDate: Date
    let nextFeedDate: Date?
    let lightNeed: String
    let roomName: String?
    let notes: String?
    let careEvents: [CareEventExport]

    init(from plant: Plant) {
        self.name = plant.name
        self.species = plant.species
        self.waterIntervalDays = plant.waterIntervalDays
        self.feedIntervalDays = plant.feedIntervalDays
        self.lastWateredDate = plant.lastWateredDate
        self.lastFedDate = plant.lastFedDate
        self.nextWaterDate = plant.nextWaterDate
        self.nextFeedDate = plant.nextFeedDate
        self.lightNeed = plant.lightNeed.rawValue
        self.roomName = plant.roomName
        self.notes = plant.notes
        self.careEvents = plant.careEvents.map { CareEventExport(from: $0) }
    }
}

struct CareEventExport: Codable {
    let type: String
    let date: Date
    let note: String?

    init(from event: CareEvent) {
        self.type = event.type.rawValue
        self.date = event.date
        self.note = event.note
    }
}
