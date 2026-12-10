extends Control

@onready var difficulty_select: OptionButton = %DifficultySelect
@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var size_label: Label = %SizeLabel
@onready var best_time_label: Label = %BestTimeLabel
@onready var custom_settings: VBoxContainer = %CustomSettings

@onready var click_player: AudioStreamPlayer = $ClickPlayer

const GAME_SCENE: String = "res://scenes/main.tscn"
const SETTINGS_SCENE: String = "res://scenes/settings.tscn"

## Regler für "Custom": Schlüssel -> {label, slider}
var _custom_controls: Dictionary = {}

func _ready() -> void:
	# Die Einträge (Easy, Medium, Hard, Custom) kommen aus der Szene
	difficulty_select.select(GameSettings.difficulty)

	_build_custom_settings()
	update_difficulty_info()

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
	update_difficulty_info()

## Feldgröße, Bestzeit und Custom-Regler zur gewählten Stufe anzeigen.
func update_difficulty_info() -> void:
	var level: int = GameSettings.difficulty
	var config: Dictionary = GameSettings.get_board_config(level)
	size_label.text = "%d × %d · %d %s" % [config.columns, config.rows, config.mines, "mine" if config.mines == 1 else "mines"]

	if not GameSettings.has_best_times(level):
		best_time_label.text = "No best time"
	else:
		var best: int = GameSettings.get_best_time(level)
		best_time_label.text = "Best: --:--" if best < 0 else "Best: " + GameSettings.format_time(best)

	custom_settings.visible = level == GameSettings.Difficulty.CUSTOM
	_sync_custom_controls()

# --- Custom-Regler --------------------------------------------------------

func _build_custom_settings() -> void:
	_add_custom_row("columns", "Columns", GameSettings.CUSTOM_MIN_SIZE, GameSettings.CUSTOM_MAX_COLUMNS)
	_add_custom_row("rows", "Rows", GameSettings.CUSTOM_MIN_SIZE, GameSettings.CUSTOM_MAX_ROWS)
	_add_custom_row("mines", "Mines", GameSettings.CUSTOM_MIN_MINES, GameSettings.get_custom_max_mines())

## Eine Zeile: Beschriftung mit Wert, darunter [−] Schieberegler [+].
## Große Buttons, damit es sich auch auf dem Handy gut bedienen lässt.
func _add_custom_row(key: String, title: String, min_value: int, max_value: int) -> void:
	var label := Label.new()
	custom_settings.add_child(label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	custom_settings.add_child(row)

	var minus := Button.new()
	minus.text = "−"
	minus.custom_minimum_size = Vector2(40, 36)
	minus.focus_mode = Control.FOCUS_NONE
	row.add_child(minus)

	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = 1
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	row.add_child(slider)

	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(40, 36)
	plus.focus_mode = Control.FOCUS_NONE
	row.add_child(plus)

	_custom_controls[key] = {"label": label, "slider": slider, "title": title}

	slider.value_changed.connect(func(value: float) -> void: _on_custom_value_changed(key, int(value)))
	minus.pressed.connect(func() -> void: slider.value -= 1)
	plus.pressed.connect(func() -> void: slider.value += 1)

func _on_custom_value_changed(key: String, value: int) -> void:
	match key:
		"columns":
			GameSettings.custom_columns = value
		"rows":
			GameSettings.custom_rows = value
		"mines":
			GameSettings.custom_mines = value
	update_difficulty_info()

## Regler an die gespeicherten Werte angleichen (Minen-Maximum hängt von der Größe ab).
func _sync_custom_controls() -> void:
	if _custom_controls.is_empty():
		return

	var values := {
		"columns": GameSettings.custom_columns,
		"rows": GameSettings.custom_rows,
		"mines": GameSettings.custom_mines,
	}
	_custom_controls.mines.slider.max_value = GameSettings.get_custom_max_mines()

	for key in _custom_controls:
		var control: Dictionary = _custom_controls[key]
		control.slider.set_value_no_signal(values[key])
		control.label.text = "%s: %d" % [control.title, values[key]]
