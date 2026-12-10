import AppKit
import SwiftUI

struct ContentView: View {
    @State private var model = CaptureModel()

    var body: some View {
        ZStack {
            Color.black

            if model.permissionDenied {
                ContentUnavailableView(
                    "Kein Kamerazugriff",
                    systemImage: "lock.fill",
                    description: Text("Erlaube den Zugriff unter Systemeinstellungen › Datenschutz & Sicherheit › Kamera.")
                )
            } else if model.videoDeviceID == nil {
                ContentUnavailableView(
                    "Keine Capture Card gefunden",
                    systemImage: "video.slash",
                    description: Text("Stecke eine Capture Card an – sie wird automatisch erkannt.")
                )
            } else {
                CapturePreview(session: model.engine.session)
                    .onTapGesture(count: 2) {
                        NSApp.keyWindow?.toggleFullScreen(nil)
                    }
            }
        }
        .ignoresSafeArea()
        .frame(minWidth: 480, minHeight: 270)
        .task { await model.start() }
        .onDisappear { model.engine.stop() }
    }
}

#Preview {
    ContentView()
}
