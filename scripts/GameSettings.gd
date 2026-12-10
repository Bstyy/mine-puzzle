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

## Bestzeit in Sekunden pro Schwierigkeit, -1 = noch keine
var best_times: Dictionary = {
	Difficulty.EASY: -1,
	Difficulty.MEDIUM: -1,
	Difficulty.HARD: -1,
}

const BEST_TIME_KEYS: Dictionary = {
	Difficulty.EASY: "easy",
	Difficulty.MEDIUM: "medium",
	Difficulty.HARD: "hard",
}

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
	for level in BEST_TIME_KEYS:
		best_times[level] = int(config.get_value("best_times", BEST_TIME_KEYS[level], -1))
	_loading = false

func _save() -> void:
	if _loading:
		return

	var config := ConfigFile.new()
	config.set_value("settings", "sound", sound_enabled)
	config.set_value("game", "difficulty", difficulty)
	for level in BEST_TIME_KEYS:
		config.set_value("best_times", BEST_TIME_KEYS[level], best_times[level])
	config.save(SETTINGS_PATH)
	changed.emit()

## Bestzeit für eine Schwierigkeit in Sekunden, -1 wenn noch keine existiert.
func get_best_time(level: int) -> int:
	return best_times.get(level, -1)

## Trägt eine Siegzeit ein. Gibt true zurück, wenn sie die neue Bestzeit ist.
func submit_time(level: int, seconds: int) -> bool:
	var best: int = get_best_time(level)
	if best >= 0 and seconds >= best:
		return false

	best_times[level] = seconds
	_save()
	return true

## Formatiert Sekunden als mm:ss.
static func format_time(total_seconds: int) -> String:
	return "%02d:%02d" % [total_seconds / 60, total_seconds % 60]
