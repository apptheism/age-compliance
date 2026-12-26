import ApptheismAgeCompliance
import Testing

@testable import AgeComplianceDemo

@MainActor
@Test func exampleProfilesMatchTheQuickStart() async {
  let session = DemoSession()
  await session.applySimulation()
  #expect(session.source == .simulation)
  #expect(session.profile == .photos)
  #expect(session.status.group == .age13to15)
  #expect(session.results.first { $0.feature == .photoUpload }?.decision == .allowed)
  #expect(session.results.first { $0.feature == .aiProcessing }?.decision == .restricted)

  session.profile = .video
  session.simulation.age = .adult
  session.simulation.confirmed = false
  await session.applySimulation()
  #expect(session.results.first { $0.feature == .videoAnalysis }?.decision == .needsConfirmation)
  #expect(session.results.first { $0.feature == .videoUpload }?.decision == .allowed)

  session.profile = .audio
  session.simulation.reply = .network
  await session.applySimulation()
  #expect(session.results.first { $0.feature == .localAudio }?.decision == .allowed)
  #expect(session.results.first { $0.feature == .audioUpload }?.decision == .needsSignal)

  session.profile = .game
  #expect(session.results.first?.decision == .allowed)
  session.minimum = .sixteen
  #expect(session.results.first?.decision == .needsSignal)
}
