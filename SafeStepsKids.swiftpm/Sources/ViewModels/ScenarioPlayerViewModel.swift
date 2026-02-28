import Foundation

@MainActor
final class ScenarioPlayerViewModel: ObservableObject {
    @Published private(set) var currentStepIndex = 0
    @Published private(set) var selectedChoiceID: String?
    @Published private(set) var wasCorrect: Bool?
    @Published private(set) var showPracticePhrase = false
    @Published private(set) var currentMood: PipMood

    let scenario: Scenario
    private let baselineMood: PipMood
    private let shuffledChoicesByStepID: [String: [ScenarioChoice]]

    init(scenario: Scenario, baselineMood: PipMood = .neutral) {
        self.scenario = scenario
        self.baselineMood = baselineMood
        self.currentMood = baselineMood
        shuffledChoicesByStepID = Dictionary(
            uniqueKeysWithValues: scenario.steps.map { step in
                (step.id, step.choices.shuffled())
            }
        )
    }

    var currentStep: ScenarioStep {
        scenario.steps[currentStepIndex]
    }

    var displayedChoices: [ScenarioChoice] {
        shuffledChoicesByStepID[currentStep.id] ?? currentStep.choices
    }

    var progressText: String {
        "Step \(currentStepIndex + 1) of \(scenario.steps.count)"
    }

    func submit(choiceID: String) {
        selectedChoiceID = choiceID
        let correct = choiceID == currentStep.correctChoiceID
        wasCorrect = correct
        currentMood = correct ? baselineMood.successMood : .sad
    }

    @discardableResult
    func next() -> Bool {
        guard wasCorrect == true else { return false }

        if currentStepIndex + 1 < scenario.steps.count {
            currentStepIndex += 1
            selectedChoiceID = nil
            wasCorrect = nil
            currentMood = baselineMood == .sad ? .neutral : baselineMood
            return false
        }

        showPracticePhrase = true
        currentMood = baselineMood.successMood
        return true
    }
}
