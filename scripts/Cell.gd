extends Control

## Wird direkt vor dem Aufdecken gesendet, damit das Board beim ersten Zug
## noch Minen platzieren kann, bevor die Zelle ihre Zahl anzeigt.
signal reveal_started(cell: Control)
signal cell_clicked(cell: Control)
signal flag_changed(is_flagged: bool)

var is_revealed: bool = false
var has_mine: bool = false
var adjacent_mines: int = 0
var is_flagged: bool = false
var input_locked: bool = false
var flag_limit_reached: bool = false
var grid_position: Vector2i = Vector2i.ZERO

## Flaggen-Modus: kurzer Tipp setzt eine Flagge, langer Druck deckt auf.
## Wird vom Board gesetzt.
var flag_mode: bool = false

## Ab dieser Dauer (Sekunden) gilt ein Druck als langer Druck und setzt eine Flagge
const LONG_PRESS_TIME: float = 0.3
## So weit (px) darf sich der Finger bewegen, bevor der Druck abgebrochen wird
const PRESS_MOVE_TOLERANCE: float = 12.0
const LONG_PRESS_VIBRATION_MS: int = 40

var _is_pressing: bool = false
var _long_press_done: bool = false
var _press_position: Vector2 = Vector2.ZERO
var _press_id: int = 0

var cell_style: StyleBoxFlat

@onready var background: Panel = $Background
@onready var number_label: Label = $NumberLabel
@onready var flag_icon: TextureRect = $"FlagIcon"
@onready var mine_icon: TextureRect = $"MineIcon"
@onready var wrong_flag_icon: TextureRect = $"WrongFlagIcon"

const MINE_BG_COLOR: Color = Color("4A3252")
const HIT_MINE_BG_COLOR: Color = Color("E05260")
const WRONG_FLAG_BG_COLOR: Color = Color("3A2A44")

func _ready() -> void:
	# Initializing background
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.position = Vector2.ZERO
	background.scale = Vector2.ONE

	cell_style = StyleBoxFlat.new()
	cell_style.bg_color = Color("202D4D")
	cell_style.set_corner_radius_all(6)
	cell_style.set_border_width_all(1)
	cell_style.border_color = Color("344466")

	background.add_theme_stylebox_override("panel", cell_style)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	mouse_filter = Control.MOUSE_FILTER_STOP

	# Initialize number label
	number_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number_label.text = ""

	flag_icon.visible = false
	mine_icon.visible = false

	flag_icon.modulate = Color("#FF7B8B")
	mine_icon.modulate = Color("#F1F4FF")

## Wird vom Board bei jedem Layout aufgerufen: Größe und Schrift skalieren mit.
func set_cell_size(cell_size: int) -> void:
	size = Vector2(cell_size, cell_size)
	number_label.add_theme_font_size_override(
		"font_size", maxi(12, int(cell_size * 0.5))
	)

func _gui_input(event: InputEvent) -> void:
	# Touch kommt in Godot standardmäßig als emulierte linke Maustaste an,
	# daher reicht es, Maus-Ereignisse auszuwerten (Handy und Desktop).
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_on_press_started(event.position)
			else:
				_on_press_released()
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			# Desktop: Rechtsklick setzt weiterhin direkt eine Flagge
			toggle_flag()

	elif event is InputEventMouseMotion and _is_pressing:
		# Finger verrutscht zu weit: weder aufdecken noch Flagge setzen
		if event.position.distance_to(_press_position) > PRESS_MOVE_TOLERANCE:
			_cancel_press()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _is_pressing:
		_cancel_press()

func _on_press_started(press_position: Vector2) -> void:
	if input_locked or is_revealed:
		return

	_is_pressing = true
	_long_press_done = false
	_press_position = press_position
	_press_id += 1
	_set_pressed_look(true)

	var current_press: int = _press_id
	get_tree().create_timer(LONG_PRESS_TIME).timeout.connect(
		func() -> void: _on_long_press_timeout(current_press)
	)

