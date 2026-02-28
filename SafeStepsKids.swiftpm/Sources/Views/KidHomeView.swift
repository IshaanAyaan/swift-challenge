import SwiftUI

struct KidHomeView: View {
    @ObservedObject var rootViewModel: RootViewModel
    let onSwitchUser: () -> Void
    let onOpenParent: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var homeViewModel: KidHomeViewModel

    init(rootViewModel: RootViewModel, onSwitchUser: @escaping () -> Void = {}, onOpenParent: @escaping () -> Void) {
        self.rootViewModel = rootViewModel
        self.onSwitchUser = onSwitchUser
        self.onOpenParent = onOpenParent
        _homeViewModel = StateObject(
            wrappedValue: KidHomeViewModel(
                profile: rootViewModel.profile,
                repository: AppServices.shared.scenarioRepository
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                titleSection

                if let error = homeViewModel.validationError {
                    ValidationFallbackView(message: error)
                }

                progressCard
                mascotCard

                if !homeViewModel.quickDemoScenarios.isEmpty {
                    NavigationLink {
                        QuickDemoFlowView(
                            scenarios: homeViewModel.quickDemoScenarios,
                            rootViewModel: rootViewModel
                        )
                    } label: {
                        HeroActionCard(
                            title: "Quick Demo",
                            subtitle: "3 fast scenarios with rewards",
                            badge: "< 3 min",
                            symbol: "bolt.fill",
                            tintA: .orange,
                            tintB: .yellow
                        )
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(TapGesture().onEnded { play(.tap) })
                }

                ForEach(ModuleID.allCases) { module in
                    let scenarios = homeViewModel.scenarios(for: module)
                    if !scenarios.isEmpty {
                        let stats = homeViewModel.moduleProgress(for: module, progress: rootViewModel.progress)
                        NavigationLink {
                            ScenarioListView(
                                module: module,
                                scenarios: scenarios,
                                rootViewModel: rootViewModel
                            )
                        } label: {
                            HomeActionCard(
                                title: module.title,
                                subtitle: "\(stats.completed) of \(stats.total) completed",
                                symbol: module.symbol,
                                tint: .teal,
                                progress: stats.total == 0 ? 0 : Double(stats.completed) / Double(stats.total)
                            )
                        }
                        .buttonStyle(.plain)
                        .simultaneousGesture(TapGesture().onEnded { play(.tap) })
                    }
                }

                NavigationLink {
                    CalmModeView(rootViewModel: rootViewModel)
                } label: {
                    HomeActionCard(
                        title: "Calm Mode",
                        subtitle: "Take a 10-20 second breathing pause",
                        symbol: "wind",
                        tint: .blue,
                        progress: rootViewModel.progress.calmModeSessions > 0 ? 1 : 0
                    )
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded { play(.tap) })

                NavigationLink {
                    BadgeProgressView(rootViewModel: rootViewModel)
                } label: {
                    HomeActionCard(
                        title: "My Badges & Rewards",
                        subtitle: "\(rootViewModel.progress.earnedBadges.count) badges, \(rootViewModel.progress.rewardPoints) points",
                        symbol: "star.fill",
                        tint: .purple,
                        progress: rewardProgress
                    )
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded { play(.tap) })

                NavigationLink {
                    HowItWorksView()
                } label: {
                    HomeActionCard(
                        title: "How It Works",
                        subtitle: "A quick guide for families and judges",
                        symbol: "book.pages.fill",
                        tint: .indigo,
                        progress: 1
                    )
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded { play(.tap) })

                NavigationLink {
                    CreditsView()
                } label: {
                    HomeActionCard(
                        title: "Credits & Disclosure",
                        subtitle: "Creator, AI disclosure, and license notes",
                        symbol: "person.text.rectangle.fill",
                        tint: .mint,
                        progress: 1
                    )
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded { play(.tap) })
            }
            .padding(20)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(KidModeBackdrop(reduceMotion: reduceMotion).ignoresSafeArea())
        .navigationTitle("SafeSteps Kids")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Switch User") {
                    play(.transition)
                    onSwitchUser()
                }
                .accessibilityLabel("Switch to intro screen")

                Button("Parent") {
                    play(.tap)
                    onOpenParent()
                }
                .accessibilityLabel("Open parent dashboard")
            }
        }
    }

    private var completionPercent: Int {
        Int((homeViewModel.completionFraction(progress: rootViewModel.progress) * 100).rounded())
    }

    private var rewardProgress: Double {
        let maxTarget = RewardID.allCases.map(\.unlockPoints).max() ?? 1
        return min(Double(rootViewModel.progress.rewardPoints) / Double(maxTarget), 1)
    }

    private var homeMood: PipMood {
        PipMood.fromLearningProgress(completedScenarios: rootViewModel.progress.completedScenarioIDs.count)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Hi, \(rootViewModel.profile.nickname)!")
                .font(.largeTitle.weight(.bold))
                .accessibilityAddTraits(.isHeader)

            Text("Practice staying safe with calm stories and unlock fun rewards.")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Today's Mission")
                .font(.headline)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Overall Progress")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ProgressView(value: homeViewModel.completionFraction(progress: rootViewModel.progress))
                    Text("\(completionPercent)% complete")
                        .font(.caption.weight(.semibold))
                }

                Spacer(minLength: 18)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Goal")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ProgressView(value: homeViewModel.dailyGoalFraction(progress: rootViewModel.progress))
                    Text("\(rootViewModel.progress.dailySkillCount) / \(rootViewModel.profile.dailyPracticeGoal) skills")
                        .font(.caption.weight(.semibold))
                }
            }

            HStack {
                Label("\(rootViewModel.progress.rewardPoints) reward points", systemImage: "sparkles")
                Spacer()
                Label("\(rootViewModel.progress.unlockedRewards.count) unlocked", systemImage: "gift.fill")
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground).opacity(0.92))
        )
    }

    private var mascotCard: some View {
        HStack(spacing: 14) {
            PipAvatarView(mood: homeMood, size: 96, reduceMotion: reduceMotion)

            VStack(alignment: .leading, spacing: 6) {
                Text("Pip says")
                    .font(.headline)
                Text(messageForMood(homeMood))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.systemBackground).opacity(0.9))
        )
    }

    private func play(_ cue: AppSoundCue) {
        AppServices.shared.audioCueService.play(cue, enabled: rootViewModel.profile.soundEffectsEnabled)
    }

    private func messageForMood(_ mood: PipMood) -> String {
        switch mood {
        case .sad:
            return "\"Let's practice together. I'll feel better with each step.\""
        case .neutral:
            return "\"You're getting started. Keep going!\""
        case .happy:
            return "\"Great learning! I'm feeling happy today.\""
        case .excited:
            return "\"Wow! You're amazing. I'm super happy and proud of you.\""
        }
    }
}

