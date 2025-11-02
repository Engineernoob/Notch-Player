import AppKit
import SwiftUI

struct NotchWindow<Content: View>: View {
  let content: Content
  @State private var opacity: Double = 0
  @State private var scale: CGFloat = 0.9

  init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  var body: some View {
    ZStack {
      content
        .opacity(opacity)
        .scaleEffect(scale)
        .animation(.easeOut(duration: 0.6), value: opacity)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: scale)
    }
    .frame(width: 380, height: 240)
    .background(.ultraThinMaterial)
    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    .shadow(color: .black.opacity(0.25), radius: 16, y: 4)
    .overlay(
      RoundedRectangle(cornerRadius: 22)
        .stroke(Color.white.opacity(0.15), lineWidth: 1)
    )
    .onAppear {
      // window customization
      if let window = NSApp.windows.first {
        window.isOpaque = false
        window.backgroundColor = .clear
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.level = .floating
        window.standardWindowButton(.zoomButton)?.isHidden = true
        window.standardWindowButton(.miniaturizeButton)?.isHidden = true
        window.standardWindowButton(.closeButton)?.isHidden = true
      }

      // fade + scale in animation
      withAnimation(.easeOut(duration: 0.6)) {
        opacity = 1.0
      }
      withAnimation(.spring(response: 0.8, dampingFraction: 0.75, blendDuration: 0.2)) {
        scale = 1.0
      }
    }
  }
}
