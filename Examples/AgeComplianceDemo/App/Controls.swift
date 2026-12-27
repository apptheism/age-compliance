import ApptheismAgeCompliance
import DeclaredAgeRange
import SwiftUI

struct ChoiceRow<Value: CaseIterable & Hashable>: View {
  @Environment(\.dynamicTypeSize) private var textSize
  let label: LocalizedStringKey
  let symbol: String
  let id: String
  @Binding var selection: Value
  let title: (Value) -> String

  init(
    _ label: LocalizedStringKey, symbol: String, id: String, selection: Binding<Value>,
    title: @escaping (Value) -> String
  ) {
    self.label = label
    self.symbol = symbol
    self.id = id
    _selection = selection
    self.title = title
  }

  var body: some View {
    Menu {
      Picker(label, selection: $selection) {
        ForEach(Array(Value.allCases), id: \.self) { option in
          Text(title(option)).tag(option)
        }
      }
    } label: {
      ViewThatFits(in: .horizontal) {
        HStack(spacing: 10) {
          heading.fixedSize()
          Spacer(minLength: 4)
          choice.fixedSize()
        }
        VStack(alignment: .leading, spacing: 6) {
          heading
          choice
        }.frame(maxWidth: .infinity, alignment: .leading)
      }
      .padding(.vertical, 9)
      .frame(minHeight: 52)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
    .accessibilityValue(title(selection))
    .accessibilityIdentifier(id)
  }

  private var heading: some View {
    HStack(spacing: 10) {
      if !textSize.isAccessibilitySize {
        Image(systemName: symbol).frame(minWidth: 22).foregroundStyle(.secondary)
      }
      Text(label)
    }
  }

  private var choice: some View {
    HStack(spacing: 8) {
      Text(title(selection)).fontWeight(.medium)
      Image(systemName: "chevron.up.chevron.down").font(.caption.bold())
    }.foregroundStyle(Ink.tint)
  }
}

struct SimulationPanel: View {
  @Binding var sample: Simulation
  @Environment(\.dynamicTypeSize) private var textSize

  var body: some View {
    VStack(spacing: 0) {
      ChoiceRow("Region", symbol: "globe", id: "region", selection: $sample.region) { $0.title }
      if sample.region.requestsSignal {
        Divider()
        ChoiceRow(
          "Response", symbol: "arrow.turn.down.left", id: "reply",
          selection: $sample.reply
        ) { $0.title }
      }
      if sample.usesAge {
        Divider()
        ageChoice
        if sample.age != .unknown {
          Toggle(isOn: $sample.confirmed) {
            Label("Age confirmed", systemImage: "checkmark.seal")
              .labelStyle(ControlLabel())
          }
          .tint(Ink.tint)
          .padding(.bottom, 12)
          .accessibilityIdentifier("confirmed")
        }
      }
    }
    .padding(.horizontal, 16)
    .panel()
  }

  @ViewBuilder private var ageChoice: some View {
    if textSize > .xLarge {
      ChoiceRow(
        "Age range", symbol: "person", id: "ageMenu",
        selection: $sample.age
      ) { $0.interval.group.label }
    } else {
      HStack(spacing: 5) {
        ForEach(SampleAge.allCases, id: \.self) { option in
          let selected = option == sample.age
          Button {
            sample.age = option
          } label: {
            Text(verbatim: option.shortLabel)
              .font(.subheadline.weight(.semibold))
              .lineLimit(1)
              .minimumScaleFactor(0.82)
              .foregroundStyle(selected ? Ink.navy : Color.primary)
              .frame(maxWidth: .infinity, minHeight: 44)
              .background(
                selected ? Ink.highlight : Color(uiColor: .tertiarySystemFill),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
          }
          .buttonStyle(.plain)
          .accessibilityLabel(option.interval.group.label)
          .accessibilityAddTraits(selected ? .isSelected : [])
          .accessibilityIdentifier("age.\(option.rawValue)")
        }
      }
      .padding(.vertical, 13)
    }
  }
}

private struct ControlLabel: LabelStyle {
  @Environment(\.dynamicTypeSize) private var textSize
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 10) {
      if !textSize.isAccessibilitySize {
        configuration.icon.frame(minWidth: 22).foregroundStyle(.secondary)
      }
      configuration.title
    }
  }
}

struct ApplePanel: View {
  let session: DemoSession

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Label("Apple check", systemImage: "apple.logo").font(.headline)
      if #available(iOS 26.4, *) {
        switch session.status {
        case .notChecked:
          Text(
            "This uses the Apple service on this device. The app only asks for an age range if Apple reports a requirement."
          )
          AppleAction(session: session, title: "Check with Apple")
        case .checking:
          Text("Waiting for Apple. This can take a moment.")
        case .unavailable, .failed:
          AgeVerificationUnavailableView(status: session.status)
          AppleAction(session: session, title: "Try again")
        case .notRequired:
          Text("Apple did not report a required age check. No age range was requested.")
          clearButton
        case .declined:
          Text("No age range was shared. The demo will not ask again automatically.")
          clearButton
        case .received:
          Text(
            "The age range came from the Apple API. A Sandbox Apple Account may return test data.")
          clearButton
        @unknown default:
          AgeVerificationUnavailableView()
          clearButton
        }
      } else {
        Text(
          "This check requires iOS or iPadOS 26.4 or later. Simulation is available on this device."
        )
      }
    }
    .font(.subheadline)
    .foregroundStyle(.secondary)
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(18)
    .panel()
  }

  private var clearButton: some View {
    Button("Clear result") { session.clearApple() }
      .buttonStyle(.bordered)
      .accessibilityIdentifier("clearApple")
  }
}

@available(iOS 26.4, *)
private struct AppleAction: View {
  let session: DemoSession
  let title: LocalizedStringKey
  @Environment(\.requestAgeRange) private var requestAgeRange

  var body: some View {
    Button {
      Task {
        await session.checkApple { manager, force in
          await manager.check(using: requestAgeRange, force: force)
        }
      }
    } label: {
      Text(title).frame(maxWidth: .infinity)
        .font(.headline)
        .foregroundStyle(Ink.navy)
    }
    .tint(Ink.highlight)
    .buttonStyle(.borderedProminent)
    .controlSize(.large)
    .accessibilityIdentifier("appleCheck")
  }
}
