import Foundation
import UIKit

final class PDFCardBuilder {
    func buildFamilyCard(profile: ChildProfile, progress: ProgressState) -> URL? {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("SafeStepsFamilyCard-\(UUID().uuidString).pdf")

        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        do {
            try renderer.writePDF(to: fileURL) { context in
                context.beginPage()

                let titleAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 24)
                ]
                let bodyAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14)
                ]

                let lines = [
                    "SafeSteps Kids - Family Safety Card",
                    "",
                    "Child nickname: \(profile.nickname)",
                    "Age band: \(profile.ageBand.displayName)",
                    "Enabled modules: \(profile.modulesEnabled.map { $0.title }.sorted().joined(separator: ", "))",
                    "Family code word: \(profile.codeWord?.isEmpty == false ? profile.codeWord! : "Not set")",
                    "Audio cues: \(profile.soundEffectsEnabled ? "On" : "Off")",
                    "Celebration effects: \(profile.celebrationEffectsEnabled ? "On" : "Off")",
                    "Daily practice goal: \(profile.dailyPracticeGoal) skills",
                    "",
                    "Safe adults:",
                ]

                var y: CGFloat = 40
                for (index, line) in lines.enumerated() {
                    let attrs = index == 0 ? titleAttrs : bodyAttrs
                    line.draw(at: CGPoint(x: 40, y: y), withAttributes: attrs)
                    y += index == 0 ? 38 : 24
                }

                for adult in profile.safeAdults {
                    "- \(adult.name) (\(adult.role))".draw(at: CGPoint(x: 60, y: y), withAttributes: bodyAttrs)
                    y += 22
                }

                y += 20
                "Practice prompts:".draw(at: CGPoint(x: 40, y: y), withAttributes: bodyAttrs)
                y += 24

                let prompts = [
                    "- Who are your safe adults at school?",
                    "- If you're lost, what is the first thing you do?",
                    "- Where is our tornado safe spot at home?"
                ]

                for prompt in prompts {
                    prompt.draw(at: CGPoint(x: 60, y: y), withAttributes: bodyAttrs)
                    y += 22
                }

                y += 20
                "Earned badges: \(progress.earnedBadges.map { $0.title }.sorted().joined(separator: ", "))".draw(
                    at: CGPoint(x: 40, y: y),
                    withAttributes: bodyAttrs
                )

                y += 24
                "Reward points: \(progress.rewardPoints), unlocked rewards: \(progress.unlockedRewards.count)".draw(
                    at: CGPoint(x: 40, y: y),
                    withAttributes: bodyAttrs
                )

                y += 24
                "Disclaimer: \(SubmissionMetadata.coreDisclaimer)".draw(
                    in: CGRect(x: 40, y: y, width: 532, height: 120),
                    withAttributes: bodyAttrs
                )
            }
            return fileURL
        } catch {
            return nil
        }
    }
}
