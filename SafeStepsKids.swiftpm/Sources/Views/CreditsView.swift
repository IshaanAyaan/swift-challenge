import SwiftUI

struct CreditsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                Text("Credits & Disclosure")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                section(title: "Project Creator") {
                    Text(SubmissionMetadata.creatorName)
                        .font(.headline)
                    Text("\(SubmissionMetadata.creatorRole) • \(SubmissionMetadata.schoolOrProgram)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Region: \(SubmissionMetadata.region)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                section(title: "Individual Work Statement") {
                    Text(SubmissionMetadata.individualWorkStatement)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                section(title: "AI Tools Disclosure") {
                    Text(SubmissionMetadata.aiToolsDisclosure)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                section(title: "License Notes") {
                    Text(SubmissionMetadata.licenseNotes)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                section(title: "Challenge Compliance Summary") {
                    ForEach(SubmissionMetadata.challengeComplianceSummary, id: \.self) { item in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                            Text(item)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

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
        .navigationTitle("Credits")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
