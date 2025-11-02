import AppKit
import SwiftUI

@MainActor  // 👈 tell Swift everything here runs on the main actor
final class MenuBarController<Content: View> {
  private var statusItem: NSStatusItem
  private var popover: NSPopover
  private var hostingController: NSHostingController<Content>

  init(content: Content) {
    // NSPopover + NSStatusItem must be created on the main thread
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    popover = NSPopover()
    hostingController = NSHostingController(rootView: content)

    popover.contentSize = NSSize(width: 280, height: 140)
    popover.behavior = .transient
    popover.contentViewController = hostingController

    if let button = statusItem.button {
      button.image = NSImage(
        systemSymbolName: "music.note",
        accessibilityDescription: "Notch Player"
      )
      button.action = #selector(togglePopover(_:))
      button.target = self
    }
  }

  @objc private func togglePopover(_ sender: AnyObject?) {
    if popover.isShown {
      popover.performClose(sender)
    } else if let button = statusItem.button {
      popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
      popover.contentViewController?.view.window?.makeKey()
    }
  }
}
