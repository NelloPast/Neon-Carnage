extends Node2D

enum Kind { UNARMED, KNIFE, PISTOL, AMMO, MICRO_SMG, SHOTGUN, FLAMER }

const Art = preload("res://scripts/weapon_art.gd")
const Sprites = preload("res://scripts/runner_sprites.gd")
const Sound = preload("res://scripts/warehouse_sound.gd")

const PAPER := Color("#f8dfad")
const INK := Color("#34263d")
const Jet = preload("res://scripts/flame_jet.gd")
const PISTOL_CAPACITY := 6
const SHOTGUN_SIDE_RAYS := [-0.22, -0.11, 0.11, 0.22]

var kind := Kind.PISTOL
var rounds := 0
var reserve := 0
var toss_time := 0.0

func _process(delta: float) -> void:
	if toss_time > 0.0:
		toss_time = maxf(0.0, toss_time - delta)
		if toss_time == 0.0:
			Sound.play(self, Sound.Cue.DROP)
		queue_redraw()

static func label_for(item: Kind) -> String:
	match item:
		Kind.FLAMER: return "Огнемёт"
		Kind.KNIFE: return "Нож"
		Kind.PISTOL: return "Пистолет"
		Kind.AMMO: return "Патроны"
		Kind.MICRO_SMG: return "Микро-ПП"
		Kind.SHOTGUN: return "Дробовик"
	return "Пустые руки"

static func capacity_for(item: Kind) -> int:
	match item:
		Kind.PISTOL: return PISTOL_CAPACITY
		Kind.MICRO_SMG: return 18
		Kind.SHOTGUN: return 4
		Kind.FLAMER: return 16
	return 0

static func is_firearm(item: Kind) -> bool:
	return capacity_for(item) > 0

static func stance_for(item: Kind) -> Sprites.Stance:
	match item:
		Kind.KNIFE: return Sprites.Stance.KNIFE
		Kind.PISTOL: return Sprites.Stance.PISTOL
		Kind.MICRO_SMG: return Sprites.Stance.COMPACT
		Kind.FLAMER: return Sprites.Stance.FLAMER
		Kind.SHOTGUN: return Sprites.Stance.LONG_GUN
	return Sprites.Stance.IDLE

static func held_texture(item: Kind) -> ImageTexture:
	match item:
		Kind.PISTOL: return Art.held_pistol()
		Kind.MICRO_SMG: return Art.held_micro()
		Kind.SHOTGUN: return Art.held_shotgun()
		Kind.FLAMER: return Art.flamer()
		_: return Art.knife()

static func held_origin(item: Kind) -> Vector2:
	match item:
		Kind.MICRO_SMG: return Vector2(8, -4.5)
		Kind.FLAMER: return Vector2(6, -4.5)
		Kind.SHOTGUN: return Vector2(4, -4.5)
		Kind.PISTOL: return Art.HELD_PISTOL_ORIGIN
		_: return Vector2(10.7, -4.8)

static func held_scale(item: Kind) -> float:
	return Art.HELD_KNIFE_SCALE if item == Kind.KNIFE else 1.0

static func muzzle(item: Kind) -> Vector2:
	match item:
		Kind.FLAMER: return Vector2(41, 0)
		Kind.MICRO_SMG: return Vector2(36, 0)
		Kind.SHOTGUN: return Vector2(44, 0)
		_: return Art.HELD_PISTOL_MUZZLE

static func fire_cue(item: Kind, enemy := false) -> Sound.Cue:
	match item:
		Kind.MICRO_SMG: return Sound.Cue.MICRO_SMG
		Kind.SHOTGUN: return Sound.Cue.SHOTGUN
		_: return Sound.Cue.GUARD_PISTOL if enemy else Sound.Cue.PISTOL

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	if kind == Kind.AMMO:
		_draw_ammo()
		return

	var sprite := held_texture(kind)
	match kind:
		Kind.PISTOL: sprite = Art.pistol()
		Kind.MICRO_SMG: sprite = Art.micro_smg()
		Kind.SHOTGUN: sprite = Art.shotgun()
	var same_scale := held_scale(kind) * held_texture(kind).get_width() / sprite.get_width()
	var span := Vector2(sprite.get_size()) * same_scale * Sprites.DISPLAY_SCALE
	var at := -span / 2.0
	var lift := -roundf(sin((toss_time / 0.21) * PI) * 12.0)
	var facing := -0.28 + toss_time * 1.8
	draw_set_transform(Vector2(2, 3), facing)
	draw_texture_rect(sprite, Rect2(at, span), false, Color(0.13, 0.08, 0.20, 0.51))
	draw_set_transform(Vector2(0, lift), facing)
	draw_texture_rect(sprite, Rect2(at, span), false)
	draw_set_transform(Vector2.ZERO)

func _draw_ammo() -> void:
	draw_rect(Rect2(-13, -6, 29, 15), INK)
	draw_rect(Rect2(-12, -5, 24, 12), Color("#685253"))
	draw_rect(Rect2(-12, -5, 24, 3), Color("#c59a69"))
	for x in [-8, -2, 4]:
		draw_rect(Rect2(x, -1, 4, 6), PAPER)
