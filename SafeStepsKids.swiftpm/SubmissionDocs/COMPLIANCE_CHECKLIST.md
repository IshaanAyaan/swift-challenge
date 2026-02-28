# SafeSteps Kids — Pre-Zip Compliance Checklist

Date: 2026-02-27
Project: `SafeStepsKids.swiftpm`

## Challenge Format
- [x] App Playground format (`.swiftpm`).
- [x] SwiftUI app entrypoint present.
- [x] iOS target configured in `Package.swift`.

## Offline Requirements
- [x] No network APIs used in app code.
- [x] No web views (`WKWebView`) used.
- [x] No remote assets or external web content.
- [x] Local scenarios and assets bundled in `Resources/`.

## Privacy and Integrity
- [x] No sign-in/auth flows required.
- [x] No analytics/tracking SDKs.
- [x] No telemetry/fingerprinting logic.

## Content Rules
- [x] English-only UI/content.
- [x] In-app disclaimer present.
- [x] In-app Credits & AI disclosure screen present.
- [x] License notes present.

## UX/Judging Path
- [x] Intro flow: student/parent role selection.
- [x] Parent setup flow and password gate.
- [x] Quick demo path (3 scenarios) configured.
- [x] Results/progress and rewards visible in kid mode.

## Accessibility
- [x] Dynamic Type style usage.
- [x] VoiceOver labels/hints on key controls.
- [x] Reduce Motion checks in animated views.
- [x] Large tap targets on core actions.

## Build and Size
- [x] Local typecheck passes.
- [x] Project footprint well below 25 MB target.
- [ ] Final zip generated (deferred until README review approval).

## Remaining Before Final Zip
1. Confirm creator school/program field in `SubmissionMetadata.swift`.
2. Review and edit `SubmissionDocs/README_REVIEW_DRAFT.md`.
3. Approve essay text in `SubmissionDocs/ESSAY_DRAFT.md`.
4. Final toolchain run in Swift Playgrounds 4.6 or Xcode 26+.
5. Generate submission zip and verify final size.
