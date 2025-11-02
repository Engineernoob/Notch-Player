import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct MiniPlayerView: View {
  @EnvironmentObject var audioManager: AudioManager
  @State private var isFilePickerPresented = false
  @State private var isDragging = false

  private var trackName: String {
    if let track = audioManager.currentTrack {
      return track.lastPathComponent
    } else {
      return audioManager.metadata.title != "Unknown Track" ? audioManager.metadata.title : "No Track"
    }
  }

  private var progress: Double {
    guard audioManager.duration > 0 else { return 0 }
    return audioManager.currentTime / audioManager.duration
  }

  private var hasTrack: Bool {
    return audioManager.currentTrack != nil
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      if !hasTrack {
        // No track state with drag and drop support
        VStack(alignment: .leading, spacing: 8) {
          HStack {
            Image("Notch-Art")
              .resizable()
              .scaledToFill()
              .frame(width: 50, height: 50)
              .clipShape(RoundedRectangle(cornerRadius: 6))
              .shadow(radius: 2)

            VStack(alignment: .leading, spacing: 4) {
              Text("No Track Loaded")
                .font(.headline)
                .foregroundColor(.secondary)
              Text(isDragging ? "Drop audio file here" : "Drag & drop or click 'Open File'")
                .font(.caption)
                .foregroundColor(isDragging ? .accentColor : .secondary)
            }

            Spacer()
          }
          .opacity(isDragging ? 0.7 : 1.0)

          Button("Open File") {
            isFilePickerPresented = true
          }
          .buttonStyle(.borderless)
          .foregroundColor(.accentColor)
          .font(.caption)
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(
          RoundedRectangle(cornerRadius: 8)
            .stroke(isDragging ? Color.accentColor : Color.clear, style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
            .background(isDragging ? Color.accentColor.opacity(0.1) : Color.clear)
            .animation(.easeInOut(duration: 0.2), value: isDragging)
        )
        .onDrop(of: supportedAudioTypes(), isTargeted: $isDragging) { providers in
          handleDrop(providers: providers)
        }
      } else {
        // Track loaded state
        HStack(spacing: 10) {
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
          .frame(width: 50, height: 50)
          .clipShape(RoundedRectangle(cornerRadius: 6))
          .shadow(radius: 2)

          VStack(alignment: .leading, spacing: 4) {
            Text(trackName)
              .font(.headline)
              .lineLimit(1)
            Text(
              formattedTime(audioManager.currentTime) + " / " + formattedTime(audioManager.duration)
            )
            .font(.caption)
            .foregroundColor(.secondary)
          }

          Spacer()

          Button(action: { audioManager.togglePlayPause() }) {
            Image(systemName: audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
              .font(.system(size: 28))
          }
          .buttonStyle(.plain)
        }

        ProgressView(value: progress)
          .progressViewStyle(.linear)
          .tint(.accentColor)
          .animation(.easeInOut(duration: 0.25), value: progress)
      }

      // Always show volume control
      HStack {
        Image(systemName: "speaker.fill")
          .font(.caption)
        Slider(
          value: Binding(
            get: { Double(audioManager.volume) },
            set: { audioManager.volume = Float($0) }
          ), in: 0...1)
        Image(systemName: "speaker.wave.3.fill")
          .font(.caption)
      }
    }
    .padding(12)
    .frame(width: 260, height: hasTrack ? 130 : 110)
    .fileImporter(
      isPresented: $isFilePickerPresented,
      allowedContentTypes: supportedAudioTypes(),
      allowsMultipleSelection: false
    ) { result in
      handleFileImport(result)
    }
  }

  private func formattedTime(_ seconds: TimeInterval) -> String {
    guard !seconds.isNaN && !seconds.isInfinite && seconds >= 0 else { return "0:00" }
    let min = Int(seconds) / 60
    let sec = Int(seconds) % 60
    return String(format: "%d:%02d", min, sec)
  }

  private func handleFileImport(_ result: Result<[URL], Error>) {
    switch result {
    case .success(let urls):
      if let url = urls.first {
        Task {
          await audioManager.load(url: url)
          audioManager.play()
        }
      }
    case .failure(let error):
      print("Error importing file: \(error)")
    }
  }

  private func handleDrop(providers: [NSItemProvider]) -> Bool {
    for provider in providers {
      _ = provider.loadObject(ofClass: URL.self) { url, _ in
        if let url = url {
          DispatchQueue.main.async {
            Task {
              await audioManager.load(url: url)
              audioManager.play()
            }
          }
        }
      }
    }
    return true
  }

  private func supportedAudioTypes() -> [UTType] {
    var types: [UTType] = [.audio]
    
    // Add specific audio format types
    if let mp3 = UTType("public.mp3") { types.append(mp3) }
    if let wav = UTType("public.waveform-audio") { types.append(wav) }
    if let aiff = UTType("public.aiff-audio") { types.append(aiff) }
    if let m4a = UTType("public.mpeg-4-audio") { types.append(m4a) }
    
    return types
  }
}
