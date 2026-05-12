import SwiftUI

struct ContactSupportView: View {
    @State private var selectedSubject = "General"
    @State private var customSubject = ""
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var errorMessage: String?

    private let subjects = ["General", "Feature Suggestion", "Bug Report", "Usage Question", "Performance Issue", "UI Improvement", "Other"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Subject")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.textPrimary)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                        ForEach(subjects, id: \.self) { subject in
                            Button {
                                selectedSubject = subject
                            } label: {
                                Text(subject)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(minWidth: 100)
                                    .foregroundStyle(selectedSubject == subject ? .white : .textPrimary)
                                    .background(selectedSubject == subject ? Color.adaptiveBlue : Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if selectedSubject == "Other" {
                        TextField("Custom subject...", text: $customSubject)
                            .textFieldStyle(.roundedBorder)
                            .padding(.top, 4)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Name")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.textPrimary)
                    TextField("Your name", text: $name)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Email")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.textPrimary)
                    TextField("your@email.com", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Message")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.textPrimary)
                    TextEditor(text: $message)
                        .frame(minHeight: 120)
                        .padding(4)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.alertRed)
                }

                Button {
                    Task { await submitFeedback() }
                } label: {
                    if isSubmitting {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    } else {
                        Text("Submit")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                }
                .background(Color.adaptiveBlue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(isSubmitting || name.isEmpty || email.isEmpty || message.isEmpty)
            }
            .padding()
        }
        .navigationTitle("Contact Support")
        .alert("Thank You!", isPresented: $showSuccess) {
            Button("OK") {}
        } message: {
            Text("Your feedback has been submitted successfully.")
        }
    }

    private func submitFeedback() async {
        isSubmitting = true
        errorMessage = nil

        let subjectValue = selectedSubject == "Other" ? customSubject : selectedSubject

        let request = FeedbackRequest(
            name: name,
            email: email,
            subject: subjectValue,
            message: message,
            app_name: "Dewy"
        )

        do {
            let url = URL(string: AppConstants.feedbackBackendURL + "/api/feedback")!
            var urlRequest = URLRequest(url: url)
            urlRequest.httpMethod = "POST"
            urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
            urlRequest.httpBody = try JSONEncoder().encode(request)

            let (_, response) = try await URLSession.shared.data(for: urlRequest)

            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                showSuccess = true
                name = ""
                email = ""
                message = ""
                customSubject = ""
                selectedSubject = "General"
            } else {
                errorMessage = "Failed to submit. Please try again."
            }
        } catch {
            errorMessage = "Network error. Please check your connection."
        }

        isSubmitting = false
    }
}

struct FeedbackRequest: Codable {
    let name: String
    let email: String
    let subject: String
    let message: String
    let app_name: String
}