private struct HeroActionCard: View {
    let title: String
    let subtitle: String
    let badge: String
    let symbol: String
    let tintA: Color
    let tintB: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.white)
                .padding(10)
                .background(Circle().fill(Color.white.opacity(0.22)))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.92))
            }

            Spacer()

            Text(badge)
                .font(.caption.weight(.bold))
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(Capsule().fill(Color.white.opacity(0.24)))
                .foregroundStyle(.white)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(colors: [tintA, tintB], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
        )
    }
}

private struct HomeActionCard: View {
    let title: String
    let subtitle: String
    let symbol: String
    let tint: Color
    let progress: Double

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ProgressView(value: min(max(progress, 0), 1))
            }

            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.systemBackground).opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(tint.opacity(0.25), lineWidth: 1)
        )
    }
}

private struct KidModeBackdrop: View {
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.97, green: 0.98, blue: 1.0), Color(red: 0.88, green: 0.95, blue: 0.99)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ForEach(0..<5, id: \.self) { idx in
                BackdropBlob(index: idx, reduceMotion: reduceMotion)
            }
        }
    }
}

private struct BackdropBlob: View {
    let index: Int
    let reduceMotion: Bool

    @State private var drift = false

    var body: some View {
        Circle()
            .fill(index.isMultiple(of: 2) ? Color.blue.opacity(0.12) : Color.teal.opacity(0.10))
            .frame(width: CGFloat(140 + index * 24), height: CGFloat(140 + index * 24))
            .offset(x: CGFloat(index * 90 - 170), y: drift ? -50 : 50)
            .blur(radius: 8)
            .animation(
                reduceMotion ? .none : .easeInOut(duration: Double(2.3 + Double(index) * 0.45)).repeatForever(autoreverses: true),
                value: drift
            )
            .onAppear { drift = true }
    }
}
