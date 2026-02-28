import Foundation

@MainActor
final class RootViewModel: ObservableObject {
    @Published private(set) var profile: ChildProfile
    @Published private(set) var progress: ProgressState
    @Published private(set) var didCompleteOnboarding: Bool

    private let services: AppServices

    init(services: AppServices = .shared) {
        self.services = services
        self.profile = services.parentSettingsStore.loadProfile()
        self.progress = services.progressStore.load()
        self.didCompleteOnboarding = services.parentSettingsStore.isOnboarded()
    }

    func completeOnboarding(profile: ChildProfile) {
        self.profile = profile
        services.parentSettingsStore.saveProfile(profile)
        services.parentSettingsStore.setOnboarded(true)
        didCompleteOnboarding = true
    }

    func updateProfile(_ profile: ChildProfile) {
        self.profile = profile
        services.parentSettingsStore.saveProfile(profile)
    }

    func refreshProgress() {
        progress = services.progressStore.load()
    }

    func saveProgress(_ progress: ProgressState) {
        self.progress = progress
        services.progressStore.save(progress)
    }
}
