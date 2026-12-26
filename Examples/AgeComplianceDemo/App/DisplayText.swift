import ApptheismAgeCompliance
import Foundation

extension Region {
  var title: String {
    switch self {
    case .required: String(localized: "Check required")
    case .notRequired: String(localized: "No check required")
    case .legacy: String(localized: "Older system")
    case .inconclusive: String(localized: "Unclear requirements")
    case .parent: String(localized: "Check + parental consent")
    case .notice: String(localized: "Check + adult notice")
    }
  }
}

extension Reply {
  var title: String {
    switch self {
    case .range: String(localized: "Age range")
    case .declined: String(localized: "Sharing declined")
    case .ambiguous: String(localized: "Broad range (13–17)")
    case .unavailable: String(localized: "API unavailable")
    case .network: String(localized: "Network error")
    case .invalidAccount: String(localized: "Account ineligible")
    case .invalidRequest: String(localized: "Invalid request")
    case .service: String(localized: "Service error")
    case .delayed: String(localized: "Delayed by 3 seconds")
    }
  }
}

extension Minimum {
  var title: String {
    self == .none ? String(localized: "None") : String(localized: "Ages \(rawValue) and up")
  }
}

extension AgeGroup {
  var label: String {
    switch self {
    case .under13: String(localized: "Under 13")
    case .age13to15: String(localized: "Ages 13–15")
    case .age16to17: String(localized: "Ages 16–17")
    case .adult: String(localized: "18 or older")
    case .unknown: String(localized: "Age unknown")
    @unknown default: String(localized: "Age unknown")
    }
  }
}

extension SampleAge {
  var shortLabel: String {
    switch self {
    case .under13: "< 13"
    case .age13to15: "13–15"
    case .age16to17: "16–17"
    case .adult: "18+"
    case .unknown: "?"
    }
  }
}

extension AgeStatus {
  var summary: String {
    switch self {
    case .notChecked: return String(localized: "Not checked yet")
    case .checking: return String(localized: "Checking…")
    case .notRequired: return String(localized: "No check required")
    case .declined: return String(localized: "Sharing declined")
    case .unavailable: return String(localized: "Check unavailable")
    case .failed(let reason):
      switch reason {
      case .network: return Reply.network.title
      case .service: return Reply.service.title
      case .invalidRequest: return Reply.invalidRequest.title
      case .invalidAccount: return Reply.invalidAccount.title
      @unknown default: return Reply.service.title
      }
    case .received(let signal):
      if group == .unknown {
        return signal.interval.lower == nil && signal.interval.upper == nil
          ? group.label : String(localized: "Range spans multiple groups")
      }
      return group.label + " · "
        + (signal.confirmed ? String(localized: "Confirmed") : String(localized: "Unconfirmed"))
    @unknown default: return String(localized: "Check unavailable")
    }
  }

  var symbol: String {
    switch self {
    case .notChecked: "circle.dashed"
    case .checking: "clock"
    case .notRequired: "minus.circle"
    case .received(let signal):
      group == .unknown
        ? "questionmark.circle" : (signal.confirmed ? "checkmark.seal.fill" : "person.crop.circle")
    case .declined: "hand.raised"
    case .unavailable: "slash.circle"
    case .failed(.network): "wifi.slash"
    case .failed: "exclamationmark.triangle"
    @unknown default: "questionmark.circle"
    }
  }
}

extension AgeFeature {
  var title: String {
    switch self {
    case .photoUpload: String(localized: "Photo upload")
    case .videoUpload: String(localized: "Video upload")
    case .audioUpload: String(localized: "Audio upload")
    case .aiProcessing: String(localized: "AI processing")
    case .healthDataProcessing: String(localized: "Health data")
    case .analytics: String(localized: "Analytics")
    case .personalizedAdvertising: String(localized: "Personalized ads")
    case .inAppPurchases: String(localized: "In-app purchases")
    case .subscriptions: String(localized: "Subscriptions")
    case .socialFeatures: String(localized: "Social features")
    case .externalLinks: String(localized: "External links")
    case .localAudio: String(localized: "Local audio")
    case .localScanning: String(localized: "On-device scanning")
    case .offlinePlay: String(localized: "Offline play")
    case .utility: String(localized: "Local app functions")
    case .videoAnalysis: String(localized: "Video analysis")
    @unknown default: rawValue
    }
  }
}

extension FeatureResult {
  func explanation(for status: AgeStatus) -> String {
    if case .groups(_, let exceptions) = rule, status == .notRequired,
      exceptions.contains(.notRequired)
    {
      return String(localized: "Allowed without a regional check")
    }
    switch decision {
    case .needsSignal: return String(localized: "Age information missing or insufficient")
    case .needsConfirmation: return String(localized: "Confirmation missing")
    case .parentalControl: return String(localized: "Parental controls active")
    case .unconfigured: return String(localized: "No rule configured")
    default: break
    }
    switch rule {
    case .unrestricted: return String(localized: "All ages")
    case .blocked: return String(localized: "Always restricted")
    case .minimum(let age, let confirmed):
      return confirmed
        ? String(localized: "Confirmed age of \(age) or older")
        : String(localized: "Ages \(age) and up")
    case .groups(let groups, _):
      if groups == [.age13to15, .age16to17, .adult] {
        return String(localized: "Ages \(13) and up")
      }
      if groups == [.age16to17, .adult] { return String(localized: "Ages \(16) and up") }
      return AgeGroup.allCases.filter { groups.contains($0) }.map(\.label).joined(separator: ", ")
    @unknown default: return String(localized: "Unknown rule")
    }
  }
}
