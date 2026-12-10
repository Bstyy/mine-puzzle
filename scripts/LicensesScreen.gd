extends Control

## Zeigt alle Lizenzhinweise, die mit der App ausgeliefert werden müssen:
## Godot Engine samt eingebauter Bibliotheken, Icons, Sounds und Plugins.

const LicenseTexts := preload("res://scripts/LicenseTexts.gd")
const SETTINGS_SCENE: String = "res://scenes/settings.tscn"

const HEADING_SIZE: int = 20
const SUBHEADING_SIZE: int = 16
const TEXT_SIZE: int = 12

@onready var text: RichTextLabel = %LicenseText
@onready var close_button: Button = %CloseButton
@onready var click_player: AudioStreamPlayer = $ClickPlayer


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	_build_text()


func _build_text() -> void:
	text.clear()

	_heading("MinePuzzle")
	_paragraph("This game uses the following third-party software and assets. Thank you to everyone who made them!")

	_heading("Icons")
	_subheading("Tabler Icons (MIT License)")
	_paragraph("https://tabler.io/icons")
	_license(LicenseTexts.TABLER_ICONS)
	_subheading("Lucide (ISC License)")
	_paragraph("https://lucide.dev")
	_license(LicenseTexts.LUCIDE)
	_subheading("Siemens iX Icons (MIT License)")
	_paragraph("https://github.com/siemens/ix-icons")
	_license(LicenseTexts.SIEMENS_IX_ICONS)

	_heading("Sounds")
	_paragraph("Sound effects by Kenney (www.kenney.nl), released under CC0 1.0 Universal (public domain).")

	_heading("Advertising")
	_subheading("Godot AdMob Plugin by Poing Studios (MIT License)")
	_license(LicenseTexts.POING_ADMOB)
	_paragraph("Google Mobile Ads SDK and User Messaging Platform SDK © Google LLC, used under the Google Mobile Ads SDK terms.")

	_heading("Godot Engine")
	_paragraph("This game uses Godot Engine, available under the following license:")
	_license(Engine.get_license_text())

	_subheading("Third-party components of Godot Engine")
	for component: Dictionary in Engine.get_copyright_info():
		var lines: PackedStringArray = []
		var licenses: PackedStringArray = []
		for part: Dictionary in component.parts:
			for holder: String in part.copyright:
				lines.append("© " + holder)
			if not licenses.has(part.license):
				licenses.append(part.license)
		lines.append("License: " + ", ".join(licenses))
		_small_bold(component.name)
		_license("\n".join(lines))

	_subheading("License texts")
	var license_info: Dictionary = Engine.get_license_info()
	var names: Array = license_info.keys()
	names.sort()
	for license_name: String in names:
		_small_bold(license_name)
		_license(license_info[license_name])



func _heading(value: String) -> void:
	text.push_font_size(HEADING_SIZE)
	text.push_bold()
	text.add_text(value)
	text.pop()
	text.pop()
	text.add_text("\n\n")


func _subheading(value: String) -> void:
	text.push_font_size(SUBHEADING_SIZE)
	text.push_bold()
	text.add_text(value)
	text.pop()
	text.pop()
	text.add_text("\n")


func _small_bold(value: String) -> void:
	text.push_font_size(TEXT_SIZE)
	text.push_bold()
	text.add_text(value)
	text.pop()
	text.pop()
	text.add_text("\n")


func _paragraph(value: String) -> void:
	text.add_text(value + "\n\n")


func _license(value: String) -> void:
	text.push_font_size(TEXT_SIZE)
	text.push_color(Color(0.72, 0.76, 0.86))
	text.add_text(value.strip_edges() + "\n\n")
	text.pop()
	text.pop()


func _on_close_pressed() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
		await click_player.finished

	get_tree().change_scene_to_file(SETTINGS_SCENE)
