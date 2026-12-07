@tool
extends RefCounted

const Art = preload("res://scripts/runner_sprites.gd")
const POSES := [
	[
		"......................................",
		"..........................ooo.........",
		"........................oofffo........",
		".......................oofffffo.......",
		"......................oooffssfo.......",
		"..ooo................oovjosssoo.......",
		".oobbo..............oovjjjoooo........",
		".obbbbo.............ovjjj.............",
		".obbbbboo.........ooooooo....oooooo...",
		".ooobbooooo......oojjjjjjoo.ooohhkho..",
		"..oooooodddoo...oolllllljjccofffhkkho.",
		"..ooooddddddddooollllllllcccffffffkkho",
		"...ooooddddddddojlllllljjjccfffffffkho",
		"......oooddddddojjjjjjjjjjjcfffffffhho",
		".........oodooojjjjjjjvvvvjofsffsshho.",
		".........ooppppojvvvvvvvvvvoosssshhoo.",
		"......ooopppqqqqoovvvooooooo.osshhoo..",
		".....ooopqqqqqpppoooojjjjoo....ooo....",
		"....oopppqqooooooo.ojjjjjo............",
		"...oooopoooooo....jjjjjoo.............",
		"..obbboooo......jjjoooo...............",
		".obbbbboo...ooojjjoo..................",
		".obbbboo...oofffjoo...................",
		"..oooo......offooo....................",
		".............oo.......................",
		"......................................",
		"......................................",
	],
	[
		"......................................",
		"......................................",
		"......................................",
		"...................................oo.",
		"..................................offo",
		"...............................ooofffo",
		"..........................oooooojjfffo",
		".......................oooojjjjjjjofo.",
		"......................oojjjlllljjooo..",
		"...ooooo..............oooolljjjjoo....",
		".obbboddoooooo.....oooojjjooooooooo...",
		"obbbboqqqdddddooooojjllllljooohkkkkh..",
		".obboodddddqqqqqojllllllllljohkkkaakh.",
		"..oooooodddddddojlllllllllljohhkhhhkho",
		".........oooodojllllljjjjljjohhhhhhhho",
		"....ooooooooooojjjjjjjjjjjjjohhhhhhffo",
		"..ooooooopppppoojjjjjjjvvvvjohhhhfffso",
		".obbbbopqqqqqqqojvvvvvvvvvvooohhfffss.",
		".obbbboppppppppoojvvvvvooooo..ohhfss..",
		".obooopoooooppppooojooovvoo......oo...",
		"..ooo.......oooo..oovvvvoo............",
		"...........offfoovvvvvvoo.............",
		"..........offfffooooooo...............",
		"..........offffoo.....................",
		"...........ooooo......................",
		"......................................",
		"......................................",
	],
	[
		"......................................",
		"......................................",
		"......................................",
		"......................................",
		"..............................ooo.....",
		".......................oooo..oofff....",
		"......................ovvvvvovvfff....",
		"........oooooo.......ovvvvvvvvfffo....",
		".......ooppqqqoo.....ovvvvvvvoooooo...",
		"......ooppqqqqqooo..oooooooooohhkkkh..",
		"....oooppppppqqqqoooojljjoooohhkkkkkh.",
		"..obbboopooppppqqqoojlllljooohhhkkkkho",
		".obbbbbooooopppppqojlllllljohfffhhhkho",
		"obbbbbbooooooppppojlljllllljfffffhhhho",
		"obbbboo.oodqoopppojljjjjllljofffffffho",
		".ooooo.ooddddoopojjjjjjjjooojofssssho.",
		".......oodddooooojjjjjjvvojoooohssoo..",
		".....ooodddoo..ooovvvvvvoojjoo...oo...",
		"....oooodddo....oojvvvvvojjjjo........",
		"...oobbboddo......ojvvvoojjjjo........",
		"...obbbbboo........oooojjjjjo.........",
		"...obbbbbo.........offjjjjjoo.........",
		"..obbbbboo........offffjjooo..........",
		"...obbooo..........offfooo............",
		"....oo...............oo...............",
		"......................................",
		"......................................",
	],
	[
		".......................oo.............",
		"...........oooo.......ofooo...........",
		".........oobbboooo...offffoo..........",
		"........obbbbbbopoo..offfffoo.........",
		"........obbbbbooqpoo..oooffoo.........",
		"........oobbbbopqqpo....oojjoo........",
		".........oobbooppqqoo....ojjjo........",
		"..........oo...oppqpo....ojjjo........",
		"................opqpo...ojjjoo........",
		"................opqqpo..ojjjo.oooooo..",
		"................opqqpooooojoooohkkkko.",
		"...............oppqooojjjjooooffhkkkk.",
		"...............oppojjllllljjoffffhhkko",
		"..............oooojlllllllloffffffffho",
		"...........ooodddolllllllllohfssffsfho",
		"..ooooooooodddddqojlllllljjjohsssssho.",
		".obbbooddddqqqqqojjjjjjjjvvvjoohssoo..",
		"obbbboodqqqqqqqdojjvjjjvvvvvoooooo....",
		"obbbbboddddddddddojjvvvvvvoovvvo......",
		".obbboodddooooooooojjjvvvoovlllvo.....",
		"..oooooooo.........oooooooovvvvlvo....",
		"...........................ooovvvo....",
		"..............................ovoooo..",
		"..............................ooofffo.",
		"...............................ooffffo",
		"................................ooffoo",
		"..................................ooo.",
	],
	[
		"......................................",
		"...................................oo.",
		"...........................ooo...ooffo",
		".........................oovvvoooofffo",
		"........................oovvjjjjofffoo",
		".......................oovvjjjvvvfooo.",
		".......................ovvjjvoooooo...",
		"......................ovvvjvo.........",
		"...ooo................ovvvvo..ooo.....",
		"..oobbooo...........ooooovv.oohhho....",
		".oobbbbodooo......ooojjjjoooohaaaho...",
		".obbbbboddddoooooojjjlllljoohkakkkho..",
		".obbbbboddddddddojllllllllohkkkhhhho..",
		"..obbboooodddddojlllllllllohhkhhhhho..",
		"...oooo...oooooolllllllljjohhhhhhhfo..",
		".........oooppojljjjjjjjvvohhhhhhff...",
		"......ooopqqqqoojjjjjvvvvvvohhhfffo...",
		"..oooooppqpppppoovvvvvvvvvoooooffo.o..",
		".obbboppqpooopppoovvvvvvooojjo.oo.ofo.",
		"obbbbboppo...oooooojjvvvojllljoooofffo",
		"obbbbbooo.........oooojoojlllljjjofffo",
		".obbboo...............oooooojjljjffffo",
		"..ooo........................oojjoffo.",
		"...............................ooooo..",
		"......................................",
		"......................................",
		"......................................",
	],
]

