# ApptheismAgeCompliance

[![Swift-Versionen](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fapptheism%2Fage-compliance%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/apptheism/age-compliance)
[![Plattformen](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fapptheism%2Fage-compliance%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/apptheism/age-compliance)

**Apples Altersgruppen in SwiftUI für iPhone, iPad und Mac.** Das kostenlose Swift-Package prüft Apples regionale Anforderungen. Es fragt eine Altersgruppe nur ab, wenn Apple diese Anforderung meldet. Die App entscheidet, wie sie mit dem Ergebnis umgeht.

[English](README.md) · [Website](https://apptheism.github.io/age-compliance/de/) · [Technische Anleitung](Integration.md) · [Lizenz](LICENSE)

## Über den Swift Package Manager installieren

In Xcode **File → Add Package Dependencies** wählen und diese Adresse einfügen.

```text
https://github.com/apptheism/age-compliance.git
```

Unter **Exact Version** `0.2.0-beta.2` wählen und das Produkt `ApptheismAgeCompliance` zum App-Target hinzufügen. Für den Apple-Dienst unter **Signing & Capabilities** die Capability **Declared Age Range** aktivieren. Das [Entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.declared-age-range) in der signierten App prüfen.

```swift
import SwiftUI
import ApptheismAgeCompliance

struct Mediathek: View {
    @State private var alter = AgeComplianceManager()

    var body: some View {
        Text("Mediathek")
            .ageCompliance(alter)
    }
}
```

`alter.result` liefert Status und weitere Anforderungen gemeinsam. Pro Kontositzung einen Manager für alle Fenster verwenden. Bei Kontowechsel sofort `alter.invalidate()` aufrufen. Vor dem Einsatz klären, wann eine Abfrage zulässig und erforderlich ist.

## Was in der App passiert

- Die Hauptansicht bleibt bedienbar. Bei Bedarf kann ein Apple-Dialog erscheinen. Standardmäßig gibt es keine Altersgrenzen für Funktionen, Käufe oder Abonnements.
- Eine abgelehnte, fehlende oder nicht erforderliche Abfrage belegt keine Volljährigkeit. [Optionale Regeln](Integration.md#protect-a-single-feature) können einzelne Funktionen sperren, während andere verfügbar bleiben.
- Das SDK hält Ergebnisse im Arbeitsspeicher. Es enthält kein Tracking, keine Analyse und keinen eigenen Server. Apple-Dienste können eine Netzwerkverbindung benötigen.

## Demo ausprobieren

[Demo und SDK laden](https://github.com/apptheism/age-compliance/releases/download/0.2.0-beta.2/ApptheismAgeCompliance-0.2.0-beta.2.zip) und entpacken oder dieses Repository klonen. In Xcode `Examples/AgeComplianceDemo/AgeComplianceDemo.xcodeproj` öffnen, einen iOS-Simulator auswählen und mit ⌘R starten. ⌘U führt die Tests aus.

In der **Fotobearbeitung** erlaubt die simulierte Gruppe 13–15 den Foto-Upload. Die KI-Verarbeitung bleibt gesperrt. Zum Vergleich einen Netzwerkfehler, eine Ablehnung oder ein älteres System wählen. Alle vier Profile nutzen frei gewählte Beispielregeln. Die Demo löst weder Käufe noch Uploads aus. Für die Simulation sind kein Apple-Konto und kein Entwicklerteam erforderlich.

## Systeme und Nutzungsrechte

- iOS und iPadOS ab 18, macOS ab 15. Gebaut mit Xcode 27.3. Vor Systemversion 26.4 ruft der Adapter keine Altersgruppe ab. Die [Versionstabelle](Integration.md#apple-adapter-and-deployment) erklärt die Unterschiede.
- Kostenlos für private und kommerzielle Apps, ohne Lizenzschlüssel oder Registrierung. Die Bibliothek liegt als kompiliertes XCFramework vor. Der Beispielcode darf angepasst werden. Siehe [Lizenz](LICENSE).
- Diese Beta hat keine Herausgebersignatur. Unter [Downloads](https://github.com/apptheism/age-compliance/releases/tag/0.2.0-beta.2) stehen SHA-256-Prüfsummen bereit. Vor dem Einsatz den Apple-Dienst mit einem [Sandbox Apple Account](https://developer.apple.com/documentation/storekit/testing-age-assurance-in-sandbox) prüfen.

Käufe, Einwilligungen, wesentliche Änderungen und serverseitige Berechtigungen bleiben Aufgabe der App. Die Integration allein garantiert keine Rechtskonformität.

Bei einer [Fehlermeldung](https://github.com/apptheism/age-compliance/issues) bitte SDK-Version, Xcode-Version und einen simulierten Fall angeben. Echte Altersangaben und Kontodaten weglassen.
