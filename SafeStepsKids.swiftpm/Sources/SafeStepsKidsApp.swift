import SwiftUI

@main
struct SafeStepsKidsApp: App {
    private let services = AppServices.shared

    var body: some Scene {
        WindowGroup {
            RootView(services: services)
        }
    }
}
