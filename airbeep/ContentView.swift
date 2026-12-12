import SwiftUI

@main
struct AirBeepApp: App {
    init() {
        AirBeepLog.installHotd0gLogger()
    }

    var body: some Scene {
        WindowGroup {
            AirBeepRootView()
        }
    }
}
