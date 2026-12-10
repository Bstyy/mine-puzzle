# MinePuzzle

Ein Minesweeper-artiges Puzzlespiel für Smartphones und Tablets, gebaut mit Godot 4.7.

## Steuerung

- **Kurzer Tipp / Linksklick:** Feld aufdecken
- **Langer Druck (0,3 s) / Rechtsklick:** Flagge setzen oder entfernen
- **Flaggen-Modus** (Flaggen-Button oben): Tipp setzt Flaggen, langer Druck deckt auf

## Projektstruktur

- `scenes/` – Hauptmenü (`menu.tscn`), Spiel (`main.tscn`), Einstellungen (`settings.tscn`), Lizenzen (`licenses.tscn`), Spielfeld-Zelle (`cell.tscn`)
- `scripts/` – Spiellogik (`Board.gd`, `Cell.gd`), Menüs, `SafeAreaContainer.gd` für Notch/Safe Area
- `scripts/Ads.gd` + `scripts/AdConfig.gd` – Werbung über AdMob (Einwilligung, Interstitials), alle IDs und Einstellungen in `AdConfig.gd`
- `addons/admob/` – AdMob-Plugin von Poing Studios (v5.1.0, MIT)
- `shaders/` – Hintergrundverlauf
- `assets/` – Icons (Tabler, Lucide, Siemens iX) und Sounds (Kenney, CC0), siehe `CREDITS.md`

## Starten

Projekt im Godot Project Manager über **Import** → `project.godot` öffnen und mit F5 starten.

## Werbung

Die App zeigt nach jeder dritten beendeten Runde (frühestens alle 2 Minuten) ein Vollbild-Interstitial, und zwar erst, wenn man im Ergebnis-Fenster „Play again“ oder „Back to Menu“ tippt. Vorher fragt Googles Einwilligungsbanner (UMP) nach der Zustimmung. Unter **Settings → Privacy Options** lässt sie sich jederzeit ändern.

Bis zum Start laufen nur **Googles Test-Anzeigen** (`USE_TEST_ADS = true` in `scripts/AdConfig.gd`). Im Godot-Editor erscheinen Platzhalter, im Web und auf dem Desktop gar keine Werbung.

### Einmalig im Editor einrichten

1. Projekt öffnen. Das Plugin **AdMob** ist unter Projekt → Projekteinstellungen → Plugins schon aktiviert.
2. **Projekt → Werkzeuge → AdMob Manager → Android → Download & Install** und dasselbe für **iOS**. Das lädt die nativen Bibliotheken nach `addons/admob/android/bin` und `addons/admob/ios/bin` (nicht im Git).
3. **Projekt → Android-Build-Vorlage installieren**. Das legt den Ordner `android/` an (nicht im Git). Der Android-Export nutzt den Gradle-Build und erzeugt eine `.aab` für Google Play.

### Auf echte Werbung umstellen

1. Im AdMob-Konto je eine App für Android und iOS anlegen.
2. Die **App-IDs** (Format `ca-app-pub-…~…`) unter Projekteinstellungen → `admob/general/android/app_id` und `admob/general/ios/app_id` eintragen.
3. Je einen **Interstitial-Anzeigenblock** anlegen und die IDs (Format `ca-app-pub-…/…`) in `scripts/AdConfig.gd` bei `RELEASE_INTERSTITIAL_ANDROID` und `RELEASE_INTERSTITIAL_IOS` eintragen.
4. In AdMob unter **Datenschutz und Mitteilungen** eine **DSGVO-Mitteilung** und für iOS eine **IDFA-Erläuterung** anlegen und veröffentlichen. Ohne sie erscheint kein Einwilligungsbanner und keine iOS-Tracking-Abfrage.
5. Die **Datenschutzerklärung** verlinken: `PRIVACY_POLICY_URL` in `scripts/AdConfig.gd`.
6. `USE_TEST_ADS = false` setzen. Vorher nie mit echten IDs testen, sonst kann Google das Konto sperren.
7. Eine Datei `app-ads.txt` auf der Entwickler-Website ablegen (Inhalt zeigt AdMob an).
