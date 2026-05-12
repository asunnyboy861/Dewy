import Foundation

@MainActor
final class SmartScheduleEngine {
    static let shared = SmartScheduleEngine()

    private init() {}

    struct ScheduleSuggestion {
        let suggestedInterval: Int
        let confidence: Double
        let reason: String
    }

    func analyzeWateringPattern(plant: Plant) -> ScheduleSuggestion? {
        let waterEvents = plant.careEvents
            .filter { $0.type == .water }
            .sorted { $0.date > $1.date }
            .prefix(30)

        guard waterEvents.count >= AppConstants.smartScheduleMinRecords else {
            return nil
        }

        let dates = Array(waterEvents.map { $0.date }.reversed())
        var intervals: [Double] = []
        for i in 0..<(dates.count - 1) {
            let days = Calendar.current.dateComponents([.day], from: dates[i], to: dates[i + 1]).day ?? 0
            if days > 0 {
                intervals.append(Double(days))
            }
        }

        guard !intervals.isEmpty else { return nil }

        let weightedSum = intervals.enumerated().reduce(0.0) { sum, entry in
            let weight = Double(entry.offset + 1) / Double(intervals.count)
            return sum + entry.element * weight
        }
        let totalWeight = (1...intervals.count).reduce(0.0) { $0 + Double($1) / Double(intervals.count) }
        let weightedAvg = weightedSum / totalWeight

        let seasonalFactor = Season.current().waterFactor
        let adjustedInterval = weightedAvg * seasonalFactor

        let suggestedInterval = max(1, Int(round(adjustedInterval)))

        let variance = intervals.reduce(0.0) { $0 + pow($1 - weightedAvg, 2) } / Double(intervals.count)
        let stdDev = sqrt(variance)
        let coefficientOfVariation = stdDev / weightedAvg
        let confidence = max(0, min(1, 1 - coefficientOfVariation))

        let seasonName = Season.current().rawValue.capitalized
        let reason = "Based on \(waterEvents.count) watering records, \(seasonName) adjusted"

        return ScheduleSuggestion(
            suggestedInterval: suggestedInterval,
            confidence: confidence,
            reason: reason
        )
    }
}
