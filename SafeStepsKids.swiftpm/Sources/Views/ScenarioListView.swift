import SwiftUI

struct ScenarioListView: View {
    let module: ModuleID
    let scenarios: [Scenario]
    @ObservedObject var rootViewModel: RootViewModel

    var body: some View {
        List {
            ForEach(scenarios) { scenario in
                let completed = rootViewModel.progress.completedScenarioIDs.contains(scenario.id)
                NavigationLink {
                    ScenarioPlayerView(
                        scenario: scenario,
                        rootViewModel: rootViewModel
                    )
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(completed ? .green : .secondary)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(scenario.title)
                                .font(.headline)
                            Text(scenario.practicePhrase)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(module.title)
    }
}
