# ApptheismAgeCompliance

[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fapptheism%2Fage-compliance%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/apptheism/age-compliance)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fapptheism%2Fage-compliance%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/apptheism/age-compliance)

**Apple age ranges in SwiftUI for iPhone, iPad and Mac.** This free Swift package checks Apple's regional requirements, requests a range only when Apple reports that requirement and lets the app decide what to do next.

[Deutsch](README.de.md) · [Website](https://apptheism.github.io/age-compliance/) · [Integration guide](Integration.md) · [License](LICENSE)

## Install with Swift Package Manager

In Xcode, choose **File → Add Package Dependencies** and paste this URL.

```text
https://github.com/apptheism/age-compliance.git
```

Choose **Exact Version** `0.2.0-beta.2` and add `ApptheismAgeCompliance` to the app target. Enable **Declared Age Range** in **Signing & Capabilities** for Apple service requests. Verify the [entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.declared-age-range) in the signed app.

```swift
import SwiftUI
import ApptheismAgeCompliance

struct LibraryRoot: View {
    @State private var age = AgeComplianceManager()

    var body: some View {
        Text("Library")
            .ageCompliance(age)
    }
}
```

Read `age.result` for the status and regulatory flags. Share one manager per account session across windows. Call `age.invalidate()` on account changes. Only request an age range where lawful.

## What happens in the app

- The modifier leaves content interactive. It may present Apple's system prompt when a range is required. The default configuration imposes no age limits on features, purchases or subscriptions.
- A declined, missing or unnecessary age signal never proves adulthood. [Optional feature rules](Integration.md#protect-a-single-feature) can restrict individual actions while keeping others available.
- The SDK stores results in memory and has no tracking, analytics or backend. Apple services may use the network.

## Run the demo

[Download the demo and SDK](https://github.com/apptheism/age-compliance/releases/download/0.2.0-beta.2/ApptheismAgeCompliance-0.2.0-beta.2.zip) or clone this repository. Open `Examples/AgeComplianceDemo/AgeComplianceDemo.xcodeproj` in Xcode. Select an iOS simulator and press ⌘R. Press ⌘U for the tests.

In **Photo editor**, the simulated 13–15 group can upload a photo while AI processing stays restricted. Switch to a network error, declined sharing or an older system. All four example profiles use illustrative rules. The demo never uploads files or makes purchases. Simulation needs no Apple account or signing team.

## Compatibility and license

- iOS and iPadOS 18+, macOS 15+. Built with Xcode 27.3. On systems before 26.4 the adapter returns no age signal. See the [version table](Integration.md#apple-adapter-and-deployment).
- Free for commercial and noncommercial apps. No key or registration. The SDK ships as a compiled XCFramework. The example code is editable. See [LICENSE](LICENSE).
- This beta ships without a publisher signature. [Release downloads](https://github.com/apptheism/age-compliance/releases/tag/0.2.0-beta.2) include SHA-256 checksums. Test the Apple service with a [Sandbox Apple Account](https://developer.apple.com/documentation/storekit/testing-age-assurance-in-sandbox) before deployment.

The host app remains responsible for authorization, purchases, consent, significant changes and server enforcement. Integration alone does not guarantee legal compliance.

[Report a problem](https://github.com/apptheism/age-compliance/issues) with the SDK version, Xcode version and a simulated case. Omit real age information and account details.
