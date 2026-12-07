extends RefCounted

enum Cue {
	PISTOL, GUARD_PISTOL, EMPTY, RELOAD_OUT, RELOAD_IN, PICKUP, DROP,
	KNIFE, FOOTSTEP, TARGET, RICOCHET, FALL, GATE, CAUGHT, COMPLETE, MICRO_SMG, SHOTGUN,
}

const STREAMS: Array[AudioStream] = [
	preload("res://assets/audio/pistol.wav"),
	preload("res://assets/audio/pistol.wav"),
	preload("res://assets/audio/empty.wav"),
	preload("res://assets/audio/reload_out.wav"),
	preload("res://assets/audio/reload_in.wav"),
	preload("res://assets/audio/pickup.wav"),
	preload("res://assets/audio/drop.wav"),
	preload("res://assets/audio/knife.wav"),
	preload("res://assets/audio/footstep.wav"),
	preload("res://assets/audio/target.wav"),
	preload("res://assets/audio/ricochet.wav"),
	preload("res://assets/audio/fall.wav"),
	preload("res://assets/audio/gate.wav"),
	preload("res://assets/audio/caught.wav"),
	preload("res://assets/audio/complete.wav"),
	preload("res://assets/audio/micro_smg.wav"),
	preload("res://assets/audio/shotgun.wav"),
]
const LEVELS_DB: Array[float] = [
	-5.0, -9.0, -10.0, -9.0, -9.0, -10.0, -13.0,
	-9.0, -13.0, -10.0, -15.0, -10.0, -8.0, -9.0, -9.0,
	-8.0, -5.0,
]

static func play(source: Node2D, cue: Cue, offset := Vector2.ZERO) -> void:
	var effect := AudioStreamPlayer2D.new()
	effect.stream = STREAMS[cue]
	effect.volume_db = LEVELS_DB[cue]
	effect.max_distance = 710.0
	effect.attenuation = 2.0
	effect.process_mode = Node.PROCESS_MODE_ALWAYS
	match cue:
		Cue.FOOTSTEP: effect.pitch_scale = randf_range(0.90, 1.10)
		Cue.GUARD_PISTOL: effect.pitch_scale = 0.9
		Cue.PISTOL: effect.pitch_scale = randf_range(0.97, 1.04)
	# Keep the sound at the event position when its source moves or disappears.
	var level := source.get_tree().current_scene
	if level == null:
		level = source.get_parent()
	level.add_child(effect)
	effect.global_position = source.global_position + offset
	effect.finished.connect(effect.queue_free)
	effect.play()
