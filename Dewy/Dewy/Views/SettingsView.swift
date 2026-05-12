import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SettingsViewModel()
    @State private var showProUpgrade = false
    @State private var showExportSheet = false
    @State private var exportURL: URL?

    var body: some View {
        NavigationStack {
            Form {
                if !viewModel.isPro {
                    Section {
                        Button {
                            showProUpgrade = true
                        } label: {
                            HStack {
                                Image(systemName: "leaf.circle.fill")
                                    .foregroundStyle(.adaptiveGreen)
                                Text("Upgrade to Pro")
                                    .foregroundStyle(.textPrimary)
                                Spacer()
                                Text("$2.99")
                                    .font(.caption)
                                    .foregroundStyle(.textSecondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.textSecondary)
                            }
                        }
                    }
                } else {
                    Section {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.adaptiveGreen)
                            Text("Dewy Pro")
                                .foregroundStyle(.textPrimary)
                            Spacer()
                            Text("Active")
                                .font(.caption)
                                .foregroundStyle(.adaptiveGreen)
                        }
                    }
                }

                Section {
                    HStack {
                        Text("Notification Time")
                        Spacer()
                        DatePicker("", selection: Binding(
                            get: {
                                let hour = viewModel.notificationHour
                                let minute = viewModel.notificationMinute
                                var components = DateComponents()
                                components.hour = hour
                                components.minute = minute
                                return Calendar.current.date(from: components) ?? Date()
                            },
                            set: { date in
                                viewModel.notificationHour = Calendar.current.component(.hour, from: date)
                                viewModel.notificationMinute = Calendar.current.component(.minute, from: date)
                                Task {
                                    let descriptor = FetchDescriptor<Plant>()
                                    if let plants = try? modelContext.fetch(descriptor) {
                                        await viewModel.rescheduleAllNotifications(plants: plants)
                                    }
                                }
                            }
                        ), displayedComponents: .hourAndMinute)
                        .labelsHidden()
                    }

                    NavigationLink {
                        ContactSupportView()
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
                    }
                } header: {
                    Text("Preferences")
                }

                if viewModel.isPro {
                    Section {
                        Toggle("iCloud Sync", isOn: Binding(
                            get: { viewModel.isCloudSyncEnabled },
                            set: { viewModel.toggleCloudSync($0) }
                        ))

                        Menu("Export Data") {
                            Button("Export as JSON") {
                                exportData(format: "json")
                            }
                            Button("Export as CSV") {
                                exportData(format: "csv")
                            }
                        }
                    } header: {
                        Text("Pro Features")
                    }
                }

                Section {
                    Button("Restore Purchases") {
                        Task { await viewModel.restorePurchases() }
                    }

                    Link("Privacy Policy", destination: URL(string: "\(AppConstants.policyBaseURL)/privacy.html")!)
                    Link("Terms of Use", destination: URL(string: "\(AppConstants.policyBaseURL)/terms.html")!)
                    Link("Support", destination: URL(string: "\(AppConstants.policyBaseURL)/support.html")!)
                } header: {
                    Text("Legal")
                }

                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(.textSecondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showProUpgrade) {
                ProUpgradeView()
            }
            .sheet(isPresented: $showExportSheet) {
                if let url = exportURL {
                    ShareSheet(activityItems: [url], applicationActivities: nil)
                }
            }
        }
    }

    private func exportData(format: String) {
        let descriptor = FetchDescriptor<Plant>()
        guard let plants = try? modelContext.fetch(descriptor) else { return }
        if let url = viewModel.exportData(plants: plants, format: format) {
            exportURL = url
            showExportSheet = true
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]?

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
