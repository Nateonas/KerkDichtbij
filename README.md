# KerkDichtbij

KerkDichtbij is een Flutter-app voor [Kerkomroep](https://www.kerkomroep.nl/) en [Kerkdienstgemist](https://kerkdienstgemist.nl/). De app opent de websites in een WebView en bewaart pagina’s lokaal.

## Functionaliteit

- Startscreen voor Kerkomroep, Kerkdienstgemist en **Bewaarde pagina’s**.
- WebView voor live uitzendingen en archieven van beide websites.
- **Bewaarde pagina’s** wordt lokaal opgeslagen met `shared_preferences`.
- Pagina’s van beide websites kunnen worden bewaard; er worden geen inloggegevens opgeslagen.
- De bewaarde titel wordt gelezen uit de zichtbare paginatitel.
- Responsieve bediening voor telefoon, tablet en Android TV met aanraking, muis en D-pad.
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

## Versies en APK

Elk versie heeft het formaat `<major>.<minor>.<bugfixes>`. De APK-installatiebestand heet `KerkDichtbij v<versie>.apk` en wordt als release-bijlage zonder zip aangeleverd.

## Testen op een Android-tablet

1. Open de laatste release bij de repository.
2. Download `KerkDichtbij v<versie>.apk` direct op je tablet of computer.
3. Kopieer het APK-bestand naar je tablet als je het op je computer downloadt.
4. Sta op je tablet installaties van onbekende bronnen toe en open het APK-bestand.

## Android TV

Het Android-manifest bevat de Leanback-launcher en een optionele Leanback-feature. Op Android TV kunnen de pijltjes worden gebruikt om focus te verplaatsen en OK om een keuze te bevestigen. De back-knop keert terug naar het vorige scherm.

## Beperkingen

- De toegankelijkheid en mediaspeling van de website-inhoud hangt af van Kerkomroep en Kerkdienstgemist zelf. De app-shell is wel toegankelijk gemaakt.
- Privé- of beveiligde uitzendingen vereisen nog steeds autorisatie bij de website; bewaarde pagina’s omzeilen die autorisatie niet.
- Het iOS-project is gegenereerd, maar wordt op Linux niet gebouwd. Bouw en test iOS op een Mac met Xcode.
