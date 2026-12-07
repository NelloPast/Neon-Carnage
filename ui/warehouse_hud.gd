extends CanvasLayer

signal start_requested
signal resume_requested
signal restart_requested
signal quit_requested
signal pause_requested

const TitleBackdrop = preload("res://ui/title_backdrop.gd")
const Item = preload("res://scripts/ground_pickup.gd")
const MapView = preload("res://ui/warehouse_map.gd")
const INK := Color("#2b2036")
const CARD := Color("#403145")
const PAPER := Color("#fae7bf")
const MINT := Color("#a9e0bd")
const PINK := Color("#ff937f")
const MUTED := Color("#d9c4b5")

var ui := Control.new()
var play_ui := Control.new()
var overlay := Control.new()
var title_ui := Control.new()
var title_start: Button
var display_font := SystemFont.new()
var mini_map = MapView.new()
var large_map = MapView.new()
var objective: Label
var equipment: Label
var ammo: Label
var equipment_hint: Label
var pickup_prompt: Label
var pickup_panel: Panel
var respawn_prompt: Control
var respawn_flash := ColorRect.new()
var respawn_tween: Tween
var guard_alert: Label
var status_heading: Label
var lesson_hint: Label
var progress: Label
var briefing: Label
var description: Label
var primary: Button
var secondary: Button
var view := "title"

func setup(bounds: Rect2, walls: Array[Rect2], rooms: Array[Rect2]) -> void:
	display_font.font_names = PackedStringArray(["Consolas", "Cascadia Mono", "Arial"])
	display_font.font_weight = 650
	add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mount(play_ui, ui, Rect2(0, 0, 1280, 720))
	_mount(overlay, ui, Rect2(0, 0, 1280, 720))
	_mount(title_ui, ui, Rect2(0, 0, 1280, 720))
	_build_title()
	_build_play_ui()
	_build_overlay()
	for map_view in [mini_map, large_map]:
		map_view.bounds = bounds
		map_view.walls = walls
		map_view.rooms = rooms

func set_station(index: int) -> void:
	status_heading.text = "УЧЕБНЫЙ ЗАЛ  %02d / 04" % [index + 1]
	guard_alert.hide()
	for map_view in [mini_map, large_map]:
		map_view.active_room = index
		map_view.queue_redraw()

func set_lesson(title: String, hint: String, counter: String) -> void:
	objective.text = title
	progress.text = counter
	lesson_hint.text = hint

func set_equipment(kind: Item.Kind, loaded: int, spare: int, reload_left: float, nearby: Item) -> void:
	equipment.text = Item.label_for(kind).to_upper()
	var has_pistol := kind == Item.Kind.PISTOL
	ammo.text = "%02d / %02d" % [loaded, spare] if has_pistol else "—"
	ammo.modulate = PINK if has_pistol and loaded == 0 else PAPER
	if reload_left > 0.0:
		equipment_hint.text = "ПЕРЕЗАРЯДКА"
	elif has_pistol and loaded == 0 and spare == 0:
		equipment_hint.text = "НЕТ ПАТРОНОВ"
	elif has_pistol:
		equipment_hint.text = "R  ПЕРЕЗАРЯДКА"
	elif kind == Item.Kind.KNIFE:
		equipment_hint.text = "ЛКМ  ВЗМАХ"
	else:
		equipment_hint.text = "E  ПОДОБРАТЬ"
	pickup_panel.visible = nearby != null
	pickup_prompt.visible = nearby != null
	if nearby == null:
		return
	if nearby.kind == Item.Kind.AMMO:
		pickup_prompt.text = ("E  ПАТРОНЫ +%d" % nearby.reserve) if has_pistol else "ДЛЯ ПАТРОНОВ НУЖЕН ПИСТОЛЕТ"
	else:
		pickup_prompt.text = "E  ПОДОБРАТЬ · " + Item.label_for(nearby.kind).to_upper()

func set_player(position_on_map: Vector2) -> void:
	for map_view in [mini_map, large_map]:
		map_view.player_position = position_on_map
		map_view.queue_redraw()

func show_title() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	view = "title"
	overlay.hide()
	play_ui.hide()
	title_ui.show()
	title_start.grab_focus()

func show_pause() -> void:
	_show_overlay("pause", "Пауза", "Твоя позиция и текущий учебный зал отмечены на плане.", "Продолжить", "Начать заново")

func set_guard_alert(active: bool) -> void:
	guard_alert.visible = active

func set_respawn_wait(active: bool) -> void:
	respawn_prompt.visible = active

