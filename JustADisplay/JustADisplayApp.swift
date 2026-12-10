import SwiftUI

@main struct JustADisplayApp: App {
    var body: some Scene {
        WindowGroup("Just a Display") {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1280, height: 720)
    }
}
