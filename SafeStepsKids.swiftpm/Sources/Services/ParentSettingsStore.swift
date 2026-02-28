import Foundation

final class ParentSettingsStore {
    private let defaults: UserDefaults
    private let key = "safesteps.childProfile"
    private let onboardedKey = "safesteps.didOnboard"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadProfile() -> ChildProfile {
        guard
            let data = defaults.data(forKey: key),
            let profile = try? JSONDecoder().decode(ChildProfile.self, from: data)
        else {
            return .default
        }

        return profile
    }

    func saveProfile(_ profile: ChildProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        defaults.set(data, forKey: key)
    }

    func setOnboarded(_ onboarded: Bool) {
        defaults.set(onboarded, forKey: onboardedKey)
    }

    func isOnboarded() -> Bool {
        defaults.bool(forKey: onboardedKey)
    }
}
