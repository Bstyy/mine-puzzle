extends Control

var WIDTH: int = 10
var HEIGHT: int = 10
var CELL_SIZE: int = 42
var CELL_GAP: int = 2
var MINE_COUNT: int = 15

const POPUP_START_SCALE: Vector2 = Vector2(0.75, 0.75)

var flags_placed: int = 0

var GAME_OVER: bool = false

## Minen werden erst beim ersten Aufdecken gelegt (sicherer erster Klick)
var mines_placed: bool = false

## Wird genau einmal pro Runde gesendet, wenn das Spiel endet
signal game_finished(won: bool)

var cells: Array = []

## Nur Notbremse: die Feldgrenzen in GameSettings halten die Zellen größer
const MIN_CELL_SIZE: int = 16
const MAX_CELL_SIZE: int = 64

@onready var reveal_player: AudioStreamPlayer = %RevealPlayer
@onready var flag_player: AudioStreamPlayer = %FlagPlayer
@onready var explosion_player: AudioStreamPlayer = %ExplosionPlayer
@onready var victory_player: AudioStreamPlayer = %VictoryPlayer
@onready var click_player: AudioStreamPlayer = %ClickPlayer

var sound_enabled: bool:
	get:
		return GameSettings.sound_enabled

func play_sound(player: AudioStreamPlayer) -> void:
	if sound_enabled:
		player.play()

@onready var board_area: Control = %BoardArea
@onready var top_bar: HBoxContainer = %TopBar
@onready var mine_counter: Label = %MineCounter
@onready var menu_button: Button = %MenuButton
@onready var flag_mode_button: Button = %FlagModeButton
@onready var time_label: Label = %TimeLabel

@onready var game_over_overlay: Control = %GameOverOverlay
@onready var dim_background: ColorRect = %DimBackground
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_title: Label = %ResultTitle
@onready var result_description: Label = %ResultDescription
@onready var play_again_button: Button = %PlayAgainButton
@onready var back_to_menu_button: Button = %BackToMenuButton
@onready var result_icon: TextureRect = %ResultIcon

@onready var pause_menu: Control = %PauseMenu
@onready var dim_background_menu: ColorRect = %DimBackgroundMenu
@onready var menu_panel: PanelContainer = %MenuPanel
@onready var menu_continue_button: Button = %MenuContinueButton
@onready var menu_restart_button: Button = %MenuRestartButton
@onready var menu_back_button: Button = %MenuBackButton

const WIN_ICON: Texture2D = preload("res://assets/icons/trophy-filled-48px.svg")
const LOSS_ICON: Texture2D = preload("res://assets/icons/bomb-filled.svg")

var elapsed_seconds: int = 0
var timer_running: bool = false
## Solange das Pause-Menü offen ist, läuft die Zeit nicht weiter
var is_paused: bool = false
## Flaggen-Modus: Tipp setzt Flagge, langer Druck deckt auf. Bleibt über Neustarts erhalten.
var flag_mode: bool = false
var timer_accumulator: float = 0.0

const cell_scene: PackedScene = preload("res://scenes/cell.tscn")

## Berechnet die Zellgröße aus dem verfügbaren Platz (Breite UND Höhe),
## damit das Feld auf Smartphones, Tablets und im Querformat passt.
func configure_board_size() -> void:
	var available: Vector2 = board_area.size

	if WIDTH <= 8:
		CELL_GAP = 3
	else:
		CELL_GAP = 2

	var cell_w: float = (available.x - (WIDTH - 1) * CELL_GAP) / WIDTH
	var cell_h: float = (available.y - (HEIGHT - 1) * CELL_GAP) / HEIGHT

	CELL_SIZE = clampi(int(floor(minf(cell_w, cell_h))), MIN_CELL_SIZE, MAX_CELL_SIZE)

func configure_difficulty() -> void:
	var config: Dictionary = GameSettings.get_board_config()
	WIDTH = config.columns
	HEIGHT = config.rows
	MINE_COUNT = config.mines

func _ready() -> void:
	randomize()
	configure_difficulty()
	update_timer_display()

	game_over_overlay.visible = false
	pause_menu.visible = false

	menu_button.pressed.connect(_on_pause_menu_opened)
	flag_mode_button.toggled.connect(_on_flag_mode_toggled)
	play_again_button.pressed.connect(_on_play_again_pressed)
	back_to_menu_button.pressed.connect(_on_result_back_to_menu_pressed)
	menu_continue_button.pressed.connect(_on_continue_pressed)
	menu_restart_button.pressed.connect(restart_game)
	menu_back_button.pressed.connect(_on_back_to_menu_pressed)

	# Bei jeder Größenänderung (Drehen, Fenster, Safe Area) neu anordnen
	board_area.resized.connect(layout_board)

	create_board()
	layout_board()
	update_mine_counter()

func update_mine_counter() -> void:
	mine_counter.text = "Mines: " + str(MINE_COUNT - flags_placed)

