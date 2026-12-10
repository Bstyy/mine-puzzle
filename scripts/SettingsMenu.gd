extends Control

@onready var sound_switch: CheckButton = %SoundSwitch
@onready var close_button: Button = %CloseButton
@onready var privacy_options_button: Button = %PrivacyOptionsButton
@onready var privacy_policy_button: Button = %PrivacyPolicyButton
@onready var licenses_button: Button = %LicensesButton

@onready var click_player: AudioStreamPlayer = $ClickPlayer
@onready var switch_player: AudioStreamPlayer = $SwitchPlayer

const MENU_SCENE: String = "res://scenes/menu.tscn"
const LICENSES_SCENE: String = "res://scenes/licenses.tscn"
const AdConfig := preload("res://scripts/AdConfig.gd")

func _ready() -> void:
	sound_switch.button_pressed = GameSettings.sound_enabled

	sound_switch.toggled.connect(_on_sound_toggled)
	close_button.pressed.connect(_on_close_pressed)
	licenses_button.pressed.connect(_on_licenses_pressed)
	privacy_policy_button.pressed.connect(_on_privacy_policy_pressed)
	privacy_options_button.pressed.connect(_on_privacy_options_pressed)

	privacy_policy_button.visible = not AdConfig.PRIVACY_POLICY_URL.is_empty()
	# "Datenschutzoptionen" nur zeigen, wenn das Einwilligungsbanner gezeigt
	# wurde (dann schreibt Google vor, dass man es wieder öffnen kann)
	Ads.privacy_options_changed.connect(_update_privacy_options_button)
	_update_privacy_options_button()

func _on_sound_toggled(enabled: bool) -> void:
	GameSettings.sound_enabled = enabled

	if enabled:
		switch_player.play()

func _on_close_pressed() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
		await click_player.finished

	get_tree().change_scene_to_file(MENU_SCENE)

func _update_privacy_options_button() -> void:
	privacy_options_button.visible = Ads.is_privacy_options_required()

func _on_privacy_options_pressed() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
	Ads.show_privacy_options()

func _on_privacy_policy_pressed() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
	OS.shell_open(AdConfig.PRIVACY_POLICY_URL)

func _on_licenses_pressed() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
		await click_player.finished

	get_tree().change_scene_to_file(LICENSES_SCENE)
