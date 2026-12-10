class_name SafeAreaContainer
extends MarginContainer

## Hält den Inhalt aus Notch, Kamera-Loch, Statusleiste und Gestenleiste heraus
## und legt zusätzlich einen festen Innenabstand an.

@export var base_margin: int = 16

func _ready() -> void:
	get_viewport().size_changed.connect(_update_margins)
	_update_margins()

func _update_margins() -> void:
	var insets: Dictionary = _get_safe_insets()

	add_theme_constant_override("margin_left", base_margin + insets.left)
	add_theme_constant_override("margin_top", base_margin + insets.top)
	add_theme_constant_override("margin_right", base_margin + insets.right)
	add_theme_constant_override("margin_bottom", base_margin + insets.bottom)

## Liefert die Ränder der Safe Area in Viewport-Koordinaten.
## Auf dem Desktop liefert get_display_safe_area() den Arbeitsbereich des
## Monitors und nicht den des Fensters, deshalb nur auf Mobilgeräten.
func _get_safe_insets() -> Dictionary:
	var insets := {"left": 0, "top": 0, "right": 0, "bottom": 0}

	if not OS.has_feature("mobile"):
		return insets

	var window_size: Vector2 = Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return insets

	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var scale: Vector2 = get_viewport().get_visible_rect().size / window_size

	insets.left = int(ceil(safe_area.position.x * scale.x))
	insets.top = int(ceil(safe_area.position.y * scale.y))
	insets.right = int(ceil(maxf(0.0, window_size.x - safe_area.end.x) * scale.x))
	insets.bottom = int(ceil(maxf(0.0, window_size.y - safe_area.end.y) * scale.y))

	return insets
