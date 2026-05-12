import SwiftUI
import SwiftData

struct PlantListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = PlantListViewModel()
    @State private var showAddPlant = false
    @State private var selectedPlant: Plant?

    var body: some View {
        NavigationStack {
            Group {
                let allPlants = viewModel.thirstyPlants + viewModel.happyPlants

                if allPlants.isEmpty {
                    ContentUnavailableView(
                        "No Plants Yet",
                        systemImage: "leaf",
                        description: Text("Tap + to add your first plant")
                    )
                } else {
                    List {
                        if !viewModel.thirstyPlants.isEmpty {
                            Section {
                                ForEach(viewModel.thirstyPlants) { plant in
                                    NavigationLink(value: plant) {
                                        PlantRowView(plant: plant) {
                                            viewModel.waterPlant(plant)
                                        }
                                    }
                                }
                                .onDelete { indexSet in
                                    for index in indexSet {
                                        viewModel.deletePlant(viewModel.thirstyPlants[index])
                                    }
                                }
                            } header: {
                                Label("Thirsty", systemImage: "drop.fill")
                                    .foregroundStyle(.adaptiveBlue)
                            }
                        }

                        if !viewModel.happyPlants.isEmpty {
                            Section {
                                ForEach(viewModel.happyPlants) { plant in
                                    NavigationLink(value: plant) {
                                        PlantRowView(plant: plant) {
                                            viewModel.waterPlant(plant)
                                        }
                                    }
                                }
                                .onDelete { indexSet in
                                    for index in indexSet {
                                        viewModel.deletePlant(viewModel.happyPlants[index])
                                    }
                                }
                            } header: {
                                Label("Happy", systemImage: "checkmark.circle.fill")
                                    .foregroundStyle(.adaptiveGreen)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Dewy")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if viewModel.canAddPlant() {
                            showAddPlant = true
                        } else {
                            viewModel.showProUpgrade = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddPlant) {
                AddPlantView()
            }
            .sheet(isPresented: $viewModel.showProUpgrade) {
                ProUpgradeView()
            }
            .navigationDestination(item: $selectedPlant) { plant in
                PlantDetailView(plant: plant)
            }
            .alert("Overdue Plants", isPresented: $viewModel.showOverdueAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("These plants need attention: \(viewModel.overduePlantNames.joined(separator: ", "))")
            }
            .onAppear {
                viewModel.configure(modelContext: modelContext)
                viewModel.loadPlants()
            }
        }
    }
}
