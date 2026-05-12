import SwiftUI
import SwiftData

struct PlantDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let plant: Plant
    @State private var viewModel = PlantDetailViewModel()
    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false
    @State private var editName = ""
    @State private var editRoom = ""
    @State private var editNotes = ""
    @State private var editWaterInterval = 7

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                heroSection

                quickActionsSection

                if let suggestion = viewModel.smartSuggestion, StoreKitService.shared.isPro {
                    smartSuggestionSection(suggestion)
                }

                infoSection

                CareHistoryCalendar(events: viewModel.careEvents(for: plant))

                careHistoryList
            }
            .padding()
        }
        .navigationTitle(plant.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Menu {
                    Button {
                        editName = plant.name
                        editRoom = plant.roomName ?? ""
                        editNotes = plant.notes ?? ""
                        editWaterInterval = plant.waterIntervalDays
                        showEditSheet = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            editSheet
        }
        .alert("Delete Plant?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                viewModel.configure(modelContext: modelContext)
                viewModel.deletePlant(plant)
            }
        } message: {
            Text("This will remove \(plant.name) and all its care history.")
        }
        .onAppear {
            viewModel.configure(modelContext: modelContext)
            viewModel.analyzeSchedule(for: plant)
        }
    }

    private var heroSection: some View {
        VStack(spacing: 12) {
            if let photoData = plant.photoData,
               let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.adaptiveGreen)
                    .frame(height: 120)
                    .frame(maxWidth: .infinity)
                    .background(Color.adaptiveGreen.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            WateringStatusBadge(plant: plant)
                .font(.subheadline)
        }
    }

    private var quickActionsSection: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.configure(modelContext: modelContext)
                viewModel.waterPlant(plant)
            } label: {
                Label(plant.isWateredToday ? "Watered" : "Water", systemImage: "drop.fill")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(plant.isWateredToday ? .gray : .adaptiveBlue)
            .disabled(plant.isWateredToday)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if StoreKitService.shared.isPro {
                Button {
                    viewModel.configure(modelContext: modelContext)
                    viewModel.fertilizePlant(plant)
                } label: {
                    Label(plant.isFedToday ? "Fed" : "Fertilize", systemImage: "leaf.fill")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(plant.isFedToday ? .gray : .adaptiveGreen)
                .disabled(plant.isFedToday)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    private func smartSuggestionSection(_ suggestion: SmartScheduleEngine.ScheduleSuggestion) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Smart Schedule", systemImage: "brain.head.profile")
                .font(.subheadline)
                .bold()
                .foregroundStyle(.adaptiveBlue)

            Text(suggestion.reason)
                .font(.caption)
                .foregroundStyle(.textSecondary)

            HStack {
                Text("Suggested: every \(suggestion.suggestedInterval) days")
                    .font(.subheadline)
                    .foregroundStyle(.textPrimary)

                Spacer()

                Text("Confidence: \(Int(suggestion.confidence * 100))%")
                    .font(.caption)
                    .foregroundStyle(.textSecondary)

                if suggestion.confidence < AppConstants.smartScheduleConfidenceThreshold {
                    Button("Apply") {
                        viewModel.configure(modelContext: modelContext)
                        viewModel.applySuggestion(for: plant)
                    }
                    .font(.caption)
                    .buttonStyle(.borderedProminent)
                    .tint(.adaptiveBlue)
                    .clipShape(Capsule())
                }
            }
        }
        .padding()
        .background(Color.adaptiveBlue.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !plant.species.isEmpty {
                InfoRow(label: "Species", value: plant.species, icon: "leaf")
            }
            InfoRow(label: "Water Every", value: "\(plant.waterIntervalDays) days", icon: "drop")
            InfoRow(label: "Next Water", value: DateFormatters.shortDate.string(from: plant.nextWaterDate), icon: "calendar")
            InfoRow(label: "Light", value: plant.lightNeed.displayName, icon: plant.lightNeed.icon)
            if let room = plant.roomName {
                InfoRow(label: "Room", value: room, icon: "location")
            }
            if let notes = plant.notes {
                InfoRow(label: "Notes", value: notes, icon: "note.text")
            }
        }
        .padding()
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var careHistoryList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Care History")
                .font(.headline)
                .foregroundStyle(.textPrimary)

            let events = viewModel.careEvents(for: plant)
            if events.isEmpty {
                Text("No care events yet")
                    .font(.subheadline)
                    .foregroundStyle(.textSecondary)
            } else {
                ForEach(events.prefix(10)) { event in
                    HStack {
                        Image(systemName: event.type.icon)
                            .foregroundStyle(event.type == .water ? .adaptiveBlue : .adaptiveGreen)
                            .frame(width: 28)

                        Text(event.type.displayName)
                            .font(.subheadline)

                        Spacer()

                        Text(DateFormatters.shortDate.string(from: event.date))
                            .font(.caption)
                            .foregroundStyle(.textSecondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var editSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $editName)
                    TextField("Room", text: $editRoom)
                }
                Section {
                    Stepper("Water every \(editWaterInterval) days", value: $editWaterInterval, in: 1...30)
                }
                Section {
                    TextField("Notes", text: $editNotes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Edit Plant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showEditSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.configure(modelContext: modelContext)
                        viewModel.updatePlant(
                            plant,
                            name: editName,
                            waterIntervalDays: editWaterInterval,
                            roomName: editRoom.isEmpty ? nil : editRoom,
                            notes: editNotes.isEmpty ? nil : editNotes
                        )
                        showEditSheet = false
                    }
                    .bold()
                }
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.adaptiveBlue)
                .frame(width: 28)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.textSecondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .foregroundStyle(.textPrimary)
        }
    }
}
