extends RefCounted

const PISTOL: Array[String] = [
	"....................oo..",
	".ooooooooooooooooooooo..",
	".oolllllllllllllllllsso.",
	"oossssssssssssssssssssoo",
	"oossdsdsdssssslllllsssdo",
	"oossdsdsdsssssssssssssoo",
	".oddddddddddddddddddooo.",
	".ooosssssssssssooo......",
	".oogggggoosooooooo......",
	"..ohggggoos...do........",
	"..ohghggooo...do........",
	".oghghggoooooooo........",
	".oggghggoo..............",
	".oddddddoo..............",
	"oooooooooo..............",
]
const HELD_PISTOL_ORIGIN := Vector2(11, -4.5)
const HELD_PISTOL_MUZZLE := Vector2(32, 0)
const HELD_KNIFE_SCALE := 0.92
const HELD_PISTOL: Array[String] = [
	"..ooo...........oo...",
	".ooooooooooooooooooo.",
	".odssddssssssssssldo.",
	"oolllddllllllsssslsoo",
	"oddddoossssssdddabsdo",
	"oodssddssssssddddsdoo",
	".oddddddddddddddddoo.",
	".ooooooooooooooooooo.",
	"..ooo...........oo...",
]
const HELD_MICRO: Array[String] = [
	".....oooo......oooo.........",
	"...oooooooooooooooooo.......",
	".ooodssssdldldldldddoo..ooo.",
	"oodllssssssssssssssdsooooooo",
	"oddssdddoooddddddaaodllllsso",
	"oddssddddddddddddddodsdddddo",
	"ooddddddsdsdsdsdsdddoooooooo",
	".oooooooooooooooooooo...ooo.",
	".....oooo......oooo.........",
]
const HELD_SHOTGUN: Array[String] = [
	"ooooooo.........ooooooooooo.............",
	"ohhhhhooooooo..ooghhhhhhhoo..........oo.",
	"ohhggggggooooooogagagagaggoooooooooooooo",
	"ogggghgggodsllssllllllllllsllllllllllaso",
	"oggggggggodsdddsssssssssssssssssssssssdo",
	"oggggggggodddddddddddddddddddddddddddddo",
	"ohgggggggooooooogagagagaggoooooooooooooo",
	"ogggggooooooo..ooggggggggoo..........oo.",
	"ooooooo.........ooooooooooo.............",
]
const FLAMER: Array[String] = [
	"..oooooooooooooooooooo..........ooo",
	".odbaaaaaaadbbbbbbaaaao........oabo",
	"odlbllllaaldllllllaaaaooooooooooabo",
	"odsbaaaaaaadsdddddsssdosllllllsoabo",
	"oddddddddddddddddddssdossssssssoabo",
	"oddddddddddddddddddssdoddddddddoabo",
	"odsbbbbbbbbdsddddddssdooooooooooabo",
	".odbaaaaaaadbbbbbbaaaao........oabo",
	"..oooooooooooooooooooo..........ooo",
]

const KNIFE: Array[String] = [
	".........................",
	".........................",
	"........oooooooooooooo...",
	"........oaollllllllllooo.",
	"oooooooooaosssssssssssslo",
	"ogghgghgoaossdddddddsssoo",
	"ogghgghgoaossssssssslloo.",
	"ogghgghgoaollllllllloo...",
	"oooooooooaoooooooooooo...",
	"........ooo..............",
	".........................",
]

const MICRO_SMG: Array[String] = [
	"........................",
	"...oo............oo.....",
	"..ooooooooooooooooooo...",
	".odllsssssssssssssdsoooo",
	"odssssssdddsdsdssssssdso",
	"odddssssddsdsdsdddoooooo",
	".oooooosooooossooo......",
	"......oddo..osso........",
	"......oddo..oddo........",
	"......oddo..oddo........",
	"......ooo...oddo........",
	"............oooo........",
]

const SHOTGUN: Array[String] = [
	".......................................",
	".........................ooooooooooooo.",
	"oooooooooooooooooooooooooolllllllddsso.",
	"ogghhgggddsssssshhhhggggddssssddddssso.",
	"oghgggggddssssssgggggghgdsssssssssssso.",
	"ooggggooodddddddggghgghgdooooooooooooo.",
	"..oooo..ooooooooooooooooo..............",
	".......................................",
]

const PALETTE := {
	"o": Color("#291e36"),
	"s": Color("#8a9cae"),
	"l": Color("#e3e6d0"),
	"d": Color("#56627d"),
	"g": Color("#785365"),
	"h": Color("#b08178"),
	"a": Color("#ffb358"),
	"b": Color("#ff455e"),
}

static var held_micro_sprite: ImageTexture
static var held_shotgun_sprite: ImageTexture
static var flamer_sprite: ImageTexture

static func held_micro() -> ImageTexture:
	if held_micro_sprite == null:
		held_micro_sprite = _make_texture(HELD_MICRO)
	return held_micro_sprite

static func held_shotgun() -> ImageTexture:
	if held_shotgun_sprite == null:
		held_shotgun_sprite = _make_texture(HELD_SHOTGUN)
	return held_shotgun_sprite

static func flamer() -> ImageTexture:
	if flamer_sprite == null:
		flamer_sprite = _make_texture(FLAMER)
	return flamer_sprite

static var pistol_sprite: ImageTexture
static var held_pistol_sprite: ImageTexture
static var knife_sprite: ImageTexture
static var micro_smg_sprite: ImageTexture
static var shotgun_sprite: ImageTexture

static func pistol() -> ImageTexture:
	if pistol_sprite == null:
		pistol_sprite = _make_texture(PISTOL)
	return pistol_sprite

static func held_pistol() -> ImageTexture:
	if held_pistol_sprite == null:
		held_pistol_sprite = _make_texture(HELD_PISTOL)
	return held_pistol_sprite

static func knife() -> ImageTexture:
	if knife_sprite == null:
		knife_sprite = _make_texture(KNIFE)
	return knife_sprite

static func micro_smg() -> ImageTexture:
	if micro_smg_sprite == null:
		micro_smg_sprite = _make_texture(MICRO_SMG)
	return micro_smg_sprite

static func shotgun() -> ImageTexture:
	if shotgun_sprite == null:
		shotgun_sprite = _make_texture(SHOTGUN)
	return shotgun_sprite

static func _make_texture(rows: Array[String]) -> ImageTexture:
	var surface := Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			var color := rows[y][x]
			if color != ".":
				surface.set_pixel(x, y, PALETTE[color])
	return ImageTexture.create_from_image(surface)
