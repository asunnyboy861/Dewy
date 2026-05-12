import Foundation

@MainActor
final class PlantDatabaseService {
    static let shared = PlantDatabaseService()

    private var species: [PlantSpecies] = []

    private init() {
        loadDatabase()
    }

    private func loadDatabase() {
        guard let url = Bundle.main.url(forResource: "plants", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([PlantSpecies].self, from: data) else {
            species = Self.builtInSpecies
            return
        }
        species = decoded
    }

    func search(query: String) -> [PlantSpecies] {
        guard !query.isEmpty else { return [] }
        let lowercased = query.lowercased()
        return species.filter {
            $0.name.lowercased().contains(lowercased) ||
            ($0.scientificName?.lowercased().contains(lowercased) ?? false)
        }
    }

    func allSpecies() -> [PlantSpecies] {
        species
    }

    func species(byName name: String) -> PlantSpecies? {
        species.first { $0.name == name }
    }

    private static let builtInSpecies: [PlantSpecies] = [
        PlantSpecies(name: "Snake Plant", scientificName: "Sansevieria trifasciata", waterIntervalDays: 14, feedIntervalDays: 60, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Pothos", scientificName: "Epipremnum aureum", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Monstera", scientificName: "Monstera deliciosa", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "Fiddle Leaf Fig", scientificName: "Ficus lyrata", waterIntervalDays: 10, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "Peace Lily", scientificName: "Spathiphyllum", waterIntervalDays: 5, feedIntervalDays: 45, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Aloe Vera", scientificName: "Aloe barbadensis", waterIntervalDays: 14, feedIntervalDays: 60, lightNeed: .brightIndirect, category: "Succulent"),
        PlantSpecies(name: "Spider Plant", scientificName: "Chlorophytum comosum", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Rubber Plant", scientificName: "Ficus elastica", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "ZZ Plant", scientificName: "Zamioculcas zamiifolia", waterIntervalDays: 14, feedIntervalDays: 60, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Philodendron", scientificName: "Philodendron hederaceum", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Succulent Mix", scientificName: "Various", waterIntervalDays: 14, feedIntervalDays: 60, lightNeed: .high, category: "Succulent"),
        PlantSpecies(name: "Cactus", scientificName: "Cactaceae", waterIntervalDays: 21, feedIntervalDays: 90, lightNeed: .high, category: "Succulent"),
        PlantSpecies(name: "Orchid", scientificName: "Phalaenopsis", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Flowering"),
        PlantSpecies(name: "Boston Fern", scientificName: "Nephrolepis exaltata", waterIntervalDays: 3, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Jade Plant", scientificName: "Crassula ovata", waterIntervalDays: 14, feedIntervalDays: 60, lightNeed: .high, category: "Succulent"),
        PlantSpecies(name: "Calathea", scientificName: "Calathea ornata", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Dracaena", scientificName: "Dracaena marginata", waterIntervalDays: 10, feedIntervalDays: 45, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Chinese Evergreen", scientificName: "Aglaonema", waterIntervalDays: 7, feedIntervalDays: 45, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Pilea", scientificName: "Pilea peperomioides", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "String of Pearls", scientificName: "Senecio rowleyanus", waterIntervalDays: 10, feedIntervalDays: 45, lightNeed: .brightIndirect, category: "Succulent"),
        PlantSpecies(name: "Bird of Paradise", scientificName: "Strelitzia reginae", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .high, category: "Indoor"),
        PlantSpecies(name: "Ficus Benjamina", scientificName: "Ficus benjamina", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "Croton", scientificName: "Codiaeum variegatum", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .high, category: "Indoor"),
        PlantSpecies(name: "Wandering Jew", scientificName: "Tradescantia zebrina", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "English Ivy", scientificName: "Hedera helix", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "African Violet", scientificName: "Saintpaulia", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .medium, category: "Flowering"),
        PlantSpecies(name: "Anthurium", scientificName: "Anthurium andraeanum", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Flowering"),
        PlantSpecies(name: "Agave", scientificName: "Agave americana", waterIntervalDays: 14, feedIntervalDays: 90, lightNeed: .high, category: "Succulent"),
        PlantSpecies(name: "Bamboo Palm", scientificName: "Chamaedorea seifrizii", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Cast Iron Plant", scientificName: "Aspidistra elatior", waterIntervalDays: 10, feedIntervalDays: 60, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Dumb Cane", scientificName: "Dieffenbachia", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Golden Pothos", scientificName: "Epipremnum aureum", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Heartleaf Philodendron", scientificName: "Philodendron hederaceum", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Lucky Bamboo", scientificName: "Dracaena sanderiana", waterIntervalDays: 7, feedIntervalDays: 45, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Parlor Palm", scientificName: "Chamaedorea elegans", waterIntervalDays: 7, feedIntervalDays: 45, lightNeed: .low, category: "Indoor"),
        PlantSpecies(name: "Peperomia", scientificName: "Peperomia obtusifolia", waterIntervalDays: 10, feedIntervalDays: 45, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Ponytail Palm", scientificName: "Beaucarnea recurvata", waterIntervalDays: 14, feedIntervalDays: 60, lightNeed: .high, category: "Succulent"),
        PlantSpecies(name: "Prayer Plant", scientificName: "Maranta leuconeura", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .medium, category: "Indoor"),
        PlantSpecies(name: "Swiss Cheese Plant", scientificName: "Monstera adansonii", waterIntervalDays: 7, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "Yucca", scientificName: "Yucca elephantipes", waterIntervalDays: 10, feedIntervalDays: 60, lightNeed: .high, category: "Indoor"),
        PlantSpecies(name: "Air Plant", scientificName: "Tillandsia", waterIntervalDays: 3, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "Areca Palm", scientificName: "Dypsis lutescens", waterIntervalDays: 5, feedIntervalDays: 30, lightNeed: .brightIndirect, category: "Indoor"),
        PlantSpecies(name: "Basil", scientificName: "Ocimum basilicum", waterIntervalDays: 2, feedIntervalDays: 30, lightNeed: .high, category: "Herb"),
        PlantSpecies(name: "Mint", scientificName: "Mentha", waterIntervalDays: 2, feedIntervalDays: 30, lightNeed: .medium, category: "Herb"),
        PlantSpecies(name: "Rosemary", scientificName: "Salvia rosmarinus", waterIntervalDays: 7, feedIntervalDays: 45, lightNeed: .high, category: "Herb"),
        PlantSpecies(name: "Lavender", scientificName: "Lavandula", waterIntervalDays: 7, feedIntervalDays: 45, lightNeed: .high, category: "Herb"),
        PlantSpecies(name: "Tomato", scientificName: "Solanum lycopersicum", waterIntervalDays: 2, feedIntervalDays: 14, lightNeed: .high, category: "Vegetable"),
        PlantSpecies(name: "Pepper", scientificName: "Capsicum", waterIntervalDays: 3, feedIntervalDays: 21, lightNeed: .high, category: "Vegetable"),
        PlantSpecies(name: "Lettuce", scientificName: "Lactuca sativa", waterIntervalDays: 2, feedIntervalDays: 21, lightNeed: .medium, category: "Vegetable"),
        PlantSpecies(name: "Strawberry", scientificName: "Fragaria", waterIntervalDays: 2, feedIntervalDays: 14, lightNeed: .high, category: "Fruit"),
    ]
}
