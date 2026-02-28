import Foundation

@MainActor
final class ProgressViewModel: ObservableObject {
    @Published private(set) var state: ProgressState

    private let repository: ScenarioRepository
    private let store: ProgressStore

    init(state: ProgressState, repository: ScenarioRepository, store: ProgressStore) {
        self.state = state
        self.repository = repository
        self.store = store
    }

    func completeScenario(_ scenario: Scenario) {
        let inserted = state.completedScenarioIDs.insert(scenario.id).inserted

        let today = Calendar.current.startOfDay(for: Date())
        if let last = state.lastPracticeDate {
            let lastDay = Calendar.current.startOfDay(for: last)
            if lastDay == today {
                state.dailySkillCount += 1
            } else if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today), lastDay == yesterday {
                state.streakDays += 1
                state.dailySkillCount = 1
            } else {
                state.streakDays = 1
                state.dailySkillCount = 1
            }
        } else {
            state.streakDays = 1
            state.dailySkillCount = 1
        }

        state.lastPracticeDate = Date()
        addRewardPoints(inserted ? 12 : 4)

        updateBadges()
        updateRewards()
        store.save(state)
    }

    func incrementCalmModeSession() {
        state.calmModeSessions += 1
        addRewardPoints(6)
        if state.calmModeSessions >= 1 {
            state.earnedBadges.insert(.calmCaptain)
        }
        updateRewards()
        store.save(state)
    }

    func markQuickDemoCompleted() {
        state.quickDemoCompletions += 1
        addRewardPoints(18)
        updateRewards()
        store.save(state)
    }

    private func updateBadges() {
        let all = repository.scenarios(for: .fiveToSeven, modules: Set(ModuleID.allCases)) +
            repository.scenarios(for: .eightToTen, modules: Set(ModuleID.allCases)) +
            repository.scenarios(for: .elevenToTwelve, modules: Set(ModuleID.allCases))

        let unique = Dictionary(grouping: all, by: { $0.id }).compactMap { $0.value.first }

        let weatherIDs = unique.filter { $0.module == .weatherDrills }.map(\.id)
        let trickyIDs = unique.filter { $0.module == .trickyPeople }.map(\.id)
        let lostIDs = unique.filter { $0.module == .lostInPublic }.map(\.id)

        if Set(weatherIDs).isSubset(of: state.completedScenarioIDs) {
            state.earnedBadges.insert(.tornadoReady)
        }
        if Set(trickyIDs).isSubset(of: state.completedScenarioIDs) {
            state.earnedBadges.insert(.askFirstPro)
        }
        if Set(lostIDs).isSubset(of: state.completedScenarioIDs) {
            state.earnedBadges.insert(.safeHelperFinder)
        }
    }

    private func addRewardPoints(_ value: Int) {
        state.rewardPoints += max(value, 0)
    }

    private func updateRewards() {
        for reward in RewardID.allCases where state.rewardPoints >= reward.unlockPoints {
            state.unlockedRewards.insert(reward)
        }
    }
}