func _on_long_press_timeout(press_id: int) -> void:
	# Veralteter Timer (Finger schon losgelassen oder neuer Druck)
	if press_id != _press_id or not _is_pressing:
		return

	_long_press_done = true
	_set_pressed_look(false)
	_do_secondary_action()
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(LONG_PRESS_VIBRATION_MS)

func _on_press_released() -> void:
	if not _is_pressing:
		return

	_is_pressing = false
	_set_pressed_look(false)

	# Kurzer Druck: Hauptaktion. Nach einem langen Druck passiert beim Loslassen nichts.
	if not _long_press_done:
		_do_primary_action()

## Kurzer Tipp: normal aufdecken, im Flaggen-Modus Flagge setzen/entfernen.
func _do_primary_action() -> void:
	if flag_mode:
		toggle_flag()
	else:
		reveal()

## Langer Druck: normal Flagge setzen/entfernen, im Flaggen-Modus aufdecken.
func _do_secondary_action() -> void:
	if flag_mode:
		reveal()
	else:
		toggle_flag()

func _cancel_press() -> void:
	_is_pressing = false
	_press_id += 1
	_set_pressed_look(false)

func _set_pressed_look(pressed: bool) -> void:
	if is_revealed:
		return
	background.pivot_offset = background.size / 2.0
	background.scale = Vector2(0.92, 0.92) if pressed else Vector2.ONE

func reveal() -> void:
	if input_locked:
		return
	if is_revealed or is_flagged:
		return

	reveal_started.emit(self)

	is_revealed = true
	play_reveal_animation()
	cell_style.bg_color = Color("344466")

	if has_mine:
		number_label.text = ""
		flag_icon.visible = false
		mine_icon.visible = true
		cell_style.bg_color = MINE_BG_COLOR
	elif adjacent_mines > 0:
		number_label.text = str(adjacent_mines)
		number_label.add_theme_color_override(
			"font_color",
			get_number_color(adjacent_mines)
		)
	else:
		number_label.text = ""

	cell_clicked.emit(self)

## Die Mine, auf die der Spieler getippt hat, wird rot hervorgehoben.
func mark_as_hit_mine() -> void:
	cell_style.bg_color = HIT_MINE_BG_COLOR
	mine_icon.modulate = Color("#FFFFFF")

## Bei einer Niederlage: Flagge auf einem Feld ohne Mine durchstreichen.
func show_wrong_flag() -> void:
	if not is_flagged or has_mine:
		return
	flag_icon.modulate = Color(1, 1, 1, 0.35)
	wrong_flag_icon.modulate = Color("#FF7B8B")
	wrong_flag_icon.visible = true
	cell_style.bg_color = WRONG_FLAG_BG_COLOR

func toggle_flag() -> void:
	if input_locked or is_revealed:
		return
	
	if not is_flagged and flag_limit_reached:
		return

	is_flagged = not is_flagged

	if is_flagged:
		number_label.text = ""
		flag_icon.visible = true
		play_flag_animation()
	else:
		number_label.text = ""
		flag_icon.visible = false
		flag_icon.scale = Vector2.ONE

	flag_changed.emit(is_flagged)

func get_number_color(number: int) -> Color:
	match number:
		1: return Color("#78A9FF")
		2: return Color("#55D6BE")
		3: return Color("#FF7B8B")
		4: return Color("#B39DFF")
		5: return Color("#FFD166")
		6: return Color("#67D4F5")
		7: return Color("#F28CDB")
		8: return Color("#E2E8F0")
		_: return Color("#F1F4FF")

func play_reveal_animation() -> void:
	background.scale = Vector2(0.95, 0.95)
	background.pivot_offset = background.size / 2.0

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		background,
		"scale",
		Vector2.ONE,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func play_flag_animation() -> void:
	flag_icon.scale = Vector2(0.4, 0.4)
	flag_icon.pivot_offset = flag_icon.size / 2.0

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		flag_icon,
		"scale",
		Vector2.ONE,
		0.16
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
