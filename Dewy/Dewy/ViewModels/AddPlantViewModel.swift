import Foundation
import SwiftData
import UIKit
import WidgetKit

@MainActor
@Observable
final class AddPlantViewModel {
    var name = ""
    var species = ""
    var waterIntervalDays = 7
    var feedIntervalDays: Int? = nil
    var lightNeed: LightNeed = .medium
    var roomName = ""
    var notes = ""
    var selectedImage: UIImage?
    var photoData: Data?
    var searchQuery = ""
    var searchResults: [PlantSpecies] = []
    var showCustomEntry = false
    var isSearching = false
    var showImagePicker = false

    private var modelContext: ModelContext?

    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func searchSpecies() {
        guard !searchQuery.isEmpty else {
            searchResults = []
            return
        }
        isSearching = true
        searchResults = PlantDatabaseService.shared.search(query: searchQuery)
        isSearching = false
    }

    func selectSpecies(_ species: PlantSpecies) {
        self.name = species.name
        self.species = species.scientificName ?? ""
        self.waterIntervalDays = species.waterIntervalDays
        self.feedIntervalDays = species.feedIntervalDays
        self.lightNeed = species.lightNeed
        self.searchQuery = ""
        self.searchResults = []
    }

    func processSelectedImage() {
        guard let image = selectedImage else { return }
        photoData = image.jpegData(compressionQuality: 0.7)
    }

    func savePlant() -> Plant? {
        guard let modelContext, !name.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }

        let isPro = StoreKitService.shared.isPro
        let plant = Plant(
            name: name.trimmingCharacters(in: .whitespaces),
            species: species,
            photoData: photoData,
            waterIntervalDays: waterIntervalDays,
            feedIntervalDays: isPro ? feedIntervalDays : nil,
            lightNeed: lightNeed,
            roomName: roomName.isEmpty ? nil : roomName,
            notes: notes.isEmpty ? nil : notes,
            isPro: isPro
        )

        modelContext.insert(plant)
        try? modelContext.save()

        Task {
            let hour = UserDefaults.standard.integer(forKey: "notification_hour")
            let minute = UserDefaults.standard.integer(forKey: "notification_minute")
            await NotificationService.shared.scheduleWateringReminder(for: plant, hour: hour, minute: minute)
            if isPro, let _ = plant.feedIntervalDays {
                await NotificationService.shared.scheduleFeedReminder(for: plant, hour: hour, minute: minute)
            }
            WidgetCenter.shared.reloadAllTimelines()
        }

        return plant
    }
}
