import Foundation

enum CareType: String, Codable, CaseIterable {
    case water
    case fertilize

    var displayName: String {
        switch self {
        case .water: "Water"
        case .fertilize: "Fertilize"
        }
    }

    var icon: String {
        switch self {
        case .water: "drop.fill"
        case .fertilize: "leaf.fill"
        }
    }
}

enum LightNeed: String, Codable, CaseIterable {
    case low
    case medium
    case high
    case brightIndirect

    var displayName: String {
        switch self {
        case .low: "Low Light"
        case .medium: "Medium Light"
        case .high: "Bright Light"
        case .brightIndirect: "Bright Indirect"
        }
    }

    var icon: String {
        switch self {
        case .low: "sun.min"
        case .medium: "sun.max"
        case .high: "sun.max.fill"
        case .brightIndirect: "sun.and.horizon"
        }
    }
}

enum Season: String, CaseIterable {
    case spring, summer, fall, winter

    var waterFactor: Double {
        switch self {
        case .spring: 0.9
        case .summer: 0.85
        case .fall: 1.0
        case .winter: 1.15
        }
    }

    static func current() -> Season {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .fall
        default: return .winter
        }
    }
}
