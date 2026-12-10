extends Control

@onready var sound_switch: CheckButton = %SoundSwitch
@onready var close_button: Button = %CloseButton

@onready var click_player: AudioStreamPlayer = $ClickPlayer
@onready var switch_player: AudioStreamPlayer = $SwitchPlayer

const MENU_SCENE: String = "res://scenes/menu.tscn"

func _ready() -> void:
	sound_switch.button_pressed = GameSettings.sound_enabled

	sound_switch.toggled.connect(_on_sound_toggled)
	close_button.pressed.connect(_on_close_pressed)

func _on_sound_toggled(enabled: bool) -> void:
	GameSettings.sound_enabled = enabled

	if enabled:
		switch_player.play()

func _on_close_pressed() -> void:
	if GameSettings.sound_enabled:
		click_player.play()
		await click_player.finished

	get_tree().change_scene_to_file(MENU_SCENE)
