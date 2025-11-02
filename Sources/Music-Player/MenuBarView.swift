import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct MenuBarView: View {
  @EnvironmentObject var audioManager: AudioManager
  @State private var isFilePickerPresented = false

  var body: some View {
    VStack(spacing: 8) {
      MiniPlayerView()
        .environmentObject(audioManager)

      Divider().padding(.horizontal, 8)

      Button("Open Music File") {
        isFilePickerPresented = true
      }
      .buttonStyle(.borderless)
      .foregroundColor(.primary)
      .font(.caption)
      .frame(maxWidth: .infinity, alignment: .leading)

      Divider().padding(.horizontal, 8)

      Button("Quit Notch Player") {
        NSApp.terminate(nil)
      }
      .buttonStyle(.borderless)
      .foregroundColor(.red)
      .font(.caption)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.vertical, 4)
    .frame(width: 260)
    .fileImporter(
      isPresented: $isFilePickerPresented,
      allowedContentTypes: supportedAudioTypes(),
      allowsMultipleSelection: false
    ) { result in
      handleFileImport(result)
    }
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
