import SwiftUI

struct HowItWorksView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                Text("How SafeSteps Kids Works")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                infoCard(
                    title: "1) Parent Setup",
                    body: "A parent configures age band, enabled modules, safe adults, and a parent password before student mode starts."
                )

                infoCard(
                    title: "2) Student Practice",
                    body: "Children complete short scenario steps with three choices per step. They get immediate gentle feedback and practice phrases."
                )

                infoCard(
                    title: "3) Progress and Rewards",
                    body: "The app tracks completed scenarios, daily goals, streaks, badges, and unlockable rewards to motivate repeat practice."
                )

                infoCard(
                    title: "4) Quick Demo Path",
                    body: "Judges can complete a 3-scenario quick demo: tornado safe spot, earthquake drop-cover-hold on, and a tricky ride-offer boundary scenario."
                )

                infoCard(
                    title: "5) Privacy and Safety",
                    body: "All functionality is offline. The app has no sign-in, no analytics, and no tracking. Content is calm, trauma-informed, and age-appropriate."
                )

                Text(SubmissionMetadata.coreDisclaimer)
                    .font(.subheadline)
                    .foregroundStyle(.orange)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
            }
            .padding(AppTheme.horizontalPadding)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("How It Works")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoCard(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            Text(body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
