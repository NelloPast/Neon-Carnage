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
const HELD_PISTOL_ORIGIN := Vector2(10.2, -4.5)
const HELD_PISTOL_MUZZLE := Vector2(30.3, 0)
const HELD_KNIFE_SCALE := 0.92
const HELD_PISTOL: Array[String] = [
	"..oo............ooo..",
	".ooooooooooooooooooo.",
	".odddssssssssssslddo.",
	"odllldsssssssssssldoo",
	"oddooodssssssssssdoo.",
	"odllldsssssssssssldoo",
	".odddssssssssssslddo.",
	".ooooooooooooooooooo.",
	"..oo............ooo..",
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

const PALETTE := {
	"o": Color("#291e36"),
	"s": Color("#8a9cae"),
	"l": Color("#e3e6d0"),
	"d": Color("#56627d"),
	"g": Color("#785365"),
	"h": Color("#b08178"),
	"a": Color("#d3a376"),
}

static var pistol_sprite: ImageTexture
static var held_pistol_sprite: ImageTexture
static var knife_sprite: ImageTexture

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

static func _make_texture(rows: Array[String]) -> ImageTexture:
	var surface := Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			var color := rows[y][x]
			if color != ".":
				surface.set_pixel(x, y, PALETTE[color])
	return ImageTexture.create_from_image(surface)
