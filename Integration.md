# Integration and testing

[Quick start](README.md) · [Deutsch](README.de.md)

## Swift Package Manager

For a Swift package, add `.package(url: "https://github.com/apptheism/age-compliance.git", exact: "0.2.0-beta.2")` to the package dependencies. Add `.product(name: "ApptheismAgeCompliance", package: "age-compliance")` to the target dependencies.

For an offline installation unzip the complete developer package. In Xcode choose **File → Add Package Dependencies → Add Local** and select the folder containing `Package.swift`. Use a single installation method per project.

## Read the result

An `AgeComplianceManager` runs on the main actor. Mount `.ageCompliance(age)` once per scene and share the manager across windows in the same session. Use `age.result` for an immutable snapshot. The set in `result.requirements` can change even if `result.status` does not.

| Status | Meaning | Recommended handling |
| --- | --- | --- |
| `.notChecked`, `.checking` | No current answer | Keep independent features available. Wait before protected actions. |
| `.notRequired` | No regional age-range requirement reported | Check other requirements separately. No age was established. |
| `.received(signal)` | A range was returned | Check the actual bounds, confirmation and relevant controls. |
| `.declined` | Sharing or onboarding was declined | Respect the choice. Avoid automatic retries. |
| `.unavailable` | System support or evidence was insufficient | Keep features that require proof restricted. |
| `.failed(reason)` | Network, account, request or service error | Offer a deliberate retry for a temporary failure. |

Check `.parentalConsentForSignificantUpdate` and `.adultNoticeForSignificantUpdate` independently. The app determines whether a release is significant and handles notification or consent. Investigate `.unrecognized` before relying on an incomplete assessment. An empty set can also mean a request failed.

## Protect a single feature

This example requires a lower bound of 16 for uploads. The threshold is illustrative. Only configure rules the product needs.

```swift
import SwiftUI
import ApptheismAgeCompliance

struct Editor: View {
    @State private var age = AgeComplianceManager(
        configuration: .init(rules: [.photoUpload: .minimum(16)])
    )
    let upload: () -> Void

    var body: some View {
        VStack {
            Text("Local editor")
            AgeRestrictedFeatureView(.photoUpload, manager: age) {
                Button("Upload") {
                    guard age.allows(.photoUpload) else { return }
                    upload()
                }
            }
        }
        .ageCompliance(age)
    }
}
```

- `decision(for:)` explains each result. Only `.allowed` passes. A feature with no rule yields `.unconfigured` and `allows` returns false. The SDK never intercepts other app actions.
- `.unrestricted` and `.blocked` are explicit age-policy choices. For `.socialFeatures` the manager also requires an age signal with no reported communication limit. Independently enforce applicable system controls.
- `.minimum(18, confirmed: true)` requires both a sufficient lower bound and confirmation. `.adultOnly` checks the lower bound alone. `age.evaluate(.minimum(16))` evaluates a custom action without a feature identifier.
- `.groups([.age16to17, .adult])` requires an unambiguous group. A range of 13–17 satisfies a minimum of 13 but does not fit a single group. Missing-signal exceptions require an explicit `allowWithoutSignal` selection and never apply during a pending check.
- The default request thresholds are 13, 16 and 18. Supply `AgeGates` in the configuration to choose one to three increasing thresholds. Changing a rule does not change the requested thresholds. Apple may return different bounds.
- Check every route into a protected operation, including deep links and deferred jobs. Guard server endpoints independently. A local decision is not a trusted server credential.

## Manual checks and lifecycle

For user-initiated checks, see `Examples/AgeComplianceDemo/App/Controls.swift`. On iOS/iPadOS and macOS 26+ import `DeclaredAgeRange`, read `@Environment(\.requestAgeRange)` in a SwiftUI view and call `await age.check(using: requestAgeRange)`. Choose either automatic or manual presentation at a given entry point. The manager joins concurrent requests.

Successful range and no-requirement results expire after an hour by default. Set `cacheLifetime` between one second and 24 hours. An active automatic check refreshes after expiry. Declines, failures and unavailable results remain until invalidation or an explicit forced check. Use `force: true` for a deliberate retry after a transient failure.

Invalidate immediately on logout, account changes or known revocation. A pending response from the previous session will be ignored. The app handles changes to an Apple Account, consent and server-side rights. Remove the modifier before clearing a session that must stay inactive.

## Apple adapter and deployment

The adapter uses the system's [regional features](https://developer.apple.com/documentation/declaredagerange/agerangeservice/requiredregulatoryfeatures). The table describes this SDK's behavior. Treat the current [Apple rollout](https://developer.apple.com/support/age-assurance/) and each app's obligations as separate checks.

| iOS, iPadOS and macOS version | Adapter behavior |
| --- | --- |
| iOS/iPadOS 18 or macOS 15 through 26.3 | No age-range request. Regional evidence is insufficient. |
| 26.4+ | Only `.declaredAgeRangeRequired` triggers the [system action](https://developer.apple.com/documentation/declaredagerange/requesting-people-share-their-age-range-with-your-app). |
| 26.5+ | Only Apple's `.confirmed` declaration sets `signal.confirmed`. |
| 27.3+ | The adapter accepts a conclusive negative regional result. Earlier systems return `.unavailable` when no age requirement is reported. |

A conflict between positive eligibility and an empty set of flags remains unavailable. The adapter checks specific flags even when general eligibility is false. It never uses IP, location or storefront guesses.

## Tests and privacy

1. Run the demo tests with ⌘U. `PublicAPITests.swift` shows how to inject an `AgeSignalProvider` for deterministic checks. Keep simulation code out of production flows.
2. On a dedicated test device choose a unique bundle identifier and a signing team. Verify the app's Declared Age Range entitlement. Follow [Apple's sandbox instructions](https://developer.apple.com/documentation/storekit/testing-age-assurance-in-sandbox) using a Sandbox Apple Account. Choose **Apple check** in the demo and use the explicit check button. Clear the result between scenarios.
3. Exercise refusals, account changes, unavailable services, expiry, communication limits, update flags and revoked consent. Test each supported platform and relevant OS version before shipping.

The SDK keeps the status and requirements in process memory. It has no analytics, persistent store or backend. Apple services may use the network. A [privacy manifest](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files) ships inside each framework. Review app-level data handling independently. Avoid logging ranges or sending them to analytics.

## Updating

For a Git dependency, update the exact version, resolve packages and commit the app's updated `Package.resolved`. For a local installation, replace the whole extracted folder at the same path. Test and rebuild the app. An SDK update takes effect when the app ships. See [VERSION](VERSION) for the exact build and [LICENSE](LICENSE) for usage rights.
