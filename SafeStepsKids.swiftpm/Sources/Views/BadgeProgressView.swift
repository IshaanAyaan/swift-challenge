import SwiftUI

struct BadgeProgressView: View {
    @ObservedObject var rootViewModel: RootViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("My Badges & Rewards")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Streak: \(rootViewModel.progress.streakDays) day(s)")
                        .font(.headline)
                    Text("You practiced \(rootViewModel.progress.dailySkillCount) skill(s) today")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Quick demos completed: \(rootViewModel.progress.quickDemoCompletions)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ProgressView(value: rewardProgress)
                    Text("Reward points: \(rootViewModel.progress.rewardPoints)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )

                Text("Badges")
                    .font(.headline)
                ForEach(BadgeID.allCases) { badge in
                    let earned = rootViewModel.progress.earnedBadges.contains(badge)
                    HStack {
                        Image(systemName: earned ? "star.fill" : "star")
                            .foregroundStyle(earned ? .yellow : .gray)
                        Text(badge.title)
                            .font(.headline)
                        Spacer()
                        Text(earned ? "Earned" : "Locked")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
                }

                Text("Unlockable Rewards")
                    .font(.headline)
                ForEach(RewardID.allCases) { reward in
                    let unlocked = rootViewModel.progress.unlockedRewards.contains(reward)
                    let remaining = max(reward.unlockPoints - rootViewModel.progress.rewardPoints, 0)

                    HStack(spacing: 10) {
                        Image(systemName: reward.symbol)
                            .font(.title3)
                            .foregroundStyle(unlocked ? .green : .purple)
                            .frame(width: 36)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(reward.title)
                                .font(.headline)
                            Text(unlocked ? "Unlocked" : "\(remaining) points to unlock")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        if unlocked {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
                }
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("My Progress")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var rewardProgress: Double {
        let maxPoints = RewardID.allCases.map(\.unlockPoints).max() ?? 1
        return min(Double(rootViewModel.progress.rewardPoints) / Double(maxPoints), 1)
    }
}
