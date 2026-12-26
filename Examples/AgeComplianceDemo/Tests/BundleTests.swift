import ApptheismAgeCompliance
import Foundation
import Testing

@Test func frameworkContainsLocalizedUIAndPrivacyManifest() throws {
  let bundle = try #require(Bundle(identifier: "de.apptheism.sdk.AgeCompliance"))
  #expect(bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
  for (locale, retry) in [("de", "Erneut versuchen"), ("en", "Try again")] {
    let url = try #require(
      bundle.url(
        forResource: "Localizable", withExtension: "strings", subdirectory: nil,
        localization: locale))
    let values = try PropertyListDecoder().decode(
      [String: String].self, from: Data(contentsOf: url))
    #expect(values["retry"] == retry)
  }
}
