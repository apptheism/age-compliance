import ApptheismAgeCompliance
import Foundation
import Observation

enum Source: String, CaseIterable {
  case simulation, apple
}

enum Minimum: Int, CaseIterable {
  case none = 0
  case thirteen = 13
  case sixteen = 16
  case eighteen = 18
}

enum Region: String, CaseIterable {
  case required, notRequired, legacy, inconclusive, parent, notice

  var assessment: RegionAssessment {
    switch self {
    case .required: .requirements([.ageRange])
    case .notRequired: .requirements([])
    case .legacy: .unavailable
    case .inconclusive: .inconclusive([.unrecognized])
    case .parent: .requirements([.ageRange, .parentalConsentForSignificantUpdate])
    case .notice: .requirements([.ageRange, .adultNoticeForSignificantUpdate])
    }
  }

  var requestsSignal: Bool {
    if case .requirements(let flags) = assessment { return flags.contains(.ageRange) }
    return false
  }
}

enum SampleAge: String, CaseIterable {
  case under13, age13to15, age16to17, adult, unknown

  var interval: AgeInterval {
    switch self {
    case .under13: AgeInterval(lower: nil, upper: 12)
    case .age13to15: AgeInterval(lower: 13, upper: 15)
    case .age16to17: AgeInterval(lower: 16, upper: 17)
    case .adult: AgeInterval(lower: 18, upper: nil)
    case .unknown: AgeInterval(lower: nil, upper: nil)
    }
  }
}

enum Reply: String, CaseIterable {
  case range, declined, ambiguous, unavailable, network, invalidAccount, invalidRequest, service,
    delayed
}

struct Simulation: AgeSignalProvider, Equatable, Sendable {
  var region = Region.required
  var reply = Reply.range
  var age = SampleAge.age13to15
  var confirmed = true

  var usesAge: Bool {
    region.requestsSignal && (reply == .range || reply == .delayed)
  }

  func assessRegion() async throws -> RegionAssessment { region.assessment }

  func requestAgeRange(gates: AgeGates) async throws -> AgeResponse {
    switch reply {
    case .range, .delayed:
      if reply == .delayed { try await Task.sleep(for: .seconds(3)) }
      return .sharing(AgeSignal(interval: age.interval, confirmed: confirmed && age != .unknown))
    case .declined: return .declined
    case .ambiguous: return .sharing(AgeSignal(interval: .init(lower: 13, upper: 17)))
    case .unavailable: return .unavailable
    case .network: throw AgeFailure.network
    case .invalidAccount: throw AgeFailure.invalidAccount
    case .invalidRequest: throw AgeFailure.invalidRequest
    case .service: throw AgeFailure.service
    }
  }
}

struct FeatureResult: Identifiable {
  let feature: AgeFeature
  let rule: FeatureRule
  let decision: FeatureDecision
  var id: AgeFeature { feature }
  var allowed: Bool { decision == .allowed }
}

@MainActor @Observable
final class DemoSession {
  var source = Source.simulation {
    didSet {
      if source != oldValue { apple.invalidate() }
    }
  }
  var profile = Profile.initial
  var minimum = Minimum.none
  var simulation = Simulation() {
    didSet {
      if oldValue != simulation { simulated.invalidate() }
    }
  }

  // All profiles use the same gates. Evaluate their rules against one
  // session per source so profile changes never prompt for more information.
  private let simulated = AgeComplianceManager()
  private let apple = AgeComplianceManager()

  private var current: AgeComplianceManager { source == .simulation ? simulated : apple }
  var status: AgeStatus { current.status }
  var requirements: Set<RegulatoryRequirement> { current.requirements }

  var results: [FeatureResult] {
    let config = profile.configuration(minimum: minimum)
    let signal = status
    return AgeFeature.allCases.compactMap { feature in
      guard let rule = config.rules[feature] else { return nil }
      return FeatureResult(
        feature: feature, rule: rule,
        decision: config.decision(for: feature, status: signal))
    }
  }

  func applySimulation() async {
    guard source == .simulation, !Task.isCancelled else { return }
    await simulated.check(using: simulation)
  }

  func checkApple(_ check: (AgeComplianceManager, Bool) async -> Void) async {
    guard source == .apple, !Task.isCancelled else { return }
    switch apple.status {
    case .notChecked: await check(apple, false)
    case .failed, .unavailable: await check(apple, true)
    default: break
    }
  }

  func clearApple() { apple.invalidate() }
}
