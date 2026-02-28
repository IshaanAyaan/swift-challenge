import Foundation

protocol ProgressPersisting {
    func load() -> ProgressState
    func save(_ state: ProgressState)
}

final class ProgressStore: ProgressPersisting {
    private let defaults: UserDefaults
    private let key = "safesteps.progress"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> ProgressState {
        guard
            let data = defaults.data(forKey: key),
            let state = try? JSONDecoder().decode(ProgressState.self, from: data)
        else {
            return .default
        }

        return state
    }

    func save(_ state: ProgressState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: key)
    }
}
