import Foundation

protocol ScenarioProviding {
    func scenarios(for ageBand: AgeBand, modules: Set<ModuleID>) -> [Scenario]
    var isValid: Bool { get }
    var validationError: String? { get }
}

final class ScenarioRepository: ScenarioProviding {
    private(set) var allScenarios: [Scenario] = []
    private(set) var isValid: Bool = false
    private(set) var validationError: String?

    init() {
        load()
    }

    func scenarios(for ageBand: AgeBand, modules: Set<ModuleID>) -> [Scenario] {
        guard isValid else { return [] }

        return allScenarios
            .filter { $0.ageBands.contains(ageBand) && modules.contains($0.module) }
            .sorted { $0.title < $1.title }
    }

    func scenario(withID id: String) -> Scenario? {
        allScenarios.first(where: { $0.id == id })
    }

    private func load() {
        guard let url = locateScenarioFile() else {
            isValid = false
            validationError = "Scenario file is missing. Expected scenarios_v1.json in app resources."
            return
        }

        guard let data = try? Data(contentsOf: url) else {
            isValid = false
            validationError = "Could not read scenario data from \(url.lastPathComponent)."
            return
        }

        guard let decoded = try? JSONDecoder().decode([Scenario].self, from: data) else {
            isValid = false
            validationError = "Scenario JSON decode failed."
            return
        }

        let validation = validate(decoded)
        if let validationError = validation {
            isValid = false
            self.validationError = validationError
            return
        }

        allScenarios = decoded
        isValid = true
        validationError = nil
    }

    private func locateScenarioFile() -> URL? {
        let bundle = Bundle.main
        let exactFilename = "scenarios_v1.json"

        let directCandidates: [URL?] = [
            bundle.url(forResource: "scenarios_v1", withExtension: "json", subdirectory: "Scenarios"),
            bundle.url(forResource: "scenarios_v1", withExtension: "json"),
            bundle.url(forResource: "scenarios_v1", withExtension: "json", subdirectory: "Resources"),
            bundle.url(forResource: "scenarios_v1", withExtension: "json", subdirectory: "Resources/Scenarios")
        ]

        if let url = directCandidates.compactMap({ $0 }).first {
            return url
        }

        if let urls = bundle.urls(forResourcesWithExtension: "json", subdirectory: nil),
           let match = urls.first(where: { $0.lastPathComponent == exactFilename }) {
            return match
        }

        if let urls = bundle.urls(forResourcesWithExtension: "json", subdirectory: "Scenarios"),
           let match = urls.first(where: { $0.lastPathComponent == exactFilename }) {
            return match
        }

        guard let resourceRoot = bundle.resourceURL else {
            return nil
        }

        let fileManager = FileManager.default
        guard let enumerator = fileManager.enumerator(at: resourceRoot, includingPropertiesForKeys: nil) else {
            return nil
        }

        for case let fileURL as URL in enumerator where fileURL.lastPathComponent == exactFilename {
            return fileURL
        }

        return nil
    }

    private func validate(_ scenarios: [Scenario]) -> String? {
        guard scenarios.count >= 12 else {
            return "Expected at least 12 scenarios."
        }

        for scenario in scenarios {
            guard (2...4).contains(scenario.steps.count) else {
                return "Scenario \(scenario.id) must have 2-4 steps."
            }

            for step in scenario.steps {
                guard step.choices.count == 3 else {
                    return "Scenario \(scenario.id), step \(step.id) must have exactly 3 choices."
                }
                guard step.choices.contains(where: { $0.id == step.correctChoiceID }) else {
                    return "Scenario \(scenario.id), step \(step.id) has invalid correctChoiceID."
                }
            }
        }

        return nil
    }
}
