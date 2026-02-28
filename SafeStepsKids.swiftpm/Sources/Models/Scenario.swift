import Foundation

enum ToneTag: String, Codable {
    case calm
}

struct ScenarioChoice: Codable, Identifiable {
    let id: String
    let title: String
    let icon: String
}

struct ScenarioStep: Codable, Identifiable {
    let id: String
    let prompt: String
    let choices: [ScenarioChoice]
    let correctChoiceID: String
    let hint: String
    let successReason: String
}

struct Scenario: Codable, Identifiable {
    let id: String
    let module: ModuleID
    let ageBands: [AgeBand]
    let title: String
    let toneTag: ToneTag
    let steps: [ScenarioStep]
    let practicePhrase: String
    let closureText: String
    let illustrationKey: String
}
