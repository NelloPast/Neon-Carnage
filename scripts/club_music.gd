extends AudioStreamPlayer

const Track = preload("res://assets/audio/club_loop.wav")
const Floor = preload("res://scripts/club_floor.gd")
const INSIDE_VOLUME := -12.0
const STREET_VOLUME := -25.0
const PAUSE_ATTENUATION := 7.0

@onready var player := $"../Player" as Node2D

func _ready() -> void:
	var track := Track.duplicate() as AudioStreamWAV
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_begin = 0
	track.loop_end = roundi(track.get_length() * track.mix_rate)
	stream = track
	volume_db = _target_volume()
	play()

func _process(delta: float) -> void:
	volume_db = lerpf(volume_db, _target_volume(), 1.0 - exp(-5.0 * delta))

func _target_volume() -> float:
	var outside := player.position.y >= Floor.STREET.position.y
	var location_volume := STREET_VOLUME if outside else INSIDE_VOLUME
	return location_volume - PAUSE_ATTENUATION if get_tree().paused else location_volume
