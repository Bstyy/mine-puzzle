extends RefCounted

## Alle Werbe-Einstellungen an einer Stelle.
##
## Solange USE_TEST_ADS true ist, zeigt die App nur Googles Test-Anzeigen.
## Für den Start mit echter Werbung:
## 1. Im AdMob-Konto je eine App für Android und iOS anlegen.
## 2. Die App-IDs (mit "~") unter Projekt → Projekteinstellungen →
##    admob/general/android/app_id bzw. admob/general/ios/app_id eintragen.
## 3. Je einen Interstitial-Anzeigenblock anlegen und die IDs (mit "/") unten
##    bei RELEASE_INTERSTITIAL_* eintragen.
## 4. USE_TEST_ADS auf false setzen.

## false schaltet Werbung komplett ab (z. B. für einen Build ohne Werbung).
const ADS_ENABLED: bool = true

## true = Googles Test-Anzeigenblöcke. Niemals mit echten IDs testen, sonst
## kann Google das AdMob-Konto sperren.
const USE_TEST_ADS: bool = true

## Echte Anzeigenblock-IDs aus der AdMob-Konsole (Format ca-app-pub-…/…).
const RELEASE_INTERSTITIAL_ANDROID: String = ""
const RELEASE_INTERSTITIAL_IOS: String = ""

## Offizielle Test-IDs von Google, siehe
## https://developers.google.com/admob/android/test-ads
const TEST_INTERSTITIAL_ANDROID: String = "ca-app-pub-3940256099942544/1033173712"
const TEST_INTERSTITIAL_IOS: String = "ca-app-pub-3940256099942544/4411468910"

## Frühestens nach so vielen beendeten Runden kommt ein Interstitial …
const GAMES_BETWEEN_INTERSTITIALS: int = 3
## … und frühestens so viele Sekunden nach dem letzten.
const MIN_SECONDS_BETWEEN_INTERSTITIALS: int = 120

## Höchste erlaubte Altersfreigabe der Anzeigen ("G", "PG", "T", "MA").
const MAX_AD_CONTENT_RATING: String = "PG"

## Nur für Tests: Einwilligungsbanner so zeigen, als wäre das Gerät in der EU.
## Wirkt nur in Debug-Builds und nur auf Geräten aus TEST_DEVICE_HASHED_IDS
## (die gehashte ID steht beim ersten Start im Log von Logcat bzw. Xcode).
const DEBUG_CONSENT_AS_EEA: bool = true
const TEST_DEVICE_HASHED_IDS: Array[String] = []

## Link zur Datenschutzerklärung, wird in den Einstellungen angezeigt.
## Leer lassen, solange es noch keine gibt.
const PRIVACY_POLICY_URL: String = ""


static func interstitial_unit_id() -> String:
	var is_ios: bool = OS.get_name() == "iOS"
	if USE_TEST_ADS:
		return TEST_INTERSTITIAL_IOS if is_ios else TEST_INTERSTITIAL_ANDROID
	return RELEASE_INTERSTITIAL_IOS if is_ios else RELEASE_INTERSTITIAL_ANDROID
