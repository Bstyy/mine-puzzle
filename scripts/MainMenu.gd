extends Control

@onready var difficulty_select: OptionButton = %DifficultySelect
@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var best_time_label: Label = %BestTimeLabel

@onready var click_player: AudioStreamPlayer = $ClickPlayer

const GAME_SCENE: String = "res://scenes/main.tscn"
const SETTINGS_SCENE: String = "res://scenes/settings.tscn"

func _ready() -> void:
	# Die Einträge (Easy, Medium, Hard) kommen aus der Szene
	difficulty_select.select(GameSettings.difficulty)
	update_best_time_label()

	difficulty_select.item_selected.connect(_on_difficulty_selected)
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

## Spielt den Klick-Sound und wartet, bis er fertig ist (falls Sound an).
func play_ui_click_and_wait() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
		await click_player.finished

func _on_play_pressed() -> void:
	await play_ui_click_and_wait()
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_settings_pressed() -> void:
	await play_ui_click_and_wait()
	get_tree().change_scene_to_file(SETTINGS_SCENE)

func _on_difficulty_selected(index: int) -> void:
	if GameSettings.sound_enabled:
		click_player.play()
	GameSettings.difficulty = index
	update_best_time_label()

func update_best_time_label() -> void:
	var best: int = GameSettings.get_best_time(GameSettings.difficulty)
	if best < 0:
		best_time_label.text = "Best: --:--"
	else:
		best_time_label.text = "Best: " + GameSettings.format_time(best)
