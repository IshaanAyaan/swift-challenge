import SwiftUI
import UIKit

struct CalmModeView: View {
    @ObservedObject var rootViewModel: RootViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var progress: CGFloat = 0
    @State private var phase: String = "Ready"

    var body: some View {
        VStack(spacing: 18) {
            Text("Calm Mode")
                .font(.largeTitle.weight(.bold))
                .accessibilityAddTraits(.isHeader)

            Text("Breathe in for 4, hold for 2, breathe out for 4.")
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            if reduceMotion {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .frame(maxWidth: 300)
                    .padding(.horizontal)
            } else {
                ZStack {
                    Circle()
                        .stroke(Color.blue.opacity(0.2), lineWidth: 10)
                        .frame(width: 210, height: 210)
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue.opacity(0.28), Color.teal.opacity(0.35)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 150 + progress * 80, height: 150 + progress * 80)
                        .overlay(Circle().stroke(Color.blue.opacity(0.35), lineWidth: 2))
                        .animation(.easeInOut(duration: 1.0), value: progress)
                }
            }

            Text(phase)
                .font(.title3.weight(.semibold))

            Button("Start 10-second cycle") {
                runCycle()
            }
            .buttonStyle(.borderedProminent)

            Text("Nice work. You're safe right now.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .navigationTitle("Calm Mode")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func runCycle() {
        let progressVM = ProgressViewModel(
            state: rootViewModel.progress,
            repository: AppServices.shared.scenarioRepository,
            store: AppServices.shared.progressStore
        )
        progressVM.incrementCalmModeSession()
        rootViewModel.saveProgress(progressVM.state)

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        phase = "Inhale"
        AppServices.shared.audioCueService.play(.transition, enabled: rootViewModel.profile.soundEffectsEnabled)
        withAnimation(.easeIn(duration: 4.0)) {
            progress = 0.4
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            phase = "Hold"
            withAnimation(.linear(duration: 2.0)) {
                progress = 0.6
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
            phase = "Exhale"
            withAnimation(.easeOut(duration: 4.0)) {
                progress = 1.0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
            phase = "Ready"
            progress = 0
            AppServices.shared.audioCueService.play(.success, enabled: rootViewModel.profile.soundEffectsEnabled)
        }
    }
}