func flash_respawn() -> void:
	if respawn_tween != null:
		respawn_tween.kill()
	respawn_flash.color = Color("#d34e76", 0.42)
	respawn_flash.show()
	respawn_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	respawn_tween.tween_property(respawn_flash, "color:a", 0.0, 0.28)
	respawn_tween.tween_callback(respawn_flash.hide)

func show_complete() -> void:
	_show_overlay("complete", "Полигон пройден", "Все мишени поражены, оба зала с охраной зачищены.", "Пройти ещё раз", "")

func show_play() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	view = "play"
	title_ui.hide()
	overlay.hide()
	play_ui.show()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if view == "play":
			pause_requested.emit()
		elif view == "map":
			show_title()
		elif view == "pause":
			resume_requested.emit()
		get_viewport().set_input_as_handled()

func _build_play_ui() -> void:
	_mount(respawn_flash, play_ui, Rect2(0, 0, 1280, 720))
	respawn_flash.hide()
	_panel(play_ui, Rect2(30, 28, 430, 129), Color(INK, 0.93), Color("#9a6e77"))
	_panel(play_ui, Rect2(30, 28, 4, 129), MINT)
	status_heading = _label(play_ui, Rect2(49, 42, 234, 21), "", 13, MINT)
	progress = _label(play_ui, Rect2(355, 42, 86, 21), "", 13, MINT)
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	objective = _label(play_ui, Rect2(48, 65, 362, 40), "", 27, PAPER)
	guard_alert = _label(play_ui, Rect2(49, 132, 386, 18), "ОХРАНА ПРЕСЛЕДУЕТ ТЕБЯ", 12, PINK)
	guard_alert.hide()
	lesson_hint = _label(play_ui, Rect2(49, 105, 390, 22), "", 14, MUTED)
	_panel(play_ui, Rect2(1050, 28, 200, 106), Color(INK, 0.94), Color("#9a6e77"))
	_label(play_ui, Rect2(1064, 36, 170, 23), "ПОЛИГОН", 13, MINT)
	_mount(mini_map, play_ui, Rect2(1062, 58, 176, 62))
	_panel(play_ui, Rect2(30, 650, 552, 40), Color(INK, 0.94), Color("#9a6e77"))
	_label(play_ui, Rect2(43, 652, 138, 36), "WASD   Движение", 14, PAPER)
	_label(play_ui, Rect2(187, 652, 96, 36), "ЛКМ   Огонь", 14, PAPER)
	_label(play_ui, Rect2(300, 652, 105, 36), "G   Бросить", 14, PAPER)
	_label(play_ui, Rect2(448, 652, 114, 36), "ESC   Пауза", 14, MUTED)
	_panel(play_ui, Rect2(1024, 601, 226, 89), INK, Color("#9a6e77"))
	equipment = _label(play_ui, Rect2(1037, 608, 110, 28), "", 16, MINT)
	ammo = _label(play_ui, Rect2(1144, 607, 95, 33), "", 21, PAPER)
	ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	equipment_hint = _label(play_ui, Rect2(1037, 648, 197, 26), "", 14, MUTED)
	pickup_panel = Panel.new()
	_mount(pickup_panel, play_ui, Rect2(623, 650, 367, 40))
	pickup_panel.add_theme_stylebox_override("panel", _style(INK, Color("#9a6e77")))
	pickup_prompt = _label(play_ui, Rect2(638, 654, 337, 32), "", 14, PAPER)
	pickup_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pickup_panel.hide()
	pickup_prompt.hide()
	respawn_prompt = Control.new()
	_mount(respawn_prompt, play_ui, Rect2(414, 574, 452, 38))
	_panel(respawn_prompt, Rect2(0, 0, 452, 38), INK, Color("#9a6e77"))
	_panel(respawn_prompt, Rect2(0, 0, 4, 38), PINK)
	var prompt := _label(respawn_prompt, Rect2(8, 0, 436, 38), "Мышь · осмотреться    WASD / ЛКМ · начать", 15, PAPER)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	respawn_prompt.hide()

func _build_title() -> void:
	var backdrop = TitleBackdrop.new()
	_mount(backdrop, title_ui, Rect2(0, 0, 1280, 720))
	_panel(title_ui, Rect2(80, 377, 43, 3), Color("#ef9a98"))
	_label(title_ui, Rect2(138, 365, 390, 26), "НОЧНАЯ СМЕНА / ПОЛИГОН", 18, Color("#f5c5aa"))
	title_start = _title_button(435, "Начать обучение", true)
	var plan := _title_button(504, "План полигона", false)
	var quit := _title_button(566, "Выйти", false)
	title_start.pressed.connect(func() -> void: start_requested.emit())
	plan.pressed.connect(func() -> void:
		_show_overlay("map", "План полигона", "Четыре зала: прицеливание, стрельба из-за укрытий и два боя с охраной.", "Назад в меню", "")
	)
	quit.pressed.connect(func() -> void: quit_requested.emit())

