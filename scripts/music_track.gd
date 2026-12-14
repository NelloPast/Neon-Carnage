extends AudioStreamPlayer

enum Audience { ALWAYS, MENU, LEVEL }

const FADE_SECONDS := 0.45
const PAUSE_ATTENUATION := 7.0
const SILENT_DB := -60.0

@export var audience := Audience.ALWAYS
@export var level_db := -13.0

@onready var hud = $"../HUD"
var gain := 0.0

func _ready() -> void:
	var track := stream.duplicate() as AudioStreamWAV
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_begin = 0
	track.loop_end = roundi(track.get_length() * track.mix_rate)
	stream = track
	if _should_play():
		gain = 1.0
		volume_db = _target_db()
		play()

func _process(delta: float) -> void:
	var active := _should_play()
	gain = move_toward(gain, 1.0 if active else 0.0, delta / FADE_SECONDS)
	var target_db := maxf(SILENT_DB, _target_db() + linear_to_db(maxf(gain, 0.001)))
	if not playing and active:
		volume_db = target_db
		play()
	elif playing:
		volume_db = lerpf(volume_db, target_db, 1.0 - exp(-18.0 * delta))
		if not active and gain == 0.0 and volume_db < -58.0:
			stop()

func _should_play() -> bool:
	var in_menu: bool = hud.view in ["title", "map"] or (hud.view == "settings" and hud.settings_return_view == "title")
	return audience == Audience.ALWAYS or (in_menu == (audience == Audience.MENU))

func _target_db() -> float:
	var duck := get_tree().paused and audience != Audience.MENU
	return level_db - PAUSE_ATTENUATION if duck else level_db
