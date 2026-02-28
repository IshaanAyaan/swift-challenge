import SwiftUI
import UIKit

struct ScenarioPlayerView: View {
    let scenario: Scenario
    @ObservedObject var rootViewModel: RootViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss

    @StateObject private var playerVM: ScenarioPlayerViewModel
    @State private var celebratePulse = false

    init(scenario: Scenario, rootViewModel: RootViewModel) {
        self.scenario = scenario
        self.rootViewModel = rootViewModel
        let baselineMood = PipMood.fromLearningProgress(completedScenarios: rootViewModel.progress.completedScenarioIDs.count)
        _playerVM = StateObject(wrappedValue: ScenarioPlayerViewModel(scenario: scenario, baselineMood: baselineMood))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(scenario.title)
                    .font(.title2.weight(.bold))

                ProgressView(value: stepProgress)
                Text(playerVM.progressText)
                    .font(.headline)
                    .foregroundStyle(.secondary)

                ScenarioIllustrationView(key: scenario.illustrationKey, reduceMotion: reduceMotion)
                    .frame(height: 190)

                if !playerVM.showPracticePhrase {
                    pipMoodCard

                    Text(playerVM.currentStep.prompt)
                        .font(.headline)

                    ForEach(playerVM.displayedChoices) { choice in
                        ChoiceRow(
                            choice: choice,
                            selectedID: playerVM.selectedChoiceID,
                            correctID: playerVM.currentStep.correctChoiceID,
                            showFeedback: playerVM.wasCorrect != nil
                        ) {
                            handleChoice(choice.id)
                        }
                    }

                    if let wasCorrect = playerVM.wasCorrect {
                        feedbackBanner(wasCorrect: wasCorrect)

                        if wasCorrect {
                            Button {
                                handleNextStep()
                            } label: {
                                Label("Next", systemImage: "arrow.right.circle.fill")
                                    .frame(maxWidth: .infinity, minHeight: 52)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } else {
                    practicePhraseView
                }
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Practice")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var stepProgress: Double {
        guard scenario.steps.count > 0 else { return 0 }
        return Double(playerVM.currentStepIndex + (playerVM.showPracticePhrase ? 1 : 0)) / Double(scenario.steps.count)
    }

    private func handleChoice(_ choiceID: String) {
        playerVM.submit(choiceID: choiceID)
        let correct = choiceID == playerVM.currentStep.correctChoiceID
        play(correct ? .success : .retry)

        if correct {
            lightHaptic()
            if rootViewModel.profile.celebrationEffectsEnabled {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.55)) {
                    celebratePulse.toggle()
                }
            }
        }
    }

    private func handleNextStep() {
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
            play(.reward)
        } else {
            play(.transition)
        }
    }

    private func play(_ cue: AppSoundCue) {
        AppServices.shared.audioCueService.play(cue, enabled: rootViewModel.profile.soundEffectsEnabled)
    }

    private func lightHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    private var pipMoodCard: some View {
        HStack(spacing: 12) {
            PipAvatarView(
                mood: playerVM.currentMood,
                size: 70,
                reduceMotion: reduceMotion
            )
            VStack(alignment: .leading, spacing: 4) {
                Text("Pip's mood")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(playerVM.currentMood.statusText)
                    .font(.subheadline.weight(.semibold))
            }
            Spacer()
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }

    @ViewBuilder
    private func feedbackBanner(wasCorrect: Bool) -> some View {
        if wasCorrect {
            Text(playerVM.currentStep.successReason)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.green)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.green.opacity(0.12))
                )
                .scaleEffect(rootViewModel.profile.celebrationEffectsEnabled && celebratePulse ? 1.03 : 1)
                .modifier(CorrectSparkleEffect(enabled: !reduceMotion && rootViewModel.profile.celebrationEffectsEnabled))
        } else {
            Text(playerVM.currentStep.hint)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.orange.opacity(0.12))
                )
                .modifier(WobbleEffect(enabled: !reduceMotion))
        }
    }

    private var practicePhraseView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Practice Phrase", systemImage: "quote.bubble")
                .font(.headline)

            Text("\"\(scenario.practicePhrase)\"")
                .font(.title3.weight(.semibold))

            Text("Say it out loud together.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(scenario.closureText)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.blue)

            Button {
                dismiss()
            } label: {
                Label("Finish Scenario", systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

struct ScenarioIllustrationView: View {
    let key: String
    let reduceMotion: Bool

    @State private var pulse = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.12), Color.teal.opacity(0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: pulse ? 190 : 120, height: pulse ? 190 : 120)
                .blur(radius: 2)
                .animation(reduceMotion ? .none : .easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulse)

            switch key {
            case "car":
                overlayImage(name: "car_overlay", fallbackSymbol: "car.fill")
            case "shelter":
                overlayImage(name: "shelter_overlay", fallbackSymbol: "house.fill")
            case "codeword":
                overlayImage(name: "codeword_overlay", fallbackSymbol: "key.fill")
            case "store":
                overlayImage(name: "store_overlay", fallbackSymbol: "building.2.fill")
            case "earthquake":
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 58))
                    .foregroundStyle(.orange)
            default:
                Image(systemName: "person.3.fill")
                    .font(.system(size: 58))
                    .foregroundStyle(.blue)
            }
        }
        .onAppear { pulse = true }
    }

    @ViewBuilder
    private func overlayImage(name: String, fallbackSymbol: String) -> some View {
        if let uiImage = UIImage(named: name, in: .main, with: nil) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .padding(18)
        } else {
            Image(systemName: fallbackSymbol)
                .font(.system(size: 58))
                .foregroundStyle(.teal)
        }
    }
}

struct ChoiceRow: View {
    let choice: ScenarioChoice
    let selectedID: String?
    let correctID: String
    let showFeedback: Bool
    let action: () -> Void

    private var isSelected: Bool {
        selectedID == choice.id
    }

    private var isCorrect: Bool {
        choice.id == correctID
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: choice.icon)
                Text(choice.title)
                Spacer()
                if showFeedback && isSelected {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(isCorrect ? .green : .orange)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(showFeedback && selectedID == correctID)
        .accessibilityLabel(choice.title)
    }

    private var backgroundColor: Color {
        guard showFeedback, isSelected else { return Color(.secondarySystemBackground) }
        return isCorrect ? Color.green.opacity(0.15) : Color.orange.opacity(0.15)
    }

    private var borderColor: Color {
        guard showFeedback, isSelected else { return Color.clear }
        return isCorrect ? Color.green : Color.orange
    }
}

private struct CorrectSparkleEffect: ViewModifier {
    let enabled: Bool
    @State private var pulse = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topTrailing) {
                if enabled {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.yellow)
                        .scaleEffect(pulse ? 1.25 : 0.8)
                        .opacity(pulse ? 0.1 : 0.9)
                        .padding(6)
                        .onAppear {
                            withAnimation(.easeOut(duration: 0.8).repeatForever(autoreverses: true)) {
                                pulse = true
                            }
                        }
                }
            }
    }
}

private struct WobbleEffect: ViewModifier {
    let enabled: Bool
    @State private var angle: Double = 0

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(enabled ? angle : 0))
            .onAppear {
                guard enabled else { return }
                withAnimation(.easeInOut(duration: 0.08).repeatCount(3, autoreverses: true)) {
                    angle = 2.5
                }
            }
    }
}
