# SafeSteps Kids — Essay Draft (Balanced)

I created SafeSteps Kids to make safety practice feel calm, clear, and repeatable for children and families. Many kids only hear safety topics in stressful moments. I wanted to build a tool that helps them practice habits in a gentle way before high-pressure situations ever happen.

The app is designed around short interactive scenarios instead of long lessons. A parent sets up the child profile first, including age band, enabled modules, safe adults, and a parent password gate. Then the student enters kid mode and practices small decision steps with immediate feedback and practice phrases. The app also includes a quick demo path under three minutes so judges and families can understand the value quickly.

I focused on skills that transfer across everyday safety contexts: weather drills, school drill readiness, boundary-setting in tricky situations, and finding trusted help in public places. The tone is intentionally non-scary and trauma-informed. The goal is not fear. The goal is confidence, repetition, and communication.

From a technical perspective, I built SafeSteps Kids as an offline SwiftUI App Playground with local resources and no network dependence. Scenario content is JSON-driven and validated on load. Progress and parent settings persist locally, and I added local PDF export for a family safety card. This approach keeps the app reliable for offline judging and aligned with challenge constraints.

I also prioritized accessibility and usability. The app supports Dynamic Type, includes VoiceOver labels on key actions, respects Reduce Motion, and uses large tap targets for children. Interaction feedback is immediate through visuals, haptics, and optional audio cues.

One challenge was balancing delight with clarity. I wanted the experience to feel encouraging and fun without overwhelming the child. I addressed this by keeping scenarios short, using clear one-sentence feedback, and making rewards motivational but not distracting.

AI tools were used to assist with coding support, structural iteration, and draft writing. I made all final product decisions, implemented and validated the code, and reviewed every feature and piece of copy myself.

This project reflects how I think about software: practical, human-centered, and responsible. If I continue this work, I want to expand age-adaptive content, add more parent discussion prompts, and improve educator-facing guidance while keeping the app private, offline-capable, and child-safe.
