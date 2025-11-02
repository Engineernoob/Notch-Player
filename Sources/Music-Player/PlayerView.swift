import SwiftUI
import AppKit

struct PlayerView: View {
    @EnvironmentObject var audioManager: AudioManager
    @State private var isExpanded = false
    @Namespace private var animation

    var body: some View {
        ZStack {
            VisualEffectBlur(material: .hudWindow, blendingMode: .withinWindow)
                .clipShape(RoundedRectangle(cornerRadius: isExpanded ? 18 : 10, style: .continuous))
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 3)

            if isExpanded {
                expandedView
                    .matchedGeometryEffect(id: "player", in: animation)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale), removal: .opacity))
            } else {
                collapsedView
                    .matchedGeometryEffect(id: "player", in: animation)
                    .transition(.opacity)
            }
        }
        .frame(width: isExpanded ? 360 : 180, height: isExpanded ? 140 : 60)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: isExpanded)
        .onTapGesture { withAnimation { isExpanded.toggle() } }
    }

    private var collapsedView: some View {
        HStack(spacing: 8) {
            albumArt(size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(audioManager.metadata.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(1)
                Text(audioManager.metadata.artist)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: audioManager.isPlaying ? "pause.fill" : "play.fill")
                .foregroundColor(.white.opacity(0.9))
                .font(.system(size: 14))
        }
        .padding(.horizontal, 12)
    }

    private var expandedView: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                albumArt(size: 50)
                VStack(alignment: .leading, spacing: 4) {
                    Text(audioManager.metadata.title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(audioManager.metadata.artist)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                Spacer()
                Button(action: { audioManager.togglePlayPause() }) {
                    Image(systemName: audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 34))
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
            }

            ProgressView(value: audioManager.duration == 0 ? 0 : audioManager.currentTime / audioManager.duration)
                .tint(.white)
                .padding(.horizontal, 12)

            HStack {
                Image(systemName: "speaker.fill").font(.caption)
                Slider(
                    value: Binding(
                        get: { Double(audioManager.volume) },
                        set: { audioManager.volume = Float($0) }
                    ), in: 0...1
                )
                Image(systemName: "speaker.wave.3.fill").font(.caption)
            }
            .padding(.horizontal, 12)
        }
        .padding(10)
    }

    private func albumArt(size: CGFloat) -> some View {
        Group {
            if let img = audioManager.metadata.artwork {
                Image(nsImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                Image("Notch-Art")
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(radius: 2)
    }
}

struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

