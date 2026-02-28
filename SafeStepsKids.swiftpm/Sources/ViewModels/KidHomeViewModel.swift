import Foundation

@MainActor
final class KidHomeViewModel: ObservableObject {
    @Published private(set) var scenariosByModule: [ModuleID: [Scenario]] = [:]
    @Published private(set) var quickDemoScenarios: [Scenario] = []

    let profile: ChildProfile

    private let repository: ScenarioRepository
    private(set) var availableScenarioIDs: Set<String> = []

    init(profile: ChildProfile, repository: ScenarioRepository) {
        self.profile = profile
        self.repository = repository
        load()
    }

    var validationError: String? {
        repository.validationError
    }

    private func load() {
        let all = repository.scenarios(for: profile.ageBand, modules: profile.modulesEnabled)
        availableScenarioIDs = Set(all.map(\.id))
        scenariosByModule = Dictionary(grouping: all, by: { $0.module })

        let preferredQuickIDs = [
            "weather-tornado-safe-place",
            "weather-earthquake-drop-cover-hold",
            "tricky-ride-offer"
        ]

        quickDemoScenarios = preferredQuickIDs.compactMap { id in
            all.first(where: { $0.id == id })
        }
    }

    func scenarios(for module: ModuleID) -> [Scenario] {
        scenariosByModule[module] ?? []
    }

    func moduleProgress(for module: ModuleID, progress: ProgressState) -> (completed: Int, total: Int) {
        let scenarios = scenarios(for: module)
        let ids = Set(scenarios.map(\.id))
        let completed = progress.completedScenarioIDs.intersection(ids).count
        return (completed, ids.count)
    }

    var totalScenarioCount: Int {
        availableScenarioIDs.count
    }

    func completedCount(progress: ProgressState) -> Int {
        progress.completedScenarioIDs.intersection(availableScenarioIDs).count
    }

    func completionFraction(progress: ProgressState) -> Double {
        guard totalScenarioCount > 0 else { return 0 }
        return Double(completedCount(progress: progress)) / Double(totalScenarioCount)
    }

    func dailyGoalFraction(progress: ProgressState) -> Double {
        guard profile.dailyPracticeGoal > 0 else { return 0 }
        return min(Double(progress.dailySkillCount) / Double(profile.dailyPracticeGoal), 1.0)
    }
}
