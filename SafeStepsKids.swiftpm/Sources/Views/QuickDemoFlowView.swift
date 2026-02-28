import SwiftUI

struct QuickDemoFlowView: View {
    let scenarios: [Scenario]
    @ObservedObject var rootViewModel: RootViewModel

    @StateObject private var demoVM: QuickDemoViewModel
    @State private var recordedCompletion = false

    init(scenarios: [Scenario], rootViewModel: RootViewModel) {
        self.scenarios = scenarios
        self.rootViewModel = rootViewModel
        _demoVM = StateObject(wrappedValue: QuickDemoViewModel(scenarios: scenarios))
    }

    var body: some View {
        Group {
            if demoVM.finished {
                VStack(spacing: 14) {
                    Text("Quick Demo Complete")
                        .font(.largeTitle.weight(.bold))
                    Text("Time: \(format(demoVM.elapsed))")
                    Text("You unlocked points for finishing the full demo.")
                        .foregroundStyle(.secondary)

                    NavigationLink {
                        BadgeProgressView(rootViewModel: rootViewModel)
                    } label: {
                        Label("View Badges & Rewards", systemImage: "sparkles")
                            .frame(maxWidth: .infinity, minHeight: 52)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(20)
                .onAppear {
                    guard !recordedCompletion else { return }
                    recordedCompletion = true
                    let progressVM = ProgressViewModel(
                        state: rootViewModel.progress,
                        repository: AppServices.shared.scenarioRepository,
                        store: AppServices.shared.progressStore
                    )
                    progressVM.markQuickDemoCompleted()
                    rootViewModel.saveProgress(progressVM.state)
                    AppServices.shared.audioCueService.play(.reward, enabled: rootViewModel.profile.soundEffectsEnabled)
                }
            } else {
                QuickScenarioWrapper(
                    scenario: demoVM.currentScenario,
                    rootViewModel: rootViewModel
                ) {
                    demoVM.advance()
                }
            }
        }
        .navigationTitle("Quick Demo")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func format(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        let m = total / 60
        let s = total % 60
        return String(format: "%d:%02d", m, s)
    }
}

private struct QuickScenarioWrapper: View {
    let scenario: Scenario
    @ObservedObject var rootViewModel: RootViewModel
    let onComplete: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var playerVM: ScenarioPlayerViewModel

    init(scenario: Scenario, rootViewModel: RootViewModel, onComplete: @escaping () -> Void) {
        self.scenario = scenario
        self.rootViewModel = rootViewModel
        self.onComplete = onComplete
        let baselineMood = PipMood.fromLearningProgress(completedScenarios: rootViewModel.progress.completedScenarioIDs.count)
        _playerVM = StateObject(wrappedValue: ScenarioPlayerViewModel(scenario: scenario, baselineMood: baselineMood))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(scenario.title)
                    .font(.title3.weight(.bold))

                ProgressView(value: stepProgress)
                Text(playerVM.progressText)
                    .font(.headline)
                    .foregroundStyle(.secondary)

                ScenarioIllustrationView(key: scenario.illustrationKey, reduceMotion: reduceMotion)
                    .frame(height: 160)

                if !playerVM.showPracticePhrase {
                    HStack(spacing: 10) {
                        PipAvatarView(mood: playerVM.currentMood, size: 58, reduceMotion: reduceMotion)
                        Text(playerVM.currentMood.statusText)
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                    }
                    .padding(8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )

                    Text(playerVM.currentStep.prompt)
                        .font(.headline)

                    ForEach(playerVM.displayedChoices) { choice in
                        ChoiceRow(
                            choice: choice,
                            selectedID: playerVM.selectedChoiceID,
                            correctID: playerVM.currentStep.correctChoiceID,
                            showFeedback: playerVM.wasCorrect != nil
                        ) {
                            playerVM.submit(choiceID: choice.id)
                            let correct = choice.id == playerVM.currentStep.correctChoiceID
                            AppServices.shared.audioCueService.play(correct ? .success : .retry, enabled: rootViewModel.profile.soundEffectsEnabled)
                        }
                    }

                    if let correct = playerVM.wasCorrect {
                        Text(correct ? playerVM.currentStep.successReason : playerVM.currentStep.hint)
                            .font(.subheadline)
                            .foregroundStyle(correct ? .green : .orange)

                        if correct {
                            Button("Next") {
                                let finished = playerVM.next()
                                if finished {
                                    var progress = rootViewModel.progress
                                    let progressVM = ProgressViewModel(
                                        state: progress,
                                        repository: AppServices.shared.scenarioRepository,
                                        store: AppServices.shared.progressStore
                                    )
                                    progressVM.completeScenario(scenario)
                                    progress = progressVM.state
                                    rootViewModel.saveProgress(progress)
                                    AppServices.shared.audioCueService.play(.transition, enabled: rootViewModel.profile.soundEffectsEnabled)
                                    onComplete()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } else {
                    Text("\"\(scenario.practicePhrase)\"")
                        .font(.title3.weight(.semibold))
                    Text(scenario.closureText)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var stepProgress: Double {
        guard scenario.steps.count > 0 else { return 0 }
        return Double(playerVM.currentStepIndex + (playerVM.showPracticePhrase ? 1 : 0)) / Double(scenario.steps.count)
    }
}
