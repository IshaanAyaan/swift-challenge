import Foundation

@MainActor
final class ParentSetupViewModel: ObservableObject {
    @Published var nickname: String
    @Published var ageBand: AgeBand
    @Published var safeAdults: [SafeAdult]
    @Published var codeWord: String
    @Published var modulesEnabled: Set<ModuleID>
    @Published var parentPassword: String
    @Published var confirmParentPassword: String
    @Published var soundEffectsEnabled: Bool
    @Published var celebrationEffectsEnabled: Bool
    @Published var dailyPracticeGoal: Int

    init(existing: ChildProfile? = nil) {
        let profile = existing ?? .default
        nickname = profile.nickname
        ageBand = profile.ageBand
        safeAdults = profile.safeAdults
        codeWord = profile.codeWord ?? ""
        modulesEnabled = profile.modulesEnabled
        parentPassword = profile.parentPassword
        confirmParentPassword = profile.parentPassword
        soundEffectsEnabled = profile.soundEffectsEnabled
        celebrationEffectsEnabled = profile.celebrationEffectsEnabled
        dailyPracticeGoal = profile.dailyPracticeGoal
    }

    func addSafeAdult() {
        safeAdults.append(SafeAdult(name: "", role: ""))
    }

    func removeSafeAdult(id: UUID) {
        safeAdults.removeAll(where: { $0.id == id })
    }

    func toggleModule(_ module: ModuleID) {
        if modulesEnabled.contains(module) {
            modulesEnabled.remove(module)
        } else {
            modulesEnabled.insert(module)
        }
    }

    var canFinishSetup: Bool {
        let trimmed = parentPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.count >= 4 && trimmed == confirmParentPassword
    }

    var passwordValidationMessage: String? {
        let trimmed = parentPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count < 4 {
            return "Set a parent password with at least 4 characters."
        }
        if trimmed != confirmParentPassword {
            return "Password and confirmation do not match."
        }
        return nil
    }

    func buildProfile() -> ChildProfile {
        let filteredAdults = safeAdults.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        let trimmedPassword = parentPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalPassword = trimmedPassword.count >= 4 ? trimmedPassword : "1234"

        return ChildProfile(
            nickname: nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Friend" : nickname,
            ageBand: ageBand,
            safeAdults: filteredAdults.isEmpty ? [SafeAdult(name: "Parent", role: "Home")] : filteredAdults,
            codeWord: codeWord.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : codeWord,
            modulesEnabled: modulesEnabled.isEmpty ? Set(ModuleID.allCases) : modulesEnabled,
            parentPassword: finalPassword,
            soundEffectsEnabled: soundEffectsEnabled,
            celebrationEffectsEnabled: celebrationEffectsEnabled,
            dailyPracticeGoal: dailyPracticeGoal
        )
    }
}