func create_board() -> void:
	cells.clear()

	# Adding cells
	for y in range(HEIGHT):
		var row: Array = []

		for x in range(WIDTH):
			var cell = cell_scene.instantiate()

			cell.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			cell.grid_position = Vector2i(x, y)
			cell.flag_mode = flag_mode

			cell.reveal_started.connect(_on_reveal_started)
			cell.cell_clicked.connect(_on_cell_clicked)
			cell.flag_changed.connect(_on_flag_changed)
			
			add_child(cell)
			row.append(cell)

		cells.append(row)

	update_flag_limits()

## Legt die Minen so, dass das erste aufgedeckte Feld und seine Nachbarn frei bleiben.
## Bei sehr vollen Feldern bleibt nur das angeklickte Feld selbst frei.
## Kosten: ein Durchlauf über alle Felder, also auch bei 12×12 unter einer Millisekunde.
func place_mines(safe_cell: Control) -> void:
	var safe_pos: Vector2i = safe_cell.grid_position
	var keep_neighbors_free: bool = WIDTH * HEIGHT - 9 >= MINE_COUNT

	var candidates: Array = []
	for row in cells:
		for cell in row:
			var distance: Vector2i = (cell.grid_position - safe_pos).abs()
			if cell == safe_cell:
				continue
			if keep_neighbors_free and distance.x <= 1 and distance.y <= 1:
				continue
			candidates.append(cell)

	candidates.shuffle()

	for i in range(mini(MINE_COUNT, candidates.size())):
		candidates[i].has_mine = true

	mines_placed = true

func _on_reveal_started(cell: Control) -> void:
	if mines_placed:
		return

	place_mines(cell)
	calculate_adjacent_mines()

func calculate_adjacent_mines() -> void:
	for y in range(HEIGHT):
		for x in range(WIDTH):
			var cell = cells[y][x]
			var count: int = 0

			for offset_y in range(-1, 2):
				for offset_x in range(-1, 2):
					if offset_x == 0 and offset_y == 0:
						continue

					var neighbor_x: int = x + offset_x
					var neighbor_y: int = y + offset_y

					if neighbor_x < 0 or neighbor_x >= WIDTH:
						continue

					if neighbor_y < 0 or neighbor_y >= HEIGHT:
						continue

					if cells[neighbor_y][neighbor_x].has_mine:
						count += 1

			cell.adjacent_mines = count

func _on_cell_clicked(cell: Control) -> void:
	if GAME_OVER:
		return

	start_timer()

	if cell.has_mine:
		GAME_OVER = true
		timer_running = false
		play_sound(explosion_player)
		cell.mark_as_hit_mine()
		reveal_all_mines()
		lock_all_cells()
		show_game_over(false)	
		return

	play_sound(reveal_player)

	if cell.adjacent_mines == 0:
		reveal_neighbors(cell)

	check_win()

func reveal_neighbors(cell: Control) -> void:
	var cell_x: int = cell.grid_position.x
	var cell_y: int = cell.grid_position.y

	for offset_y in range(-1, 2):
		for offset_x in range(-1, 2):
			var neighbor_x: int = cell_x + offset_x
			var neighbor_y: int = cell_y + offset_y

			if neighbor_x < 0 or neighbor_x >= WIDTH:
				continue

			if neighbor_y < 0 or neighbor_y >= HEIGHT:
				continue

			var neighbor = cells[neighbor_y][neighbor_x]

			if not neighbor.is_revealed:
				neighbor.reveal()

## Deckt bei einer Niederlage alle Minen auf. Richtig gesetzte Flaggen bleiben
## stehen, falsch gesetzte werden durchgestrichen.
func reveal_all_mines() -> void:
	for row in cells:
		for cell in row:
			if cell.has_mine and not cell.is_revealed:
				cell.reveal()
			elif cell.is_flagged and not cell.has_mine:
				cell.show_wrong_flag()

func show_game_over(won: bool) -> void:
	game_over_overlay.visible = true
	game_finished.emit(won)
	Ads.on_game_finished()

	if won:
		play_sound(victory_player)
		result_icon.texture = WIN_ICON
		result_icon.modulate = Color("#55D6BE")
		result_title.text = "YOU WIN!"
		var level: int = GameSettings.difficulty
		var previous_best: int = GameSettings.get_best_time(level)
		var is_new_best: bool = GameSettings.submit_time(level, elapsed_seconds)

		var lines: PackedStringArray = ["All mines cleared!", "Time: " + format_time(elapsed_seconds)]
		if not GameSettings.has_best_times(level):
			lines.append("%d × %d · %d %s" % [WIDTH, HEIGHT, MINE_COUNT, "mine" if MINE_COUNT == 1 else "mines"])
		elif is_new_best and previous_best >= 0:
			lines.append("New best time! (before: %s)" % format_time(previous_best))
		elif is_new_best:
			lines.append("New best time!")
		else:
			lines.append("Best: " + format_time(previous_best))
		result_description.text = "\n".join(lines)
		result_title.add_theme_color_override(
			"font_color", Color("#55D6BE")
		)
		result_panel.add_theme_stylebox_override(
			"panel", create_result_panel_style(Color("#55D6BE"))
		)
	else:
		result_icon.texture = LOSS_ICON
		result_icon.modulate = Color("#FF7B8B")
		result_title.text = "GAME OVER"
		result_description.text = "You hit a mine."
		result_title.add_theme_color_override(
			"font_color", Color("#FF7B8B")
		)
		result_panel.add_theme_stylebox_override(
			"panel", create_result_panel_style(Color("#E05260"))
		)

	animate_game_over()

