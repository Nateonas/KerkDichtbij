# KerkDichtbij

KerkDichtbij is een Flutter-app voor [Kerkomroep](https://www.kerkomroep.nl/) en [Kerkdienstgemist](https://kerkdienstgemist.nl/). De app opent de websites in een WebView en bewaart favoriete kerkpagina’s lokaal.

## Functionaliteit

- Startscreen voor Kerkomroep, Kerkdienstgemist en **Mijn kerken**.
- WebView voor live uitzendingen en archieven van beide websites.
- **Mijn kerken** wordt lokaal opgeslagen met `shared_preferences`.
- Alleen openbare kerkpagina’s kunnen worden bewaard; er worden geen inloggegevens opgeslagen.
- Responsieve bediening voor telefoon, tablet en Android TV met aanraken, muis en D-pad.
- Toegankelijke knoppen met grote doelgebieden, hoge contrastfocus, semantics en ondersteuning voor VoiceOver/TalkBack.

## Starten

```bash
flutter pub get
flutter run
```

## Controles

```bash
flutter analyze
flutter test
```

## Testen op een Android-tablet

1. Open de laatste Flutter CI-run van PR #1.
2. Download bij **Artifacts** het bestand `kerk-dichtbij-debug-apk`.
3. Pak het archief uit en kopieer `app-debug.apk` naar je tablet.
4. Sta op je tablet installaties van onbekende bronnen toe en open het APK-bestand.

## Android TV

Het Android-manifest bevat de Leanback-launcher en een optionele Leanback-feature. Op Android TV kunnen de pijltjes worden gebruikt om focus te verplaatsen en OK om een keuze te bevestigen. De back-knop keert terug naar het vorige scherm.

## Beperkingen

- De toegankelijkheid en mediaspeling van de website-inhoud hangt af van Kerkomroep en Kerkdienstgemist zelf. De app-shell is wel toegankelijk gemaakt.
- Privé- of beveiligde uitzendingen vereisen nog steeds autorisatie bij de website; lokale favorieten omzeilen die autorisatie niet.
- Het iOS-project is gegenereerd, maar wordt op Linux niet gebouwd. Bouw en test iOS op een Mac met Xcode.
