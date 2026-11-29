extends CanvasLayer

signal start_requested
signal resume_requested
signal restart_requested
signal quit_requested
signal pause_requested

const TitleBackdrop = preload("res://ui/title_backdrop.gd")
const MapView = preload("res://ui/warehouse_map.gd")
const INK := Color("#0d1322")
const CARD := Color("#141c2b")
const PAPER := Color("#f2eadb")
const MINT := Color("#91f7df")
const PINK := Color("#ff8bb1")
const MUTED := Color("#adbbcc")

var ui := Control.new()
var play_ui := Control.new()
var overlay := Control.new()
var title_ui := Control.new()
var title_start: Button
var display_font := SystemFont.new()
var mini_map = MapView.new()
var large_map = MapView.new()
var objective: Label
var guard_alert: Label
var progress: Label
var briefing: Label
var description: Label
var primary: Button
var secondary: Button
var view := "title"
var target_count := 0

func setup(bounds: Rect2, walls: Array[Rect2], targets: Array[Vector2]) -> void:
	display_font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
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
		map_view.targets = targets
	target_count = targets.size()

func set_route(index: int, destination: String) -> void:
	objective.text = destination
	progress.text = "%02d / %02d" % [index + 1, target_count]
	for map_view in [mini_map, large_map]:
		map_view.checkpoint = index
		map_view.queue_redraw()

func set_player(position_on_map: Vector2) -> void:
	for map_view in [mini_map, large_map]:
		map_view.player_position = position_on_map
		map_view.queue_redraw()

func show_title() -> void:
	view = "title"
	overlay.hide()
	play_ui.hide()
	title_ui.show()
	title_start.grab_focus()

func show_pause() -> void:
	_show_overlay("pause", "Пауза", "Маршрут и текущая позиция отмечены на карте.", "Продолжить", "Начать заново")

func set_guard_alert(active: bool) -> void:
	guard_alert.visible = active

func show_caught() -> void:
	_show_overlay("caught", "Тебя заметили", "Охрана догнала тебя. На новой попытке можно обойти патрули через соседний проход.", "Повторить попытку", "")

func show_complete() -> void:
	for map_view in [mini_map, large_map]:
		map_view.checkpoint = target_count
		map_view.queue_redraw()
	_show_overlay("complete", "Маршрут пройден", "Все контрольные точки отмечены. Ты вернулся к погрузочной рампе.", "Пройти ещё раз", "")

func show_play() -> void:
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
	_panel(play_ui, Rect2(30, 28, 323, 109), Color(INK, 0.93), Color("#3a5362"))
	_panel(play_ui, Rect2(30, 28, 4, 109), MINT)
	_label(play_ui, Rect2(49, 42, 200, 21), "КОНТРОЛЬНАЯ ТОЧКА", 13, MINT)
	progress = _label(play_ui, Rect2(255, 42, 80, 21), "", 13, MINT)
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	objective = _label(play_ui, Rect2(48, 65, 290, 40), "", 27, PAPER)
	guard_alert = _label(play_ui, Rect2(49, 109, 286, 17), "ОХРАНА ПРЕСЛЕДУЕТ ТЕБЯ", 12, PINK)
	guard_alert.hide()
	_panel(play_ui, Rect2(1050, 28, 200, 167), Color(INK, 0.94), Color("#3a5362"))
	_label(play_ui, Rect2(1064, 36, 170, 23), "СКЛАД", 13, MINT)
	_mount(mini_map, play_ui, Rect2(1062, 58, 176, 124))
	_panel(play_ui, Rect2(30, 650, 295, 40), Color(INK, 0.94), Color("#3a5362"))
	_label(play_ui, Rect2(43, 652, 138, 36), "WASD   Движение", 14, PAPER)
	_label(play_ui, Rect2(197, 652, 114, 36), "ESC   Пауза", 14, MUTED)

