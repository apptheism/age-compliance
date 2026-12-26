import ApptheismAgeCompliance
import Foundation

/// Product rules for the example app only. Choose thresholds appropriate for each app.
enum Profile: CaseIterable {
  case photos, video, audio, game
  static let initial = Profile.photos
  var supportsMinimum: Bool { self == .game }

  var name: String {
    switch self {
    case .photos: String(localized: "Photo editor")
    case .video: String(localized: "Video library")
    case .audio: String(localized: "Audio editor")
    case .game: String(localized: "Offline game")
    }
  }

  var symbol: String {
    switch self {
    case .photos: "camera.aperture"
    case .video: "film"
    case .audio: "waveform"
    case .game: "gamecontroller.fill"
    }
  }

  func configuration(minimum: Minimum) -> AgeComplianceConfiguration {
    switch self {
    case .photos:
      .init(rules: [.photoUpload: .minimum(13), .aiProcessing: .minimum(16)])
    case .video:
      .init(rules: [.videoAnalysis: .minimum(18, confirmed: true), .videoUpload: .adultOnly])
    case .audio:
      .init(rules: [.localAudio: .unrestricted, .audioUpload: .groups([.age16to17, .adult])])
    case .game:
      .init(rules: [.offlinePlay: minimum == .none ? .unrestricted : .minimum(minimum.rawValue)])
    }
  }
}