func _title_button(top: float, value: String, bright: bool) -> Button:
	var button := _button(title_ui, Rect2(80, top, 320, 54), value, bright)
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_stylebox_override("normal", _style(Color("#f0bd90") if bright else Color("#3d2d43"), Color("#bc8288")))
	button.add_theme_stylebox_override("hover", _style(Color("#f7e7ab") if bright else MINT, Color("#fff1c9")))
	button.add_theme_stylebox_override("pressed", _style(Color("#eaa792") if bright else Color("#58435c"), Color("#e6b1a3")))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, Color("#f7ddb5")))
	return button

func _build_overlay() -> void:
	_panel(overlay, Rect2(0, 0, 1280, 720), Color(0.16, 0.09, 0.17, 0.88))
	_panel(overlay, Rect2(42, 41, 1196, 638), Color(0.15, 0.09, 0.17, 0.94), Color("#bb8382"))
	_panel(overlay, Rect2(42, 41, 503, 3), MINT)
	_panel(overlay, Rect2(1053, 676, 185, 3), PINK)
	_label(overlay, Rect2(80, 76, 500, 24), "NEON CARNAGE   /   ПОЛИГОН", 19, MINT)
	briefing = _label(overlay, Rect2(80, 155, 514, 100), "", 58, PAPER)
	description = _label(overlay, Rect2(84, 274, 486, 77), "", 21, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primary = _button(overlay, Rect2(84, 400, 286, 58), "", true)
	secondary = _button(overlay, Rect2(84, 473, 286, 49), "", false)
	var quit := _button(overlay, Rect2(84, 594, 150, 43), "Выйти", false)
	primary.pressed.connect(_activate_primary)
	secondary.pressed.connect(func() -> void: restart_requested.emit())
	quit.pressed.connect(func() -> void: quit_requested.emit())
	_panel(overlay, Rect2(618, 182, 568, 335), CARD, Color("#9a6e77"))
	_label(overlay, Rect2(644, 202, 272, 29), "ПЛАН ПОЛИГОНА", 15, MINT)
	_mount(large_map, overlay, Rect2(643, 242, 518, 215))
	_label(overlay, Rect2(644, 468, 508, 30), "●  Ты                 ▣  Текущий зал", 15, MUTED)

func _show_overlay(mode: String, title: String, detail: String, action: String, alternative: String) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	view = mode
	title_ui.hide()
	play_ui.hide()
	briefing.text = title
	description.text = detail
	primary.text = action
	secondary.text = alternative
	secondary.visible = not alternative.is_empty()
	overlay.show()
	primary.grab_focus()

func _activate_primary() -> void:
	match view:
		"map": show_title()
		"pause": resume_requested.emit()
		"complete": restart_requested.emit()

func _mount(control: Control, parent: Control, bounds: Rect2) -> void:
	parent.add_child(control)
	control.position = bounds.position
	control.size = bounds.size
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _panel(parent: Control, bounds: Rect2, fill: Color, border := Color.TRANSPARENT) -> void:
	var panel := Panel.new()
	_mount(panel, parent, bounds)
	panel.add_theme_stylebox_override("panel", _style(fill, border))

func _label(parent: Control, bounds: Rect2, value: String, pixels: int, tint: Color) -> Label:
	var label := Label.new()
	_mount(label, parent, bounds)
	label.add_theme_font_override("font", display_font)
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = value
	return label

func _button(parent: Control, bounds: Rect2, value: String, bright: bool) -> Button:
	var button := Button.new()
	_mount(button, parent, bounds)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.text = value
	button.add_theme_font_override("font", display_font)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", INK if bright else PAPER)
	button.add_theme_color_override("font_hover_color", INK if bright else MINT)
	button.add_theme_color_override("font_focus_color", INK if bright else PAPER)
	button.add_theme_color_override("font_pressed_color", INK if bright else PAPER)
	button.add_theme_stylebox_override("normal", _style(MINT if bright else CARD, Color("#446073")))
	button.add_theme_stylebox_override("hover", _style(Color("#bbffec") if bright else Color("#24364b"), MINT))
	button.add_theme_stylebox_override("pressed", _style(Color("#71ccbe") if bright else Color("#202f44"), MINT))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, PINK))
	return button

func _style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	return style
