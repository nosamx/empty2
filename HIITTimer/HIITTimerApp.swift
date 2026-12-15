import SwiftUI

@main
struct HIITTimerApp: App {
    @StateObject private var store = SettingsStore()
    @StateObject private var history = HistoryStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(history)
        }
    }
}
