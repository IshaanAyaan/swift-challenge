# SafeSteps Kids — README Review Draft

This draft is for your review before final packaging. After your edits, approved content will be mirrored into the root `README.md` and then included in the final submission zip.

## Project Summary
SafeSteps Kids is an offline, parent-guided, kid-friendly practice app that helps children build calm safety habits through short interactive stories and repeatable routines.

## Creator Details (Review This Section)
- Creator Name: **Ishaan Ranjan**
- Role: **Student Developer**
- School/Program: **BASIS Peoria**
- Region: **United States**

## Core User Flow
1. Intro asks: Student or Parent.
2. Parent sets child profile, modules, safe adults, and parent password.
3. Student mode presents quick demo, module scenarios, calm mode, and rewards.
4. Parent dashboard supports updates and local PDF family card export.

## Key Features
- 12 local scenarios across 4 modules.
- Quick demo path designed for under 3 minutes.
- Randomized answer order per step.
- Pip mood feedback: sad on incorrect, happy on correct, happier baseline over progress.
- Progress tracking: streak, daily goals, badges, reward points, unlockables.
- Calm mode breathing cycle.
- Credits & Disclosure screen with individual-work + AI disclosure + license notes.

## Technical Highlights
- SwiftUI + NavigationStack.
- MVVM-ish layering.
- Offline local JSON scenario repository.
- Local persistence via `UserDefaults`.
- Local PDF generation for parent handout.

## Accessibility and Safety
- Dynamic Type support.
- VoiceOver labels/hints on major interactions.
- Reduced-motion friendly behavior.
- Calm, trauma-informed language and visuals.

## Compliance Checklist (Draft)
- [x] Offline-only functionality.
- [x] No sign-in or authentication requirement.
- [x] No analytics/tracking SDK.
- [x] English-only content.
- [x] App Playground `.swiftpm` format.
- [x] Local-only resources, no remote assets.
- [x] In-app credits + AI disclosure + license notes.

