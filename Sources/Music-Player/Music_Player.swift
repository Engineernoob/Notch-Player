import AVFoundation
import AppKit
import SwiftUI

@main
struct MusicPlayerApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    var notchWindow: NotchWindowController<PlayerView>?
    var menuBar: MenuBarController<AnyView>?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let audioManager = AudioManager()

        // Notch window
        let player = PlayerView().environmentObject(audioManager)
        let notchWindow = NotchWindowController(content: player)
        notchWindow.showWindow(nil)
        self.notchWindow = notchWindow as? NotchWindowController<PlayerView>

        // Menu bar controller
        let menuView = AnyView(MenuBarView().environmentObject(audioManager))
        self.menuBar = MenuBarController(content: menuView)
    }
}
