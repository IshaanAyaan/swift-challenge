import SwiftUI

struct ParentDashboardView: View {
    @ObservedObject var rootViewModel: RootViewModel
    let onDone: () -> Void

    @StateObject private var viewModel: ParentDashboardViewModel
    @State private var shareURL: URL?

    init(rootViewModel: RootViewModel, onDone: @escaping () -> Void = {}) {
        self.rootViewModel = rootViewModel
        self.onDone = onDone
        _viewModel = StateObject(
            wrappedValue: ParentDashboardViewModel(
                profile: rootViewModel.profile,
                progress: rootViewModel.progress,
                services: AppServices.shared
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Parent Dashboard")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                Text(SubmissionMetadata.coreDisclaimer)
                    .font(.subheadline)
                    .foregroundStyle(.orange)

                Text("Child profile")
                    .font(.headline)
                TextField("Nickname", text: $viewModel.profile.nickname)
                    .textFieldStyle(.roundedBorder)

                Picker("Age band", selection: $viewModel.profile.ageBand) {
                    ForEach(AgeBand.allCases) { band in
                        Text(band.displayName).tag(band)
                    }
                }
                .pickerStyle(.segmented)

                Text("Modules")
                    .font(.headline)
                ForEach(ModuleID.allCases) { module in
                    Toggle(
                        module.title,
                        isOn: Binding(
                            get: { viewModel.profile.modulesEnabled.contains(module) },
                            set: { enabled in
                                if enabled {
                                    viewModel.profile.modulesEnabled.insert(module)
                                } else {
                                    viewModel.profile.modulesEnabled.remove(module)
                                }
                            }
                        )
                    )
                }

                Text("Parent password")
                    .font(.headline)
                SecureField("Update parent password", text: $viewModel.profile.parentPassword)
                    .textFieldStyle(.roundedBorder)
                Text("Use at least 4 characters.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Experience settings")
                        .font(.headline)
                    Toggle("Enable audio cues", isOn: $viewModel.profile.soundEffectsEnabled)
                    Toggle("Enable celebration effects", isOn: $viewModel.profile.celebrationEffectsEnabled)
                    Stepper(value: $viewModel.profile.dailyPracticeGoal, in: 1...7) {
                        Text("Daily practice goal: \(viewModel.profile.dailyPracticeGoal) skills")
                    }
                }

                Text("Safe adults")
                    .font(.headline)
                ForEach($viewModel.profile.safeAdults) { $adult in
                    HStack {
                        TextField("Name", text: $adult.name)
                            .textFieldStyle(.roundedBorder)
                        TextField("Role", text: $adult.role)
                            .textFieldStyle(.roundedBorder)
                        Button(role: .destructive) {
                            viewModel.profile.safeAdults.removeAll(where: { $0.id == adult.id })
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
                Button {
                    viewModel.profile.safeAdults.append(SafeAdult(name: "", role: ""))
                } label: {
                    Label("Add safe adult", systemImage: "plus.circle")
                }

                TextField(
                    "Code word (optional)",
                    text: Binding(
                        get: { viewModel.profile.codeWord ?? "" },
                        set: { viewModel.profile.codeWord = $0.isEmpty ? nil : $0 }
                    )
                )
                .textFieldStyle(.roundedBorder)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Practice summary")
                        .font(.headline)
                    Text("Completed scenarios: \(viewModel.progress.completedScenarioIDs.count)")
                    Text("Badges: \(viewModel.progress.earnedBadges.count)")
                    Text("Reward points: \(viewModel.progress.rewardPoints)")
                    Text("Streak: \(viewModel.progress.streakDays) day(s)")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 8) {
                    Text("About")
                        .font(.headline)

                    NavigationLink {
                        HowItWorksView()
                    } label: {
                        Label("How It Works", systemImage: "book.pages")
                    }

                    NavigationLink {
                        CreditsView()
                    } label: {
                        Label("Credits & Disclosure", systemImage: "person.text.rectangle")
                    }
                }

                HStack(spacing: 10) {
                    Button("Save Parent Settings") {
                        viewModel.saveProfile()
                        rootViewModel.updateProfile(viewModel.profile)
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Done") {
                        viewModel.saveProfile()
                        rootViewModel.updateProfile(viewModel.profile)
                        onDone()
                    }
                    .buttonStyle(.bordered)
                }

                Button("Export Family Safety Card (PDF)") {
                    shareURL = viewModel.exportPDF()
                }
                .buttonStyle(.bordered)
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Parent")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $shareURL) { url in
            ShareSheet(items: [url])
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
