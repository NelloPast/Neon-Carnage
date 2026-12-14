extends Node

const SAVE_PATH := "user://settings.cfg"

var master_volume := 100
var music_volume := 100
var fullscreen := false
var _dirty := false

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		master_volume = _read_volume(config, "master")
		music_volume = _read_volume(config, "music")
		fullscreen = config.get_value("video", "fullscreen", false) == true
	_apply_audio(&"Master", master_volume)
	_apply_audio(&"Music", music_volume)
	_apply_fullscreen()

func set_master_volume(value: int) -> void:
	master_volume = clampi(value, 0, 100)
	_apply_audio(&"Master", master_volume)
	_dirty = true

func set_music_volume(value: int) -> void:
	music_volume = clampi(value, 0, 100)
	_apply_audio(&"Music", music_volume)
	_dirty = true

func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	_apply_fullscreen()
	_dirty = true

func save() -> void:
	if not _dirty:
		return
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("video", "fullscreen", fullscreen)
	var error := config.save(SAVE_PATH)
	_dirty = error != OK
	if _dirty:
		push_warning("Could not save game settings: %s" % error_string(error))

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()

func _read_volume(config: ConfigFile, key: String) -> int:
	var value: Variant = config.get_value("audio", key, 100)
	return clampi(int(value), 0, 100) if value is int or value is float else 100

func _apply_audio(bus_name: StringName, percent: int) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(bus_index, percent == 0)
	AudioServer.set_bus_volume_linear(bus_index, maxf(0.001, percent / 100.0))

func _apply_fullscreen() -> void:
	if DisplayServer.get_name() != "headless":
		get_window().mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