func create_result_panel_style(border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#202D4D")
	style.set_corner_radius_all(16)
	style.set_border_width_all(2)
	style.border_color = border_color
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style

func check_win() -> void:
	# Bei einer Kettenreaktion wird check_win auf jeder Rekursionsebene
	# aufgerufen. Ist die Runde schon vorbei, nichts mehr tun.
	if GAME_OVER:
		return

	for row in cells:
		for cell in row:
			if not cell.has_mine and not cell.is_revealed:
				return

	GAME_OVER = true
	timer_running = false
	lock_all_cells()
	show_game_over(true)

func _on_flag_changed(is_flagged: bool) -> void:
	if is_flagged:
		play_sound(flag_player)
		flags_placed += 1
	else:
		flags_placed -= 1

	update_mine_counter()
	update_flag_limits()

## Setzt Zellgröße und -position und zentriert das Feld im Spielfeldbereich.
func layout_board() -> void:
	if cells.is_empty() or board_area.size.x <= 0.0 or board_area.size.y <= 0.0:
		return

	configure_board_size()

	for row in cells:
		for cell in row:
			cell.position = Vector2(
				cell.grid_position.x * (CELL_SIZE + CELL_GAP),
				cell.grid_position.y * (CELL_SIZE + CELL_GAP)
			)
			cell.set_cell_size(CELL_SIZE)

	var board_size := Vector2(
		WIDTH * CELL_SIZE + (WIDTH - 1) * CELL_GAP,
		HEIGHT * CELL_SIZE + (HEIGHT - 1) * CELL_GAP
	)

	size = board_size
	position = ((board_area.size - board_size) / 2.0).floor()

	# Die Leiste oben so breit wie das Spielfeld halten (wichtig bei Tablets/Querformat)
	top_bar.custom_minimum_size.x = board_size.x

func lock_all_cells() -> void:
	for row in cells:
		for cell in row:
			cell.input_locked = true

func restart_game() -> void:
	if sound_enabled:
		play_sound(click_player)

	pause_menu.visible = false
	dim_background_menu.visible = false
	menu_panel.visible = false
	is_paused = false

	# Deleting old cells
	for row in cells:
		for cell in row:
			cell.queue_free()

	cells.clear()

	# Resetting game state
	elapsed_seconds = 0
	timer_accumulator = 0.0
	timer_running = false
	update_timer_display()
	flags_placed = 0
	GAME_OVER = false
	mines_placed = false
	game_over_overlay.visible = false
	dim_background.modulate.a = 1.0
	result_panel.scale = Vector2.ONE

	# Starting new rounnd
	create_board()
	layout_board()
	update_mine_counter()

func start_timer() -> void:
	if timer_running or GAME_OVER:
		return
	
	timer_running = true

func format_time(total_seconds: int) -> String:
	return GameSettings.format_time(total_seconds)

func update_timer_display() -> void:
	time_label.text = format_time(elapsed_seconds)

func _process(delta: float) -> void:
	if not timer_running or is_paused:
		return

	timer_accumulator += delta

	if timer_accumulator >= 1.0:
		var seconds_passed: int = int(timer_accumulator)
		elapsed_seconds += seconds_passed
		timer_accumulator -= seconds_passed
		update_timer_display()

func update_flag_limits() -> void:
	for row in cells:
		for cell in row:
			cell.flag_limit_reached = flags_placed >= MINE_COUNT

func animate_game_over() -> void:
	# Starting state
	dim_background.modulate.a = 0.0
	result_panel.pivot_offset = result_panel.size / 2.0
	result_panel.scale = POPUP_START_SCALE


	# Hintergrund einblenden und Panel gleichzeitig aufploppen lassen
	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(dim_background, "modulate:a", 1.0, 0.25)

	tween.tween_property(
		result_panel,
		"scale",
		Vector2.ONE,
		0.35
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Buttons im Ergebnis-Fenster: Nach einer beendeten Runde ist eine natürliche
## Pause, deshalb kann hier (gelegentlich) ein Interstitial kommen.
func _on_play_again_pressed() -> void:
	await Ads.show_interstitial_if_due()
	restart_game()

func _on_result_back_to_menu_pressed() -> void:
	await Ads.show_interstitial_if_due()
	_on_back_to_menu_pressed()

func _on_back_to_menu_pressed() -> void:
	if sound_enabled:
		play_sound(click_player)
		await click_player.finished

	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _on_pause_menu_opened() -> void:
	is_paused = true
	pause_menu.visible = true
	dim_background_menu.visible = true
	menu_panel.visible = true

func _on_continue_pressed() -> void:
	play_sound(click_player)
	pause_menu.visible = false
	is_paused = false

func _on_flag_mode_toggled(enabled: bool) -> void:
	flag_mode = enabled
	play_sound(click_player)
	for row in cells:
		for cell in row:
			cell.flag_mode = enabled
