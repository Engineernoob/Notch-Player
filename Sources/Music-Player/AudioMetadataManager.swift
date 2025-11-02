import Foundation
import AVFoundation
import AppKit

struct AudioMetadata {
    var title: String = "Unknown Track"
    var artist: String = "Unknown Artist"
    var album: String = "Unknown Album"
    var artwork: NSImage? = nil
}

enum AudioMetadataManager {
    static func extract(from url: URL) async -> AudioMetadata {
        var meta = AudioMetadata()
        let asset = AVAsset(url: url)
        
        do {
            // Use modern async metadata loading API
            let items = try await asset.load(.commonMetadata)
            
            for item in items {
                guard let key = item.commonKey?.rawValue else { continue }
                switch key {
                case "title":
                    if let value = try? await item.load(.stringValue) {
                        meta.title = value
                    }
                case "artist":
                    if let value = try? await item.load(.stringValue) {
                        meta.artist = value
                    }
                case "albumName":
                    if let value = try? await item.load(.stringValue) {
                        meta.album = value
                    }
                case "artwork":
                    if let data = try? await item.load(.dataValue),
                       let img = NSImage(data: data) {
                        meta.artwork = img
                    }
                default: break
                }
            }
        } catch {
            // Handle error silently - return default metadata
            print("Error loading metadata: \(error)")
        }
        
        return meta
    }
}