static var cached: Dictionary[Vector3i, ImageTexture] = {}

static func frame(outfit: Art.Outfit, pose: int, complexion := Art.Complexion.OUTFIT_DEFAULT) -> ImageTexture:
	var key := Vector3i(outfit, pose, complexion)
	if cached.has(key):
		return cached[key]
	var coat := Art.body_palettes[outfit]
	var face := Art.character_palette(outfit, complexion)
	var trousers := Art.TROUSERS[outfit]
	var base_hair := face[0]
	var hair_light := face[1]
	match outfit:
		Art.Outfit.DOORMAN:
			base_hair = face[4]
			hair_light = face[3]
		Art.Outfit.TRACKSUIT:
			hair_light = face[2]
		Art.Outfit.BOMBER:
			base_hair = face[1]
			hair_light = face[2]
	var ink := {
		"o": Art.OUTLINE, "j": coat[1], "v": coat[0], "l": coat[2], "c": coat[3],
		"f": face[3], "s": face[4], "h": base_hair, "k": hair_light, "a": face[2],
		"d": trousers.darkened(0.20), "p": trousers, "q": trousers.lightened(0.22),
		"b": Art.SHOES[outfit],
	}
	var pixels: Array = POSES[pose]
	var surface := Image.create_empty(pixels[0].length(), pixels.size(), false, Image.FORMAT_RGBA8)
	for y in pixels.size():
		var row: String = pixels[y]
		for x in row.length():
			var pixel := row[x]
			if pixel != ".":
				surface.set_pixel(x, y, ink[pixel])
	var texture := ImageTexture.create_from_image(surface)
	cached[key] = texture
	return texture
