# Store-Launch: Material und Checkliste

Stand: 10.12.2026. Die Anforderungen der Stores ändern sich oft. Vor dem Hochladen kurz in App Store Connect und der Play Console gegenprüfen.

## Inhalt

| Datei | Wofür |
|---|---|
| `texte-de.md`, `texte-en.md` | Name, Untertitel, Kurzbeschreibung, Beschreibung, Schlüsselwörter, Kategorie für beide Stores |
| `screenshots/` | Fertige Screenshots in den geforderten Größen (siehe unten) |
| `../site/datenschutz/index.html` | Datenschutzerklärung Deutsch |
| `../site/privacy/index.html` | Datenschutzerklärung Englisch |
| Abschnitte unten | Antworten für Altersfreigabe, Datensicherheit, App-Datenschutz, Impressum und offene Punkte im Code |

## Was die App heute an Daten verarbeitet

Geprüft im Code (Stand dieses Branches):

- `scripts/GameSettings.gd` schreibt als einzige Stelle in `user://settings.cfg`: Sound an/aus, gewählte Stufe, Größe des eigenen Felds, Bestzeiten. Nichts davon wird übertragen.
- Es gibt keine Netzwerkzugriffe (kein `HTTPRequest`, keine Analyse, kein Plugin).
- `scripts/Cell.gd` nutzt `Input.vibrate_handheld()` beim langen Druck.

Sobald AdMob eingebaut ist, ändert sich das. Die Datenschutzerklärung und die Fragebögen unten gehen schon von AdMob aus. Wenn du **ohne Werbung** startest, lösch Abschnitt 4 der Datenschutzerklärung und beantworte die Fragebögen mit „keine Daten erhoben“ und „keine Werbung“.

## Screenshots

Gerendert aus dem echten Spiel mit Godot 4.7, jeweils 5 Stück: Hauptmenü, laufende Partie (Mittel), schwere Partie mit Flaggen-Modus, Sieg mit neuer Bestzeit, eigenes Spielfeld. PNG ohne Alphakanal.

| Ordner | Größe | Store-Anforderung |
|---|---|---|
| `app-store-iphone-6.9` | 1320 × 2868 | iPhone 6,9" (reicht für alle iPhones, Apple skaliert herunter) |
| `app-store-iphone-6.5` | 1284 × 2778 | iPhone 6,5", nur falls App Store Connect sie zusätzlich verlangt |
| `app-store-ipad-13` | 2064 × 2752 | iPad 13", Pflicht weil die App auf dem iPad läuft |
| `google-play-phone` | 1080 × 1920 | Telefon, 2 bis 8 Stück, 9:16 |
| `google-play-tablet` | 1440 × 2560 | Tablet 7" und 10", mind. 4 Stück, 9:16, Seiten ≥ 1080 px |
| `google-play-grafiken` | 1024 × 500 und 512 × 512 | Feature-Grafik (Pflicht) und App-Icon für Google Play |

Hinweise:

- Die Screenshots zeigen die App ohne Statusleiste. Das ist erlaubt. Werbung ist darauf nicht zu sehen. Das ist in Ordnung, solange die Screenshots das Spiel zeigen.
- Auf dem iPad wirkt das Hauptmenü klein in der Mitte. So sieht die App dort im Moment wirklich aus. Wenn du das ändern willst, wäre das eine eigene Layout-Änderung.
- Die Spieltexte sind Englisch, deshalb sind es auch die Screenshots. Für die deutsche Store-Seite kannst du dieselben verwenden.

## Datenschutzerklärung hosten

Die Seiten liegen in `site/`. Der Web-Workflow veröffentlicht bisher nur `build/web` auf GitHub Pages. Damit die Seiten unter

- `https://bstyy.github.io/mine-puzzle/datenschutz/`
- `https://bstyy.github.io/mine-puzzle/privacy/`

erreichbar sind, muss der Workflow `site/` mit in den Pages-Ordner kopieren. Diese Änderung ist noch nicht gemacht.

