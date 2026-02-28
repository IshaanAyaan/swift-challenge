# SafeSteps Kids

SafeSteps Kids is an offline, parent-guided safety practice app for children ages 5–12. It teaches calm, repeatable habits through short interactive scenarios, practice phrases, and positive reinforcement.

## Run Instructions
- Open `SafeStepsKids.swiftpm` in Swift Playgrounds 4.6 or Xcode 26+.
- Run the app on iPad/iPhone simulator or device.
- Start from the intro screen: `I'm the Parent` for setup, then hand to student mode.

## Quick Demo (Under 3 Minutes)
The built-in judge path is:
1. Tornado safe-place scenario.
2. Earthquake “Drop, Cover, Hold On.”
3. Tricky ride-offer boundary scenario.
4. Completion summary with badges and reward points.

## Offline Guarantee
- No network APIs are used for app logic.
- No remote content, no web views, no sign-in flows.
- All scenarios and assets are local resources.
- App works in airplane mode.

## Architecture Snapshot
- SwiftUI + NavigationStack.
- MVVM-style structure (`Models`, `Services`, `ViewModels`, `Views`).
- Local JSON scenario repository (`Resources/Scenarios/scenarios_v1.json`).
- Local persistence with `UserDefaults` for parent settings and progress.
- Local PDF generation for Family Safety Card export.

## Accessibility Support
- Dynamic Type-compatible text styles.
- VoiceOver labels/hints on primary controls.
- Reduce Motion respect in animated surfaces.
- Large tap targets on choice/action buttons.

## Compliance Self-Check
- No network APIs or remote assets.
- No sign-in/authentication required.
- No analytics or tracking included.
- English-only user-facing content.
- Local resources only.
- App Playground `.swiftpm` format.
- Size strategy: procedural SwiftUI visuals + lightweight local assets.
- Core disclaimer included in onboarding, parent views, and credits.

## Credits and Disclosure
- Individual-work statement, AI disclosure, and license notes are included in-app under `Credits & Disclosure`.
- Source-of-truth metadata lives in:
  - `Sources/Models/SubmissionMetadata.swift`

## License Notes
No third-party assets used.
