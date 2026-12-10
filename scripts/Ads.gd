extends Node

## Werbung über Google AdMob (Autoload "Ads").
##
## Ablauf beim Start auf Android/iOS:
## 1. Einwilligung über Googles UMP abfragen (DSGVO/TDDDG-Banner, auf iOS
##    danach die Tracking-Abfrage, wenn sie in AdMob eingerichtet ist).
## 2. Erst wenn Werbung erlaubt ist, das AdMob-SDK starten.
## 3. Ein Interstitial vorladen und nach beendeten Runden zeigen.
##
## Im Web, auf dem Desktop und bei ADS_ENABLED = false passiert nichts. Im
## Godot-Editor zeigt das Plugin Platzhalter-Anzeigen.

## Wenn sich ändert, ob "Datenschutzoptionen" angezeigt werden müssen.
signal privacy_options_changed
signal _interstitial_closed

const AdConfig := preload("res://scripts/AdConfig.gd")
const RETRY_LOAD_SECONDS: float = 30.0

var _sdk_started: bool = false
var _interstitial: InterstitialAd = null
var _interstitial_loading: bool = false
var _finished_games: int = 0
var _last_interstitial_msec: int = -1
var _showing: bool = false


func _ready() -> void:
	if not is_supported():
		return
	_request_consent.call_deferred()


## Läuft die App auf einer Plattform, auf der Werbung gezeigt wird?
func is_supported() -> bool:
	if not AdConfig.ADS_ENABLED:
		return false
	return _is_mobile() or OS.has_feature("editor")


func _is_mobile() -> bool:
	return OS.get_name() == "Android" or OS.get_name() == "iOS"


# --- Einwilligung (UMP) ---------------------------------------------------

func _request_consent() -> void:
	# Im Editor gibt es keine Einwilligungs-Abfrage, nur Platzhalter-Anzeigen
	if not _is_mobile():
		_start_sdk()
		return

	var params := ConsentRequestParameters.new()
	if OS.is_debug_build() and AdConfig.DEBUG_CONSENT_AS_EEA:
		var debug_settings := ConsentDebugSettings.new()
		debug_settings.debug_geography = DebugGeography.Values.EEA
		for hashed_id in AdConfig.TEST_DEVICE_HASHED_IDS:
			debug_settings.test_device_hashed_ids.append(hashed_id)
		params.consent_debug_settings = debug_settings

	UserMessagingPlatform.consent_information.update(
		params, _on_consent_info_updated, _on_consent_info_failed
	)


func _on_consent_info_updated() -> void:
	privacy_options_changed.emit()
	var info := UserMessagingPlatform.consent_information
	if info.get_is_consent_form_available() and info.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED:
		UserMessagingPlatform.load_consent_form(_on_consent_form_loaded, _on_consent_form_failed)
	else:
		_start_sdk_if_allowed()


func _on_consent_info_failed(error: FormError) -> void:
	push_warning("Ads: Einwilligung konnte nicht abgefragt werden: %s" % error.message)
	# Eine Einwilligung aus einem früheren Start gilt weiter
	_start_sdk_if_allowed()


func _on_consent_form_loaded(form: ConsentForm) -> void:
	form.show(_on_consent_form_dismissed)


func _on_consent_form_failed(error: FormError) -> void:
	push_warning("Ads: Einwilligungsbanner konnte nicht geladen werden: %s" % error.message)
	_start_sdk_if_allowed()


func _on_consent_form_dismissed(_error: FormError) -> void:
	privacy_options_changed.emit()
	_start_sdk_if_allowed()


## Werbung darf nur angefragt werden, wenn eine Entscheidung vorliegt
## (zugestimmt oder abgelehnt) oder außerhalb der EU keine nötig ist.
func can_request_ads() -> bool:
	if not _is_mobile():
		return true
	var status := UserMessagingPlatform.consent_information.get_consent_status()
	return (
		status == ConsentInformation.ConsentStatus.OBTAINED
		or status == ConsentInformation.ConsentStatus.NOT_REQUIRED
	)


