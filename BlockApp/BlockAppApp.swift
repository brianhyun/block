import SwiftUI
import FamilyControls

@main
struct BlockAppApp: App {
    @StateObject private var manager = ScreenTimeManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
        }
    }
}
