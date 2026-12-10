extends Node

## Zentrale Einstellungen des Spiels (Autoload "GameSettings").
## Einzige Stelle, die user://settings.cfg liest und schreibt.

signal changed

const SETTINGS_PATH: String = "user://settings.cfg"

enum Difficulty { EASY, MEDIUM, HARD }

var sound_enabled: bool = true:
	set(value):
		if sound_enabled == value:
			return
		sound_enabled = value
		_save()

var difficulty: int = Difficulty.MEDIUM:
	set(value):
		value = clampi(value, Difficulty.EASY, Difficulty.HARD)
		if difficulty == value:
			return
		difficulty = value
		_save()

var _loading: bool = false

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return

	_loading = true
	sound_enabled = config.get_value("settings", "sound", true)
	difficulty = int(config.get_value("game", "difficulty", Difficulty.MEDIUM))
	_loading = false

func _save() -> void:
	if _loading:
		return

	var config := ConfigFile.new()
	config.set_value("settings", "sound", sound_enabled)
	config.set_value("game", "difficulty", difficulty)
	config.save(SETTINGS_PATH)
	changed.emit()
