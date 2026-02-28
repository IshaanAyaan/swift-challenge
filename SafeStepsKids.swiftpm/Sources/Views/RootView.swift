import SwiftUI

struct RootView: View {
    @StateObject private var viewModel: RootViewModel
    @State private var route: AppRoute = .intro
    @State private var showParentSetupPrompt = false

    init(services: AppServices = .shared) {
        _viewModel = StateObject(wrappedValue: RootViewModel(services: services))
    }

    var body: some View {
        NavigationStack {
            content
                .animation(.spring(response: 0.42, dampingFraction: 0.9), value: route)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch route {
        case .intro:
            IntroRoleSelectionView(
                onStudent: {
                    if viewModel.didCompleteOnboarding {
                        route = .student
                    } else {
                        showParentSetupPrompt = true
                    }
                },
                onParent: {
                    route = viewModel.didCompleteOnboarding ? .parentDashboard : .parentSetup
                }
            )
            .alert("Parent setup first", isPresented: $showParentSetupPrompt) {
                Button("Give it to the parent") {
                    route = .parentSetup
                }
                Button("Not now", role: .cancel) {}
            } message: {
                Text("A parent needs to set up your profile before student mode starts.")
            }
        case .parentSetup:
            ParentOnboardingView(
                rootViewModel: viewModel,
                onFinished: { route = .student },
                onBack: { route = .intro }
            )
        case .student:
            KidHomeContainerView(
                rootViewModel: viewModel,
                onSwitchUser: { route = .intro }
            )
        case .parentDashboard:
            ParentDashboardView(
                rootViewModel: viewModel,
                onDone: { route = .intro }
            )
        }
    }
}

private enum AppRoute {
    case intro
    case parentSetup
    case student
    case parentDashboard
}

private struct IntroRoleSelectionView: View {
    let onStudent: () -> Void
    let onParent: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var float = false

    var body: some View {
        ZStack {
            AnimatedBubbleBackdrop(reduceMotion: reduceMotion)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.orange.opacity(0.9), Color.yellow.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 110, height: 110)
                        .offset(y: float ? -5 : 5)
                        .animation(
                            reduceMotion ? .none : .easeInOut(duration: 1.8).repeatForever(autoreverses: true),
                            value: float
                        )
                    Text("Pip")
                        .font(.headline.weight(.bold))
                }
                .onAppear { float = true }

                Text("SafeSteps Kids")
                    .font(.largeTitle.weight(.heavy))

                Text("Hi! Are you the student or parent?")
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)

                Text("Students: tap your button. If setup is missing, pass to your parent.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)

                Button {
                    onStudent()
                } label: {
                    Label("I’m the Student", systemImage: "sparkles")
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .accessibilityHint("Open student mode")

                Button {
                    onParent()
                } label: {
                    Label("I’m the Parent", systemImage: "person.crop.circle.badge.checkmark")
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.bordered)
                .accessibilityHint("Open parent setup and settings")

                HStack(spacing: 10) {
                    NavigationLink {
                        HowItWorksView()
                    } label: {
                        Label("How It Works", systemImage: "book.pages")
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityHint("Read a short guide for judges and parents")

                    NavigationLink {
                        CreditsView()
                    } label: {
                        Label("Credits", systemImage: "person.text.rectangle")
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityHint("Open project credits and AI disclosure")
                }
            }
            .padding(24)
            .frame(maxWidth: 600)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(.systemBackground).opacity(0.9))
            )
            .padding(20)
        }
        .navigationTitle("Welcome")
    }
}

private struct AnimatedBubbleBackdrop: View {
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.99, blue: 1.0), Color(red: 0.88, green: 0.95, blue: 1.0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ForEach(0..<7, id: \.self) { index in
                FloatingBubble(index: index, reduceMotion: reduceMotion)
            }
        }
    }
}

private struct FloatingBubble: View {
    let index: Int
    let reduceMotion: Bool

    @State private var animate = false

    var body: some View {
        Circle()
            .fill(index.isMultiple(of: 2) ? Color.blue.opacity(0.18) : Color.teal.opacity(0.16))
            .frame(width: CGFloat(80 + index * 16), height: CGFloat(80 + index * 16))
            .offset(x: CGFloat((index % 3) * 120 - 120), y: animate ? -20 : 20)
            .blur(radius: 0.4)
            .animation(
                reduceMotion ? .none : .easeInOut(duration: Double(2.4 + Double(index) * 0.3)).repeatForever(autoreverses: true),
                value: animate
            )
            .onAppear { animate = true }
    }
}
