import Foundation

enum BadgeID: String, Codable, CaseIterable, Identifiable {
    case tornadoReady
    case askFirstPro
    case safeHelperFinder
    case calmCaptain

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tornadoReady: return "Tornado Ready"
        case .askFirstPro: return "Ask First Pro"
        case .safeHelperFinder: return "Safe Helper Finder"
        case .calmCaptain: return "Calm Captain"
        }
    }
}

enum RewardID: String, Codable, CaseIterable, Identifiable {
    case pipHat
    case rainbowTrail
    case heroCape
    case megaSparkles

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pipHat: return "Pip's Adventure Hat"
        case .rainbowTrail: return "Rainbow Trail"
        case .heroCape: return "Hero Cape"
        case .megaSparkles: return "Mega Sparkles"
        }
    }

    var symbol: String {
        switch self {
        case .pipHat: return "graduationcap.fill"
        case .rainbowTrail: return "sparkles"
        case .heroCape: return "flag.pattern.checkered"
        case .megaSparkles: return "star.circle.fill"
        }
    }

    var unlockPoints: Int {
        switch self {
        case .pipHat: return 20
        case .rainbowTrail: return 60
        case .heroCape: return 120
        case .megaSparkles: return 200
        }
    }
}

struct ProgressState: Codable {
    var completedScenarioIDs: Set<String>
    var earnedBadges: Set<BadgeID>
    var streakDays: Int
    var lastPracticeDate: Date?
    var dailySkillCount: Int
    var calmModeSessions: Int
    var rewardPoints: Int
    var unlockedRewards: Set<RewardID>
    var quickDemoCompletions: Int

    private enum CodingKeys: String, CodingKey {
        case completedScenarioIDs
        case earnedBadges
        case streakDays
        case lastPracticeDate
        case dailySkillCount
        case calmModeSessions
        case rewardPoints
        case unlockedRewards
        case quickDemoCompletions
    }

    init(
        completedScenarioIDs: Set<String>,
        earnedBadges: Set<BadgeID>,
        streakDays: Int,
        lastPracticeDate: Date?,
        dailySkillCount: Int,
        calmModeSessions: Int,
        rewardPoints: Int,
        unlockedRewards: Set<RewardID>,
        quickDemoCompletions: Int
    ) {
        self.completedScenarioIDs = completedScenarioIDs
        self.earnedBadges = earnedBadges
        self.streakDays = streakDays
        self.lastPracticeDate = lastPracticeDate
        self.dailySkillCount = dailySkillCount
        self.calmModeSessions = calmModeSessions
        self.rewardPoints = max(rewardPoints, 0)
        self.unlockedRewards = unlockedRewards
        self.quickDemoCompletions = max(quickDemoCompletions, 0)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        completedScenarioIDs = try container.decodeIfPresent(Set<String>.self, forKey: .completedScenarioIDs) ?? []
        earnedBadges = try container.decodeIfPresent(Set<BadgeID>.self, forKey: .earnedBadges) ?? []
        streakDays = try container.decodeIfPresent(Int.self, forKey: .streakDays) ?? 0
        lastPracticeDate = try container.decodeIfPresent(Date.self, forKey: .lastPracticeDate)
        dailySkillCount = try container.decodeIfPresent(Int.self, forKey: .dailySkillCount) ?? 0
        calmModeSessions = try container.decodeIfPresent(Int.self, forKey: .calmModeSessions) ?? 0
        rewardPoints = max(try container.decodeIfPresent(Int.self, forKey: .rewardPoints) ?? 0, 0)
        unlockedRewards = try container.decodeIfPresent(Set<RewardID>.self, forKey: .unlockedRewards) ?? []
        quickDemoCompletions = max(try container.decodeIfPresent(Int.self, forKey: .quickDemoCompletions) ?? 0, 0)
    }

    static let `default` = ProgressState(
        completedScenarioIDs: [],
        earnedBadges: [],
        streakDays: 0,
        lastPracticeDate: nil,
        dailySkillCount: 0,
        calmModeSessions: 0,
        rewardPoints: 0,
        unlockedRewards: [],
        quickDemoCompletions: 0
    )
}
