import SwiftUI

struct KidHomeContainerView: View {
    @ObservedObject var rootViewModel: RootViewModel
    let onSwitchUser: () -> Void

    @State private var showParentGate = false
    @State private var parentGatePassed = false

    var body: some View {
        KidHomeView(rootViewModel: rootViewModel, onSwitchUser: onSwitchUser) {
            showParentGate = true
        }
        .sheet(isPresented: $showParentGate) {
            ParentGateSheet(
                expectedPassword: rootViewModel.profile.parentPassword
            ) { success in
                if success {
                    parentGatePassed = true
                }
                showParentGate = false
            }
        }
        .navigationDestination(isPresented: $parentGatePassed) {
            ParentDashboardView(
                rootViewModel: rootViewModel,
                onDone: { parentGatePassed = false }
            )
        }
    }
}
