import ApptheismAgeCompliance
import SwiftUI

struct ResultsView: View {
  let session: DemoSession

  var body: some View {
    let results = session.results
    VStack(alignment: .leading, spacing: 10) {
      Text("Features").font(.title3.bold()).padding(.leading, 3)
        .accessibilityAddTraits(.isHeader)
      VStack(spacing: 0) {
        ForEach(results) { result in
          if result.id != results.first?.id { Divider() }
          FeatureRow(result: result, status: session.status)
        }
      }
      .padding(.horizontal, 16)
      .panel()
    }
  }
}

private struct FeatureRow: View {
  let result: FeatureResult
  let status: AgeStatus
  @Environment(\.colorScheme) private var appearance

  private var color: Color {
    if result.allowed {
      return appearance == .dark ? .cyan : Color(red: 0, green: 0.35, blue: 0.68)
    }
    return appearance == .dark ? Ink.gold : Color(red: 0.63, green: 0.27, blue: 0.04)
  }

  var body: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: 12) {
        description.fixedSize()
        Spacer()
        state.fixedSize()
      }
      VStack(alignment: .leading, spacing: 7) {
        description
        state
      }.frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.vertical, 12)
    .accessibilityElement(children: .combine)
    .accessibilityIdentifier("feature.\(result.feature.rawValue)")
  }

  private var state: some View {
    Label {
      Text(result.allowed ? String(localized: "Allowed") : String(localized: "Restricted"))
    } icon: {
      Image(systemName: result.allowed ? "checkmark.circle.fill" : "lock.fill")
    }
    .foregroundStyle(color)
    .font(.subheadline.weight(.semibold))
  }

  private var description: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(result.feature.title).font(.body.weight(.medium))
      Text(result.explanation(for: status)).font(.footnote).foregroundStyle(.secondary)
    }
  }
}

struct CheckDetails: View {
  let session: DemoSession
  @State private var expanded = false

  var body: some View {
    DisclosureGroup(isExpanded: $expanded) {
      VStack(alignment: .leading, spacing: 11) {
        Divider()
        LabeledContent("Source") {
          Text(
            session.source == .simulation
              ? String(localized: "Simulation") : String(localized: "Apple API"))
        }
        LabeledContent("Status") { Text(session.status.summary) }
        if case .received(let signal) = session.status {
          LabeledContent("Minimum") { Text(signal.interval.lower.map(String.init) ?? "–") }
          LabeledContent("Maximum") { Text(signal.interval.upper.map(String.init) ?? "–") }
          LabeledContent("Age confirmed") {
            Text(signal.confirmed ? String(localized: "Yes") : String(localized: "No"))
          }
          LabeledContent("Communication limits") {
            Text(signal.communicationLimited ? String(localized: "Yes") : String(localized: "No"))
          }
        }
        if !session.requirements.isEmpty {
          Divider()
          Text("Reported requirements").fontWeight(.semibold)
          if session.requirements.contains(.ageRange) { Text("Age range required") }
          if session.requirements.contains(.parentalConsentForSignificantUpdate) {
            Text("Parental consent for significant updates")
          }
          if session.requirements.contains(.adultNoticeForSignificantUpdate) {
            Text("Adult notice for significant updates")
          }
          if session.requirements.contains(.unrecognized) { Text("Unknown requirement") }
        }
        Text(
          "Only the age rules of this example are shown. Purchases, consent and system restrictions are checked separately."
        )
        .foregroundStyle(.secondary)
      }.font(.subheadline).padding(.top, 6)
    } label: {
      Label("Check details", systemImage: "list.bullet.rectangle")
        .font(.subheadline.weight(.semibold))
    }
    .padding(.vertical, 14)
    .padding(.horizontal, 16)
    .panel()
  }
}

struct InformationView: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      List {
        Section("Simulation") {
          Text(
            "Pick a profile and change the region or age range. The demo applies the package rules immediately. It never changes the apps or the Apple Account."
          )
          Text(
            "The question mark means no age bounds were returned. A broad range can prove a minimum age without identifying a single age group."
          )
        }
        Section("Apple check") {
          Text(
            "Only the check button starts an Apple request. Changing profiles reuses the result. Returning to simulation clears it."
          )
          Text(
            "An unavailable check may indicate an older system, incomplete regional information or an unavailable service."
          )
        }
        Section("Privacy") {
          Text(
            "The demo keeps results in memory only, with no tracking or uploads. A permitted feature does not indicate legal compliance."
          )
        }
        Section("Package") {
          Text(verbatim: "ApptheismAgeCompliance")
        }
      }
      .navigationTitle("About this demo")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }
        }
      }
    }
  }
}
