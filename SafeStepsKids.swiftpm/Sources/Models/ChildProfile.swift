import Foundation

struct SafeAdult: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var role: String

    init(id: UUID = UUID(), name: String, role: String) {
        self.id = id
        self.name = name
        self.role = role
    }
}

struct ChildProfile: Codable {
    var nickname: String
    var ageBand: AgeBand
    var safeAdults: [SafeAdult]
    var codeWord: String?
    var modulesEnabled: Set<ModuleID>
    var parentPassword: String
    var soundEffectsEnabled: Bool
    var celebrationEffectsEnabled: Bool
    var dailyPracticeGoal: Int

    private enum CodingKeys: String, CodingKey {
        case nickname
        case ageBand
        case safeAdults
        case codeWord
        case modulesEnabled
        case parentPassword
        case soundEffectsEnabled
        case celebrationEffectsEnabled
        case dailyPracticeGoal
    }

    init(
        nickname: String,
        ageBand: AgeBand,
        safeAdults: [SafeAdult],
        codeWord: String?,
        modulesEnabled: Set<ModuleID>,
        parentPassword: String,
        soundEffectsEnabled: Bool,
        celebrationEffectsEnabled: Bool,
        dailyPracticeGoal: Int
    ) {
        self.nickname = nickname
        self.ageBand = ageBand
        self.safeAdults = safeAdults
        self.codeWord = codeWord
        self.modulesEnabled = modulesEnabled
        self.parentPassword = parentPassword
        self.soundEffectsEnabled = soundEffectsEnabled
        self.celebrationEffectsEnabled = celebrationEffectsEnabled
        self.dailyPracticeGoal = min(max(dailyPracticeGoal, 1), 7)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        nickname = try container.decodeIfPresent(String.self, forKey: .nickname) ?? "Friend"
        ageBand = try container.decodeIfPresent(AgeBand.self, forKey: .ageBand) ?? .fiveToSeven
        safeAdults = try container.decodeIfPresent([SafeAdult].self, forKey: .safeAdults) ?? [SafeAdult(name: "Parent", role: "Home")]
        codeWord = try container.decodeIfPresent(String.self, forKey: .codeWord)
        modulesEnabled = try container.decodeIfPresent(Set<ModuleID>.self, forKey: .modulesEnabled) ?? Set(ModuleID.allCases)

        let decodedPassword = try container.decodeIfPresent(String.self, forKey: .parentPassword) ?? "1234"
        let trimmed = decodedPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        parentPassword = trimmed.count >= 4 ? trimmed : "1234"
        soundEffectsEnabled = try container.decodeIfPresent(Bool.self, forKey: .soundEffectsEnabled) ?? true
        celebrationEffectsEnabled = try container.decodeIfPresent(Bool.self, forKey: .celebrationEffectsEnabled) ?? true
        let decodedGoal = try container.decodeIfPresent(Int.self, forKey: .dailyPracticeGoal) ?? 3
        dailyPracticeGoal = min(max(decodedGoal, 1), 7)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(nickname, forKey: .nickname)
        try container.encode(ageBand, forKey: .ageBand)
        try container.encode(safeAdults, forKey: .safeAdults)
        try container.encodeIfPresent(codeWord, forKey: .codeWord)
        try container.encode(modulesEnabled, forKey: .modulesEnabled)
        try container.encode(parentPassword, forKey: .parentPassword)
        try container.encode(soundEffectsEnabled, forKey: .soundEffectsEnabled)
        try container.encode(celebrationEffectsEnabled, forKey: .celebrationEffectsEnabled)
        try container.encode(dailyPracticeGoal, forKey: .dailyPracticeGoal)
    }

    static let `default` = ChildProfile(
        nickname: "Friend",
        ageBand: .fiveToSeven,
        safeAdults: [SafeAdult(name: "Parent", role: "Home")],
        codeWord: nil,
        modulesEnabled: Set(ModuleID.allCases),
        parentPassword: "1234",
        soundEffectsEnabled: true,
        celebrationEffectsEnabled: true,
        dailyPracticeGoal: 3
    )
}