func _build_title() -> void:
	var backdrop = TitleBackdrop.new()
	_mount(backdrop, title_ui, Rect2(0, 0, 1280, 720))
	var logo_font := SystemFont.new()
	logo_font.font_names = PackedStringArray(["Arial Black", "Segoe UI Black", "Arial"])
	logo_font.font_weight = 900
	logo_font.font_italic = true
	_logo_line("NEON", Rect2(80, 83, 580, 142), 133, Color("#fff2aa"), logo_font)
	_logo_line("CARNAGE", Rect2(66, 205, 710, 135), 103, Color("#ff71b7"), logo_font)
	_panel(title_ui, Rect2(80, 366, 43, 3), Color("#83f0ee"))
	_label(title_ui, Rect2(138, 353, 275, 26), "НОЧНАЯ СМЕНА", 18, Color("#b4f8f1"))
	title_start = _title_button(435, "Войти на склад", true)
	var plan := _title_button(504, "План склада", false)
	var quit := _title_button(566, "Выйти", false)
	title_start.pressed.connect(func() -> void: start_requested.emit())
	plan.pressed.connect(func() -> void:
		_show_overlay("map", "План склада", "Избегай охраны, отмечай контрольные точки и вернись к рампе.", "Назад в меню", "")
	)
	quit.pressed.connect(func() -> void: quit_requested.emit())

func _logo_line(value: String, bounds: Rect2, pixels: int, tint: Color, font: Font) -> void:
	var shadow := _label(title_ui, Rect2(bounds.position + Vector2(8, 10), bounds.size), value, pixels, Color("#76266d"))
	shadow.add_theme_font_override("font", font)
	shadow.rotation_degrees = -8
	var face := _label(title_ui, bounds, value, pixels, tint)
	face.add_theme_font_override("font", font)
	face.add_theme_constant_override("outline_size", 6)
	face.add_theme_color_override("font_outline_color", Color("#20102d"))
	face.rotation_degrees = -8

func _title_button(top: float, value: String, bright: bool) -> Button:
	var button := _button(title_ui, Rect2(80, top, 320, 54), value, bright)
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_stylebox_override("normal", _style(Color("#ff81ba") if bright else Color("#281633"), Color("#a9548e")))
	button.add_theme_stylebox_override("hover", _style(Color("#ffd39e") if bright else MINT, Color("#fff1c9")))
	button.add_theme_stylebox_override("pressed", _style(Color("#e49ccc") if bright else Color("#493250"), Color("#f6b2d5")))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, Color("#b8f5f0")))
	return button

func _build_overlay() -> void:
	_panel(overlay, Rect2(0, 0, 1280, 720), Color(0.035, 0.052, 0.090, 0.83))
	_panel(overlay, Rect2(42, 41, 1196, 638), Color(0.039, 0.059, 0.102, 0.86), Color("#42556a"))
	_panel(overlay, Rect2(42, 41, 503, 3), MINT)
	_panel(overlay, Rect2(1053, 676, 185, 3), PINK)
	_label(overlay, Rect2(80, 76, 500, 24), "NEON CARNAGE   /   СКЛАД", 19, MINT)
	briefing = _label(overlay, Rect2(80, 155, 514, 100), "", 58, PAPER)
	description = _label(overlay, Rect2(84, 274, 486, 77), "", 21, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primary = _button(overlay, Rect2(84, 400, 286, 58), "", true)
	secondary = _button(overlay, Rect2(84, 473, 286, 49), "", false)
	var quit := _button(overlay, Rect2(84, 594, 150, 43), "Выйти", false)
	primary.pressed.connect(_activate_primary)
	secondary.pressed.connect(func() -> void: restart_requested.emit())
	quit.pressed.connect(func() -> void: quit_requested.emit())
	_panel(overlay, Rect2(618, 126, 568, 463), CARD, Color("#3a5362"))
	_label(overlay, Rect2(644, 145, 272, 29), "ПЛАН СКЛАДА", 15, MINT)
	_mount(large_map, overlay, Rect2(643, 188, 518, 344))
	_label(overlay, Rect2(644, 538, 508, 30), "●  Ты                 ●  Следующая точка", 15, MUTED)

func _show_overlay(mode: String, title: String, detail: String, action: String, alternative: String) -> void:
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
		"complete", "caught": restart_requested.emit()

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
	style.set_border_width_all(1)
	return style
