import ApptheismAgeCompliance
import Testing

// This suite is also compiled and run against the distributed binary.
@MainActor
struct PublicAPITests {
  private final class Service: AgeSignalProvider {
    var region: RegionAssessment = .requirements([.ageRange, .adultNoticeForSignificantUpdate])
    var response: AgeResponse = .sharing(.init(interval: .init(lower: 18, upper: nil)))
    var checks = 0
    var requests: [AgeGates] = []

    func assessRegion() async throws -> RegionAssessment {
      checks += 1
      return region
    }

    func requestAgeRange(gates: AgeGates) async throws -> AgeResponse {
      requests.append(gates)
      return response
    }
  }

  @Test func checkOnlyLeavesPurchasePolicyUpToHost() async {
    let service = Service()
    let manager = AgeComplianceManager()
    await manager.check(using: service)
    let snapshot = manager.result
    #expect(snapshot.status.group == .adult)
    #expect(snapshot.requirements == [.ageRange, .adultNoticeForSignificantUpdate])
    #expect(service.requests == [.standard])
    #expect(manager.configuration.rules.isEmpty)
    #expect(manager.decision(for: .inAppPurchases) == .unconfigured)
    #expect(manager.decision(for: .subscriptions) == .unconfigured)
    #expect(!manager.allows(.subscriptions))
    #expect(manager.evaluate(.adultOnly) == .allowed)
    #expect(manager.evaluate(.minimum(18, confirmed: true)) == .needsConfirmation)
    manager.invalidate()
    #expect(manager.result.status == .notChecked)
    #expect(manager.result.requirements.isEmpty)
    #expect(manager.evaluate(.adultOnly) == .needsSignal)
  }

  @Test func unknownRequirementDoesNotTriggerAnAgePrompt() async {
    let service = Service()
    service.region = .requirements([.unrecognized])
    let manager = AgeComplianceManager(configuration: .init(rules: [.videoUpload: .adultOnly]))
    await manager.check(using: service)
    #expect(service.requests.isEmpty)
    #expect(manager.result.requirements == [.unrecognized])
    #expect(manager.status == .unavailable)
    #expect(!manager.allows(.videoUpload))
  }

  @Test func cancelledViewDoesNotStartACheck() async {
    let service = Service()
    let manager = AgeComplianceManager()
    let task = Task { @MainActor in await manager.check(using: service) }
    task.cancel()
    await task.value
    #expect(service.checks == 0)
    #expect(manager.status == .notChecked)
  }
}
