import SwiftUI

enum PipMood: String {
    case sad
    case neutral
    case happy
    case excited

    static func fromLearningProgress(completedScenarios: Int) -> PipMood {
        switch completedScenarios {
        case ..<1: return .sad
        case 1...3: return .neutral
        case 4...8: return .happy
        default: return .excited
        }
    }

    func boosted() -> PipMood {
        switch self {
        case .sad: return .neutral
        case .neutral: return .happy
        case .happy, .excited: return .excited
        }
    }

    var successMood: PipMood {
        self == .excited ? .excited : .happy
    }

    var statusText: String {
        switch self {
        case .sad: return "Pip feels sad"
        case .neutral: return "Pip is calm"
        case .happy: return "Pip feels happy"
        case .excited: return "Pip is super happy"
        }
    }
}

struct PipAvatarView: View {
    let mood: PipMood
    var size: CGFloat = 96
    var reduceMotion: Bool = false

    @State private var bob = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: baseColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(.white)
                .frame(width: size * 0.18, height: size * 0.18)
                .offset(x: -size * 0.17, y: -size * 0.15)
            Circle()
                .fill(.white)
                .frame(width: size * 0.18, height: size * 0.18)
                .offset(x: size * 0.17, y: -size * 0.15)
            Circle()
                .fill(.black)
                .frame(width: size * 0.06, height: size * 0.06)
                .offset(x: -size * 0.17, y: -size * 0.15)
            Circle()
                .fill(.black)
                .frame(width: size * 0.06, height: size * 0.06)
                .offset(x: size * 0.17, y: -size * 0.15)

            PipMouthShape(mood: mood)
                .stroke(.black.opacity(0.72), style: StrokeStyle(lineWidth: max(size * 0.04, 2), lineCap: .round))
                .frame(width: size * 0.34, height: size * 0.2)
                .offset(y: size * 0.18)

            if mood == .happy || mood == .excited {
                Circle()
                    .fill(Color.red.opacity(0.25))
                    .frame(width: size * 0.12, height: size * 0.09)
                    .offset(x: -size * 0.3, y: size * 0.08)
                Circle()
                    .fill(Color.red.opacity(0.25))
                    .frame(width: size * 0.12, height: size * 0.09)
                    .offset(x: size * 0.3, y: size * 0.08)
            }

            if mood == .excited {
                Image(systemName: "sparkles")
                    .font(.system(size: size * 0.2))
                    .foregroundStyle(.yellow)
                    .offset(x: size * 0.35, y: -size * 0.35)
            }
        }
        .frame(width: size, height: size)
        .offset(y: reduceMotion ? 0 : (bob ? -3 : 3))
        .animation(reduceMotion ? .none : .easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: bob)
        .onAppear { bob = true }
        .accessibilityLabel(mood.statusText)
    }

    private var baseColors: [Color] {
        switch mood {
        case .sad:
            return [Color.blue.opacity(0.75), Color.indigo.opacity(0.85)]
        case .neutral:
            return [Color.orange.opacity(0.8), Color.yellow.opacity(0.82)]
        case .happy:
            return [Color.orange.opacity(0.92), Color.yellow.opacity(0.95)]
        case .excited:
            return [Color.green.opacity(0.88), Color.teal.opacity(0.9)]
        }
    }
}

private struct PipMouthShape: Shape {
    let mood: PipMood

    func path(in rect: CGRect) -> Path {
        var path = Path()

        switch mood {
        case .sad:
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY * 0.85))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.maxY * 0.85),
                control: CGPoint(x: rect.midX, y: rect.minY)
            )
        case .neutral:
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        case .happy:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY * 0.95 + rect.height * 0.25))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.minY * 0.95 + rect.height * 0.25),
                control: CGPoint(x: rect.midX, y: rect.maxY)
            )
        case .excited:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY * 0.95 + rect.height * 0.2))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.minY * 0.95 + rect.height * 0.2),
                control: CGPoint(x: rect.midX, y: rect.maxY * 1.1)
            )
        }

        return path
    }
}
