import SwiftUI

struct ParentOnboardingView: View {
    @ObservedObject var rootViewModel: RootViewModel
    let onFinished: () -> Void
    let onBack: () -> Void

    @StateObject private var setupViewModel: ParentSetupViewModel

    init(rootViewModel: RootViewModel, onFinished: @escaping () -> Void = {}, onBack: @escaping () -> Void = {}) {
        self.rootViewModel = rootViewModel
        self.onFinished = onFinished
        self.onBack = onBack
        _setupViewModel = StateObject(wrappedValue: ParentSetupViewModel(existing: rootViewModel.profile))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Parent Setup")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                Text("Choose what your child sees and how the experience feels.")
                    .font(.body)
                    .foregroundStyle(.secondary)

                Text(SubmissionMetadata.coreDisclaimer)
                    .font(.subheadline)
                    .foregroundStyle(.orange)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )

                Group {
                    TextField("Child nickname", text: $setupViewModel.nickname)
                        .textFieldStyle(.roundedBorder)

                    Picker("Age band", selection: $setupViewModel.ageBand) {
                        ForEach(AgeBand.allCases) { band in
                            Text(band.displayName).tag(band)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Safe adults")
                        .font(.headline)

                    ForEach($setupViewModel.safeAdults) { $adult in
                        HStack {
                            TextField("Name", text: $adult.name)
                                .textFieldStyle(.roundedBorder)
                            TextField("Role", text: $adult.role)
                                .textFieldStyle(.roundedBorder)
                            Button(role: .destructive) {
                                setupViewModel.removeSafeAdult(id: adult.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .accessibilityLabel("Remove safe adult")
                        }
                    }

                    Button {
                        setupViewModel.addSafeAdult()
                    } label: {
                        Label("Add safe adult", systemImage: "plus.circle")
                    }
                }

                TextField("Family code word (optional)", text: $setupViewModel.codeWord)
                    .textFieldStyle(.roundedBorder)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Parent password")
                        .font(.headline)
                    SecureField("Set password (min 4 characters)", text: $setupViewModel.parentPassword)
                        .textFieldStyle(.roundedBorder)
                    SecureField("Confirm password", text: $setupViewModel.confirmParentPassword)
                        .textFieldStyle(.roundedBorder)
                    if let message = setupViewModel.passwordValidationMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Practice modules")
                        .font(.headline)

                    ForEach(ModuleID.allCases) { module in
                        Button {
                            setupViewModel.toggleModule(module)
                        } label: {
                            HStack {
                                Image(systemName: setupViewModel.modulesEnabled.contains(module) ? "checkmark.square.fill" : "square")
                                    .foregroundStyle(setupViewModel.modulesEnabled.contains(module) ? .green : .secondary)
                                Text(module.title)
                                Spacer()
                                Image(systemName: module.symbol)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(.secondarySystemBackground))
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(module.title)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Experience settings")
                        .font(.headline)

                    Toggle("Enable audio cues", isOn: $setupViewModel.soundEffectsEnabled)
                    Toggle("Enable celebration effects", isOn: $setupViewModel.celebrationEffectsEnabled)

                    Stepper(value: $setupViewModel.dailyPracticeGoal, in: 1...7) {
                        Text("Daily practice goal: \(setupViewModel.dailyPracticeGoal) skills")
                    }
                }

                HStack(spacing: 10) {
                    Button("Back") {
                        onBack()
                    }
                    .buttonStyle(.bordered)

                    Button {
                        rootViewModel.completeOnboarding(profile: setupViewModel.buildProfile())
                        onFinished()
                    } label: {
                        Text("Save and Start Student Mode")
                            .frame(maxWidth: .infinity, minHeight: 52)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!setupViewModel.canFinishSetup)
                }
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Parent Setup")
    }
}
