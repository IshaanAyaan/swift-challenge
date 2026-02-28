import Foundation

@MainActor
final class QuickDemoViewModel: ObservableObject {
    @Published private(set) var scenarioIndex = 0
    @Published private(set) var finished = false

    private(set) var startedAt = Date()

    let scenarios: [Scenario]

    init(scenarios: [Scenario]) {
        self.scenarios = scenarios
    }

    var currentScenario: Scenario {
        scenarios[scenarioIndex]
    }

    var elapsed: TimeInterval {
        Date().timeIntervalSince(startedAt)
    }

    func advance() {
        if scenarioIndex + 1 < scenarios.count {
            scenarioIndex += 1
        } else {
            finished = true
        }
    }

    func restart() {
        scenarioIndex = 0
        finished = false
        startedAt = Date()
    }
}
