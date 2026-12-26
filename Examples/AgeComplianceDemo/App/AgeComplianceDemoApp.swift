import ApptheismAgeCompliance
import SwiftUI

@main
struct AgeComplianceDemoApp: App {
  var body: some Scene {
    WindowGroup { Dashboard() }
  }
}

enum Ink {
  static let navy = Color(red: 0.075, green: 0.117, blue: 0.20)
  static let gold = Color(red: 1.0, green: 0.71, blue: 0.32)
  static let tint = Color(
    uiColor: UIColor { style in
      style.userInterfaceStyle == .dark
        ? UIColor(red: 1, green: 0.72, blue: 0.36, alpha: 1)
        : UIColor(red: 0.10, green: 0.22, blue: 0.4, alpha: 1)
    })
}

extension View {
  func panel() -> some View {
    self.background(
      Color(uiColor: .secondarySystemGroupedBackground),
      in: RoundedRectangle(cornerRadius: 22, style: .continuous))
  }
}

struct Dashboard: View {
  @State private var session = DemoSession()
  @State private var showingInfo = false
  @Environment(\.dynamicTypeSize) private var textSize
  @Environment(\.scenePhase) private var phase

  var body: some View {
    GeometryReader { area in
      let wide = area.size.width >= 730 && textSize <= .xxLarge
      let columns =
        wide
        ? AnyLayout(HStackLayout(alignment: .top, spacing: 22))
        : AnyLayout(VStackLayout(alignment: .leading, spacing: 20))
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          HStack {
            Text("Age check")
              .font(textSize.isAccessibilitySize ? .title2.bold() : .largeTitle.bold())
              .minimumScaleFactor(0.8)
              .accessibilityAddTraits(.isHeader)
            Spacer()
            Button {
              showingInfo = true
            } label: {
              Image(systemName: "info.circle")
                .font(.title2)
                .frame(width: 44, height: 44)
            }
            .accessibilityLabel("About this demo")
            .accessibilityIdentifier("info")
          }
          sourceControl
          ProfileBanner(session: session, showSymbol: area.size.width >= 360 && textSize <= .xLarge)
          columns {
            VStack(alignment: .leading, spacing: 16) {
              if session.profile.supportsMinimum {
                ChoiceRow(
                  "Minimum age", symbol: "gamecontroller", id: "minimum",
                  selection: $session.minimum, title: { $0.title }
                )
                .padding(.horizontal, 16).panel()
              }
              if session.source == .simulation {
                SimulationPanel(sample: $session.simulation)
              } else {
                ApplePanel(session: session)
              }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: 16) {
              ResultsView(session: session)
              CheckDetails(session: session)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
          }
        }
        .padding(.horizontal, wide ? 28 : 18)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .frame(maxWidth: wide ? 1020 : 590)
        .frame(maxWidth: .infinity)
      }
    }
    .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
    .tint(Ink.tint)
    .overlay {
      if phase == .background && session.source == .apple {
        Ink.navy.ignoresSafeArea().overlay {
          Image(systemName: "checkmark.shield.fill").font(.largeTitle).foregroundStyle(Ink.gold)
        }
      }
    }
    .sheet(isPresented: $showingInfo) { InformationView() }
    .task(id: session.source == .simulation ? session.simulation : nil) {
      await session.applySimulation()
    }
  }

  @ViewBuilder private var sourceControl: some View {
    if textSize.isAccessibilitySize {
      ChoiceRow("Source", symbol: "switch.2", id: "source", selection: $session.source) {
        $0 == .simulation ? String(localized: "Simulation") : String(localized: "Apple check")
      }.padding(.horizontal, 16).panel()
    } else {
      Picker("Source", selection: $session.source) {
        Text("Simulation").tag(Source.simulation)
        Text("Apple check").tag(Source.apple)
      }
      .pickerStyle(.segmented)
      .accessibilityIdentifier("source")
    }
  }
}

struct ProfileBanner: View {
  @Bindable var session: DemoSession
  let showSymbol: Bool
  @Environment(\.dynamicTypeSize) private var textSize
  @ScaledMetric(relativeTo: .title) private var iconSize: CGFloat = 50

  var body: some View {
    let total = session.results.count
    let count = session.results.filter(\.allowed).count
    let pending = session.status == .notChecked || session.status == .checking
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 10) {
        Menu {
          Picker("App profile", selection: $session.profile) {
            ForEach(Profile.allCases, id: \.self) { item in
              Label(item.name, systemImage: item.symbol).tag(item)
            }
          }
        } label: {
          HStack(spacing: 12) {
            if showSymbol {
              Image(systemName: session.profile.symbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Ink.navy)
                .frame(width: iconSize, height: iconSize)
                .background(Ink.gold, in: RoundedRectangle(cornerRadius: 15))
            }
            VStack(alignment: .leading, spacing: 3) {
              Text("App profile")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.78))
              HStack(spacing: 7) {
                Text(session.profile.name).font(.title2.bold()).minimumScaleFactor(0.85)
                Image(systemName: "chevron.up.chevron.down").font(.caption.bold())
              }.foregroundStyle(.white)
            }
            Spacer(minLength: 0)
          }
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("App profile")
        .accessibilityValue(session.profile.name)
        .accessibilityIdentifier("profile")

        if !textSize.isAccessibilitySize {
          ProgressRing(count: count, total: total, pending: pending)
        }
      }
      if textSize.isAccessibilitySize && !pending {
        Text("\(count) of \(total) allowed").foregroundStyle(.white)
      }
      Rectangle().fill(.white.opacity(0.18)).frame(height: 1)
      HStack(spacing: 9) {
        if session.status == .checking {
          ProgressView().tint(Ink.gold)
        } else {
          Image(systemName: session.status.symbol).foregroundStyle(Ink.gold)
        }
        Text(session.status.summary)
          .font(.subheadline.weight(.medium)).foregroundStyle(.white)
          .accessibilityIdentifier("status")
      }
    }
    .padding(.horizontal, 20).padding(.vertical, 16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      LinearGradient(
        colors: [Color(red: 0.135, green: 0.21, blue: 0.32), Ink.navy],
        startPoint: .topLeading, endPoint: .bottomTrailing),
      in: RoundedRectangle(cornerRadius: 23, style: .continuous)
    )
  }
}

private struct ProgressRing: View {
  let count: Int
  let total: Int
  let pending: Bool
  @ScaledMetric(relativeTo: .body) private var size: CGFloat = 67

  var body: some View {
    ZStack {
      Circle().stroke(.white.opacity(0.19), lineWidth: 4)
      Circle()
        .trim(from: 0, to: pending || total == 0 ? 0 : CGFloat(count) / CGFloat(total))
        .stroke(Ink.gold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
        .rotationEffect(.degrees(-90))
      VStack(spacing: 0) {
        Text(verbatim: pending ? "–" : "\(count)/\(total)")
          .font(.headline.monospacedDigit())
        Text("allowed").font(.caption2.weight(.medium))
      }.foregroundStyle(.white)
    }
    .frame(width: size, height: size)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(
      pending ? String(localized: "Pending") : String(localized: "\(count) of \(total) allowed")
    )
    .accessibilityIdentifier("count")
  }
}
