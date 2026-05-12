import Foundation

struct PlantSpecies: Codable, Identifiable {
    var id: String { name }
    let name: String
    let scientificName: String?
    let waterIntervalDays: Int
    let feedIntervalDays: Int?
    let lightNeed: LightNeed
    let category: String?
}
