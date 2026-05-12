import SwiftUI
import SwiftData

@main
struct DewyApp: App {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Plant.self, CareEvent.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            return try! ModelContainer(for: schema, configurations: [modelConfiguration])
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(StoreKitService.shared)
                .onAppear {
                    Task {
                        NotificationService.shared.registerCategories()
                        _ = await NotificationService.shared.requestAuthorization()
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