**Vor dem Veröffentlichen ausfüllen** (rot markiert): Name, Anschrift, E-Mail, Datum, zuständige Datenschutzbehörde, Name des Menüpunkts für die Datenschutz-Einstellungen, und den Absatz zum Kauf löschen oder behalten. Lass die fertige Fassung, wenn möglich, einmal juristisch gegenlesen.

## Impressum

Mit Werbung gilt die App als geschäftsmäßiges Angebot, dann brauchst du ein Impressum nach § 5 DDG (früher TMG). Es muss in der App-Beschreibung oder über einen Link leicht erreichbar sein, zum Beispiel als dritte Seite in `site/impressum/`. Inhalt:

- vollständiger Vor- und Nachname,
- ladungsfähige Anschrift (keine Postfachadresse),
- E-Mail-Adresse und ein zweiter schneller Kontaktweg (Telefonnummer oder Kontaktformular),
- Umsatzsteuer-ID, falls vorhanden,
- falls du ein Gewerbe angemeldet hast oder eine Firma nutzt: deren Name, Rechtsform und Registerangaben.

Dazu passend: Beide Stores fragen nach dem EU Digital Services Act, ob du „Händler“ (Trader) bist. Mit Werbeeinnahmen bist du das in der Regel. Apple und Google zeigen dann Name, Anschrift, Telefon und E-Mail öffentlich auf der Store-Seite an. Wer seine Privatadresse nicht zeigen will, nutzt oft eine Geschäftsadresse oder einen Impressum-Service.

## Fragebögen

### Apple: Altersfreigabe

Alle Inhaltsfragen mit **Keine / Nein** beantworten (keine Gewalt, kein Glücksspiel, keine Lootboxen, kein Chat, kein User-Content, kein freier Webzugriff). Unter „Funktionen“ bei **Werbung: Ja**, sobald AdMob drin ist. Erwartete Einstufung: **4+**.

In AdMob die maximale Altersfreigabe der Anzeigen auf **G** oder **PG** stellen, damit die Werbung zur Freigabe passt.

### Google Play: Altersfreigabe (IARC)

- Kategorie: Spiel.
- Gewalt, Angst, Sexualität, Sprache, Drogen, Glücksspiel: jeweils **Nein**. Explodierende Minen sind nur ein Symbol, keine Gewaltdarstellung.
- Interaktion zwischen Nutzern, Teilen von Standort, digitale Käufe: **Nein**. Bei einem Kauf zum Entfernen der Werbung: digitale Käufe **Ja**.
- Erwartete Einstufung: **PEGI 3**, **USK 0**, ggf. mit dem Hinweis „In-Game-Käufe“.

### Google Play: Zielgruppe und Werbung

- **Zielgruppe:** „13 bis 15“, „16 bis 17“ und „18 und älter“. Nicht unter 13 wählen. Sonst gilt die Familien-Richtlinie mit strengeren Regeln für Werbung.
- **Enthält Werbung:** Ja.
- **Werbe-ID:** Ja, für Werbung. Das Google Mobile Ads SDK fügt die Berechtigung `AD_ID` automatisch hinzu.

### Google Play: Datensicherheit (mit AdMob)

Nach den Angaben von Google zum Mobile Ads SDK:

| Datentyp | Erhoben | Weitergegeben | Zweck |
|---|---|---|---|
| Standort › Ungefährer Standort (über IP) | Ja | Ja | Werbung, Analyse, Betrugsprävention |
| App-Aktivität › App-Interaktionen | Ja | Ja | Werbung, Analyse |
| App-Info und Leistung › Absturzprotokolle, Diagnose | Ja | Ja | Analyse, Betrugsprävention |
| Geräte- oder andere IDs | Ja | Ja | Werbung, Analyse, Betrugsprävention |

