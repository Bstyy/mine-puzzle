extends Control

@onready var sound_switch: CheckButton = %SoundSwitch
@onready var close_button: Button = %CloseButton

@onready var click_player: AudioStreamPlayer = $ClickPlayer
@onready var switch_player: AudioStreamPlayer = $SwitchPlayer

const MENU_SCENE: String = "res://scenes/menu.tscn"
const SETTINGS_PATH: String = "user://settings.cfg"

var settings := ConfigFile.new()


func _ready() -> void:
    settings.load(SETTINGS_PATH)

    sound_switch.button_pressed = settings.get_value("settings", "sound", true)

    sound_switch.toggled.connect(_on_sound_toggled)
    close_button.pressed.connect(_on_close_pressed)


func _on_sound_toggled(enabled: bool) -> void:
    settings.set_value("settings", "sound", enabled)
    settings.save(SETTINGS_PATH)

    get_tree().set_meta("sound_enabled", enabled)

    if enabled:
        switch_player.play()
        await switch_player.finished

func _on_close_pressed() -> void:

    var sound_enabled: bool = settings.get_value("settings", "sound", true)

    if sound_enabled:
        click_player.play()
        await click_player.finished
        
    get_tree().change_scene_to_file(MENU_SCENE)