## Muss in den Einstellungen ein Punkt "Datenschutzoptionen" angeboten werden?
## (Pflicht, sobald das Einwilligungsbanner gezeigt wurde.)
func is_privacy_options_required() -> bool:
	if not is_supported() or not _is_mobile():
		return false
	return (
		UserMessagingPlatform.consent_information.get_privacy_options_requirement_status()
		== ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED
	)


## Zeigt das Banner erneut, damit die Einwilligung geändert werden kann.
func show_privacy_options() -> void:
	if not is_privacy_options_required():
		return
	UserMessagingPlatform.show_privacy_options_form(_on_privacy_options_dismissed)


func _on_privacy_options_dismissed(_error: FormError) -> void:
	privacy_options_changed.emit()
	_start_sdk_if_allowed()


# --- SDK und Interstitials ------------------------------------------------

func _start_sdk_if_allowed() -> void:
	if can_request_ads():
		_start_sdk()
	elif AdConfig.USE_TEST_ADS:
		# Solange noch kein AdMob-Konto mit Einwilligungs-Mitteilung existiert,
		# schlägt die Abfrage fehl. Test-Anzeigen trotzdem zeigen, damit man
		# den Ablauf auf dem Gerät ausprobieren kann.
		_start_sdk()


func _start_sdk() -> void:
	if _sdk_started:
		return
	_sdk_started = true

	var request_config := RequestConfiguration.new()
	request_config.max_ad_content_rating = AdConfig.MAX_AD_CONTENT_RATING
	MobileAds.set_request_configuration(request_config)

	var listener := OnInitializationCompleteListener.new()
	listener.on_initialization_complete = func(_status: InitializationStatus) -> void:
		_load_interstitial()
	MobileAds.initialize(listener)


func _load_interstitial() -> void:
	if _interstitial != null or _interstitial_loading:
		return
	if AdConfig.interstitial_unit_id().is_empty():
		push_warning("Ads: Keine Interstitial-ID für diese Plattform in AdConfig.gd eingetragen.")
		return

	_interstitial_loading = true
	var callback := InterstitialAdLoadCallback.new()
	callback.on_ad_loaded = func(ad: InterstitialAd) -> void:
		_interstitial_loading = false
		_interstitial = ad
	callback.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		_interstitial_loading = false
		push_warning("Ads: Interstitial nicht geladen: %s" % error.message)
		get_tree().create_timer(RETRY_LOAD_SECONDS).timeout.connect(_load_interstitial)
	InterstitialAdLoader.new().load(AdConfig.interstitial_unit_id(), AdRequest.new(), callback)


## Vom Spielfeld aufrufen, wenn eine Runde gewonnen oder verloren ist.
func on_game_finished() -> void:
	_finished_games += 1


func _is_interstitial_due() -> bool:
	if _interstitial == null or _showing:
		return false
	if _finished_games < AdConfig.GAMES_BETWEEN_INTERSTITIALS:
		return false
	if _last_interstitial_msec >= 0:
		var elapsed_msec: int = Time.get_ticks_msec() - _last_interstitial_msec
		if elapsed_msec < AdConfig.MIN_SECONDS_BETWEEN_INTERSTITIALS * 1000:
			return false
	return true


## Zeigt ein Interstitial, wenn eines fällig ist, und kehrt erst zurück, wenn
## es geschlossen wurde. Nur an natürlichen Pausen aufrufen (nach einer Runde),
## nie mitten im Spiel. Aufruf mit: await Ads.show_interstitial_if_due()
func show_interstitial_if_due() -> void:
	if not _is_interstitial_due():
		return

	var ad: InterstitialAd = _interstitial
	_interstitial = null
	_showing = true
	_finished_games = 0
	_last_interstitial_msec = Time.get_ticks_msec()

	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func() -> void:
		_on_interstitial_finished(ad)
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_error: AdError) -> void:
		_on_interstitial_finished(ad)
	ad.show()
	await _interstitial_closed


func _on_interstitial_finished(ad: InterstitialAd) -> void:
	if not _showing:
		return
	_showing = false
	# Callbacks lösen, damit sich Anzeige und Lambdas nicht gegenseitig festhalten
	ad.full_screen_content_callback = FullScreenContentCallback.new()
	ad.destroy()
	_load_interstitial()
	_interstitial_closed.emit()
