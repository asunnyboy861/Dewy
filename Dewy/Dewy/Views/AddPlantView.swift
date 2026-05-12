import SwiftUI
import SwiftData

struct AddPlantView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = AddPlantViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        viewModel.showImagePicker = true
                    } label: {
                        HStack {
                            if let photoData = viewModel.photoData,
                               let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            } else {
                                Image(systemName: "camera.fill")
                                    .font(.title2)
                                    .foregroundStyle(.textSecondary)
                                    .frame(width: 60, height: 60)
                                    .background(Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            Text("Add Photo (Optional)")
                                .foregroundStyle(.adaptiveBlue)
                        }
                    }
                }

                Section {
                    TextField("Plant Name", text: $viewModel.name)

                    HStack {
                        TextField("Search species...", text: $viewModel.searchQuery)
                            .onChange(of: viewModel.searchQuery) {
                                viewModel.searchSpecies()
                            }

                        if !viewModel.searchQuery.isEmpty {
                            Button("Clear") {
                                viewModel.searchQuery = ""
                                viewModel.searchResults = []
                            }
                            .font(.caption)
                        }
                    }

                    if !viewModel.searchResults.isEmpty {
                        ForEach(viewModel.searchResults.prefix(5)) { species in
                            Button {
                                viewModel.selectSpecies(species)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(species.name)
                                        .font(.subheadline)
                                        .foregroundStyle(.textPrimary)
                                    if let sci = species.scientificName {
                                        Text(sci)
                                            .font(.caption)
                                            .foregroundStyle(.textSecondary)
                                            .italic()
                                    }
                                    Text("Water every \(species.waterIntervalDays) days")
                                        .font(.caption2)
                                        .foregroundStyle(.adaptiveBlue)
                                }
                            }
                        }
                    }

                    if viewModel.name.isEmpty && viewModel.searchQuery.isEmpty {
                        Button("Enter Custom Plant") {
                            viewModel.showCustomEntry = true
                        }
                        .foregroundStyle(.adaptiveBlue)
                    }
                } header: {
                    Text("Plant Info")
                }

                Section {
                    Stepper("Water every \(viewModel.waterIntervalDays) days", value: $viewModel.waterIntervalDays, in: 1...30)

                    Picker("Light Need", selection: $viewModel.lightNeed) {
                        ForEach(LightNeed.allCases, id: \.self) { need in
                            Label(need.displayName, systemImage: need.icon).tag(need)
                        }
                    }

                    if StoreKitService.shared.isPro {
                        Stepper("Fertilize every \(viewModel.feedIntervalDays ?? 30) days", value: Binding(
                            get: { viewModel.feedIntervalDays ?? 30 },
                            set: { viewModel.feedIntervalDays = $0 }
                        ), in: 14...180)
                    }
                } header: {
                    Text("Care Schedule")
                }

                Section {
                    TextField("Room (Optional)", text: $viewModel.roomName)
                    TextField("Notes (Optional)", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Add Plant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        viewModel.configure(modelContext: modelContext)
                        if viewModel.savePlant() != nil {
                            dismiss()
                        }
                    }
                    .bold()
                    .disabled(viewModel.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .sheet(isPresented: $viewModel.showImagePicker) {
                ImagePicker(image: $viewModel.selectedImage) { image in
                    viewModel.selectedImage = image
                    viewModel.processSelectedImage()
                }
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onImagePicked: (UIImage) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
                parent.onImagePicked(image)
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}
