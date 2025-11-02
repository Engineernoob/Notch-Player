import AppKit
import SwiftUI

final class NotchWindowController<Content: View>: NSWindowController {
  private var hostingController: NSHostingController<Content>!

  init(content: Content) {
    hostingController = NSHostingController(rootView: content)
    
    // Dynamic Island style dimensions
    let islandWidth: CGFloat = 400
    let islandHeight: CGFloat = 120
    
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: islandWidth, height: islandHeight),
      styleMask: [.borderless],
      backing: .buffered,
      defer: false
    )
    
    window.contentView = hostingController.view
    window.isOpaque = false
    window.backgroundColor = .clear
    window.hasShadow = true
    
    window.level = .floating
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    window.isMovableByWindowBackground = false
    
    super.init(window: window)

    positionWindowAtNotch()
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func positionWindowAtNotch() {
    guard let screen = NSScreen.main else { return }
    
    let islandWidth: CGFloat = 400
    let islandHeight: CGFloat = 120
    
    // Calculate center position horizontally
    let x = (screen.frame.width - islandWidth) / 2
    
    // Position just below the menu bar for Dynamic Island effect
    let y = screen.frame.maxY - islandHeight - 10
    
    window?.setFrame(NSRect(x: x, y: y, width: islandWidth, height: islandHeight), display: true)
  }

  override func showWindow(_ sender: Any?) {
    super.showWindow(sender)
    window?.makeKeyAndOrderFront(nil)
  }
}
