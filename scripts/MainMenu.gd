extends Control

@onready var difficulty_select: OptionButton = %DifficultySelect
@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton

@onready var click_player: AudioStreamPlayer = $ClickPlayer

var sound_enabled: bool = true

const GAME_SCENE: String = "res://scenes/main.tscn"
const SETTINGS_SCENE: String = "res://scenes/settings.tscn"
const SETTINGS_PATH: String = "user://settings.cfg"

func _ready() -> void:

	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	sound_enabled = settings.get_value("settings", "sound", true)

	difficulty_select.clear()

	difficulty_select.add_item("Easy")
	difficulty_select.add_item("Medium")
	difficulty_select.add_item("Hard")

	var saved_difficulty: int = settings.get_value("game", "difficulty", 1)
	saved_difficulty = clampi(saved_difficulty, 0, 2)
	difficulty_select.select(saved_difficulty)

	difficulty_select.item_selected.connect(_on_difficulty_selected)
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

func play_ui_click() -> void:
	if sound_enabled:
		click_player.play()

func _on_play_pressed() -> void:
	var difficulty: int = difficulty_select.selected

	play_ui_click()
	if sound_enabled:
		await click_player.finished

	# Die gewählte Schwierigkeit merken
	get_tree().set_meta("difficulty", difficulty)

	# Das vorhandene Spiel öffnen
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_settings_pressed() -> void:

	play_ui_click()
	if sound_enabled:
		await click_player.finished

	get_tree().change_scene_to_file(SETTINGS_SCENE)

func _on_difficulty_selected(index: int) -> void:
	play_ui_click()

	var config = ConfigFile.new()
	config.load("user://settings.cfg")

	config.set_value("game", "difficulty", index)
	config.save("user://settings.cfg")