import Foundation

@MainActor
final class ParentDashboardViewModel: ObservableObject {
    @Published var profile: ChildProfile
    @Published var progress: ProgressState

    private let services: AppServices

    init(profile: ChildProfile, progress: ProgressState, services: AppServices) {
        self.profile = profile
        self.progress = progress
        self.services = services
    }

    func saveProfile() {
        let trimmed = profile.parentPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.parentPassword = trimmed.count >= 4 ? trimmed : "1234"
        profile.dailyPracticeGoal = min(max(profile.dailyPracticeGoal, 1), 7)
        profile.safeAdults = profile.safeAdults.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        if profile.safeAdults.isEmpty {
            profile.safeAdults = [SafeAdult(name: "Parent", role: "Home")]
        }
        services.parentSettingsStore.saveProfile(profile)
    }

    func exportPDF() -> URL? {
        services.pdfCardBuilder.buildFamilyCard(profile: profile, progress: progress)
    }
}