- Daten werden bei der Übertragung verschlüsselt: **Ja** (TLS).
- Nutzer können die Löschung beantragen: **Nein**, wir speichern selbst nichts. Die Werbe-ID kann man in Android zurücksetzen oder löschen.
- Erhebung ist erforderlich oder optional: **Optional** bei personalisierter Werbung (Einwilligung).
- Einstellungen und Bestzeiten bleiben auf dem Gerät, die müssen nicht angegeben werden.

Ohne AdMob: „Die App erhebt oder teilt keine Nutzerdaten“.

### Apple: App-Datenschutz (mit AdMob)

| Datentyp | Zweck | Mit der Person verknüpft | Für Tracking |
|---|---|---|---|
| Kennungen › Geräte-ID | Werbung durch Dritte, Analyse | Nein | Ja, wenn die Person ATT erlaubt |
| Standort › Ungefährer Standort | Werbung durch Dritte, Analyse | Nein | Ja |
| Nutzungsdaten › Produktinteraktion | Werbung durch Dritte, Analyse | Nein | Ja |
| Nutzungsdaten › Werbedaten | Werbung durch Dritte, Analyse | Nein | Ja |
| Diagnose › Absturzdaten, Leistungsdaten | Analyse, App-Funktionalität | Nein | Nein |

Vor dem Absenden mit dem Privacy Manifest des eingebauten SDKs abgleichen. Xcode erzeugt beim Archivieren einen Privacy Report.

## Offene Punkte im Code und in der Konfiguration

Noch nicht gemacht, weil sie Code oder Konfiguration ändern:

1. **Vibration unter Android:** Im Android-Export ist die Berechtigung `VIBRATE` nicht gesetzt. Ohne sie vibriert das Gerät beim langen Druck nicht. In `export_presets.cfg` unter `[preset.1.options]` `permissions/vibrate=true` setzen.
2. **AdMob einbauen:** Godot-Plugin für Android und iOS, AdMob-App-IDs, Anzeigenblöcke.
3. **Einwilligung:** Google UMP-Dialog beim Start, vor der ersten Anzeige. Dazu ein Menüpunkt in den Einstellungen, der den Dialog wieder öffnet (Pflicht für den Widerruf).
4. **iOS-Tracking-Abfrage:** `NSUserTrackingUsageDescription` mit einem kurzen Text, z. B. „Damit wir dir passendere Werbung zeigen können.“, plus die `SKAdNetworkItems` von Google in der Info.plist.
5. **app-ads.txt:** AdMob verlangt sie im Hauptverzeichnis der Website, die im Store als Entwickler-Website eingetragen ist. Bei `bstyy.github.io/mine-puzzle` müsste sie unter `bstyy.github.io/app-ads.txt` liegen, also in einem eigenen Repo `Bstyy/bstyy.github.io`.
6. **Pages-Workflow:** `site/` mit veröffentlichen (siehe oben).

## Weitere Schritte vor dem Launch

- Google Play, privates Konto: geschlossener Test mit **mindestens 12 Testern, die 14 Tage am Stück** dabei sind. Erst danach lässt sich Produktionszugang beantragen.
- Android: App Bundle (`.aab`) statt APK hochladen, Upload-Schlüssel sicher aufbewahren, Play App Signing aktivieren.
- iOS: Build mit Xcode auf einem Mac, Test über TestFlight, Team-ID in `export_presets.cfg` eintragen.
- Auf echten Geräten prüfen: Notch, Gestenleiste, Vibration, Werbung und Einwilligungsdialog.

## Quellen

- [App Store Connect: Screenshot-Spezifikationen](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)
- [App Store Connect: Altersfreigaben](https://developer.apple.com/help/app-store-connect/reference/age-ratings)
- [Google Play: Grafiken und Screenshots](https://support.google.com/googleplay/android-developer/answer/9866151)
- [Google Play: Testanforderungen für neue private Konten](https://support.google.com/googleplay/android-developer/answer/14151465)
- [AdMob: Angaben für die Datensicherheit in Google Play](https://developers.google.com/admob/android/privacy/play-data-disclosure)
- [AdMob: Angaben für den App Store](https://developers.google.com/admob/ios/privacy/data-disclosure)
