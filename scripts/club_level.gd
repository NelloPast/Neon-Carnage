extends "res://scripts/open_arena.gd"

const ClubFloor = preload("res://scripts/club_floor.gd")
const DANCE_HEARING_SCALE := 0.6

func _on_player_shot(origin: Vector2, hearing_radius: float, listeners: Array[Guard]) -> void:
	if ClubFloor.DANCE.has_point(to_local(origin)):
		hearing_radius *= DANCE_HEARING_SCALE
		floor_art.pulse_tiles(to_local(origin))
	super._on_player_shot(origin, hearing_radius, listeners)

func _reset_encounter() -> void:
	super._reset_encounter()
	floor_art.reset_lights()

func _process(delta: float) -> void:
	super._process(delta)
	floor_art.track_dancer(player.position)
