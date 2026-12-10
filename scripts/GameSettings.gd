extends Node

## Zentrale Einstellungen des Spiels (Autoload "GameSettings").
## Einzige Stelle, die user://settings.cfg liest und schreibt.

signal changed

const SETTINGS_PATH: String = "user://settings.cfg"

enum Difficulty { EASY, MEDIUM, HARD, CUSTOM }

## Feste Stufen. Größen sind so gewählt, dass die Zellen im Hochformat
## (480 px Breite) mindestens etwa 30 px groß bleiben.
const PRESETS: Dictionary = {
	Difficulty.EASY: {"columns": 9, "rows": 9, "mines": 12},
	Difficulty.MEDIUM: {"columns": 12, "rows": 16, "mines": 32},
	Difficulty.HARD: {"columns": 14, "rows": 22, "mines": 64},
}

## Grenzen für "Custom". Mehr Spalten/Zeilen würden die Zellen im
## Hochformat unter die Mindestgröße von 24 px drücken.
const CUSTOM_MIN_SIZE: int = 5
const CUSTOM_MAX_COLUMNS: int = 16
const CUSTOM_MAX_ROWS: int = 28
const CUSTOM_MIN_MINES: int = 1
## Das erste Feld und seine 8 Nachbarn bleiben immer minenfrei
const SAFE_START_CELLS: int = 9
const CUSTOM_MAX_MINE_DENSITY: float = 0.35

var sound_enabled: bool = true:
	set(value):
		if sound_enabled == value:
			return
		sound_enabled = value
		_save()

var difficulty: int = Difficulty.MEDIUM:
	set(value):
		value = clampi(value, Difficulty.EASY, Difficulty.CUSTOM)
		if difficulty == value:
			return
		difficulty = value
		_save()

var custom_columns: int = 10:
	set(value):
		custom_columns = clampi(value, CUSTOM_MIN_SIZE, CUSTOM_MAX_COLUMNS)
		_clamp_custom_mines()
		_save()

var custom_rows: int = 12:
	set(value):
		custom_rows = clampi(value, CUSTOM_MIN_SIZE, CUSTOM_MAX_ROWS)
		_clamp_custom_mines()
		_save()

var custom_mines: int = 20:
	set(value):
		custom_mines = clampi(value, CUSTOM_MIN_MINES, get_custom_max_mines())
		_save()

## Bestzeit in Sekunden pro fester Stufe, -1 = noch keine.
## "Custom" hat keine Bestzeiten, weil sich die Größe ständig ändert.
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

## Neuer Abschnitt, weil sich die Feldgrößen geändert haben: alte
## Bestzeiten (Abschnitt "best_times") wären nicht vergleichbar.
const BEST_TIMES_SECTION: String = "best_times_v2"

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
	custom_columns = int(config.get_value("custom", "columns", 10))
	custom_rows = int(config.get_value("custom", "rows", 12))
	custom_mines = int(config.get_value("custom", "mines", 20))
	for level in BEST_TIME_KEYS:
		best_times[level] = int(config.get_value(BEST_TIMES_SECTION, BEST_TIME_KEYS[level], -1))
	_loading = false

func _save() -> void:
	if _loading:
		return

	var config := ConfigFile.new()
	config.set_value("settings", "sound", sound_enabled)
	config.set_value("game", "difficulty", difficulty)
	config.set_value("custom", "columns", custom_columns)
	config.set_value("custom", "rows", custom_rows)
	config.set_value("custom", "mines", custom_mines)
	for level in BEST_TIME_KEYS:
		config.set_value(BEST_TIMES_SECTION, BEST_TIME_KEYS[level], best_times[level])
	config.save(SETTINGS_PATH)
	changed.emit()

## Maximale Minenzahl für das aktuelle Custom-Feld.
## Zwei Grenzen, die kleinere gilt:
## - höchstens 35 % Minendichte (Hard liegt bei etwa 21 %), sonst wird das
##   Spiel zum reinen Raten
## - mindestens doppelt so viele freie Felder wie die sichere Startzone, damit
##   der erste Klick nicht schon alle freien Felder aufdeckt und sofort gewinnt
func get_custom_max_mines() -> int:
	var cells: int = custom_columns * custom_rows
	var by_density: int = int(floor(cells * CUSTOM_MAX_MINE_DENSITY))
	var by_free_cells: int = cells - 2 * SAFE_START_CELLS
	return maxi(CUSTOM_MIN_MINES, mini(by_density, by_free_cells))

func _clamp_custom_mines() -> void:
	custom_mines = clampi(custom_mines, CUSTOM_MIN_MINES, get_custom_max_mines())

## Spalten, Zeilen und Minen für eine Stufe (Standard: die gewählte).
func get_board_config(level: int = -1) -> Dictionary:
	if level < 0:
		level = difficulty
	if level == Difficulty.CUSTOM:
		return {"columns": custom_columns, "rows": custom_rows, "mines": custom_mines}
	return PRESETS[level]

func has_best_times(level: int) -> bool:
	return BEST_TIME_KEYS.has(level)

## Bestzeit für eine Stufe in Sekunden, -1 wenn noch keine existiert.
func get_best_time(level: int) -> int:
	return best_times.get(level, -1)

## Trägt eine Siegzeit ein. Gibt true zurück, wenn sie die neue Bestzeit ist.
## Für "Custom" wird nichts gespeichert.
func submit_time(level: int, seconds: int) -> bool:
	if not has_best_times(level):
		return false

	var best: int = get_best_time(level)
	if best >= 0 and seconds >= best:
		return false

	best_times[level] = seconds
	_save()
	return true

## Formatiert Sekunden als mm:ss.
static func format_time(total_seconds: int) -> String:
	return "%02d:%02d" % [total_seconds / 60, total_seconds % 60]
