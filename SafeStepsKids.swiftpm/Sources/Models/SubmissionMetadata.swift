import Foundation

enum SubmissionMetadata {
    // Update these fields with your exact details before final upload.
    static let creatorName = "Ishaan"
    static let creatorRole = "Student Developer"
    static let schoolOrProgram = "[Add your school/program]"
    static let region = "United States"

    static let individualWorkStatement = "SafeSteps Kids was created as an individual project by \(creatorName)."

    static let aiToolsDisclosure = "AI tools were used for coding assistance, structure suggestions, and draft writing support. All final decisions, implementation, testing, and content review were completed by \(creatorName)."

    static let motivation = "I built SafeSteps Kids to help children practice calm safety habits in a way that feels supportive rather than scary. The app is designed to help families repeat small safety skills together and build confidence over time."

    static let coreDisclaimer = "This app is a practice tool for families. Follow your school's and local officials' instructions during real events."

    static let licenseNotes = "No third-party assets used."

    static let challengeComplianceSummary = [
        "Fully offline app (no network required).",
        "No sign-in or authentication required.",
        "No analytics or tracking code included.",
        "English-only user-facing content.",
        "Submission is an App Playground (.swiftpm) under size limits."
    ]
}
