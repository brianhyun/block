import SwiftUI

struct ContentView: View {
    @EnvironmentObject var manager: ScreenTimeManager

    var body: some View {
        Group {
            if !manager.isAuthorized {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .task {
            if !manager.isAuthorized {
                await manager.requestAuthorization()
            }
        }
    }
}
