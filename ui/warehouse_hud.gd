extends CanvasLayer

signal start_requested
signal resume_requested
signal restart_requested
signal quit_requested
signal pause_requested
signal club_requested
signal arena_continue_requested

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
var result_ui := Control.new()
var settings_ui := Control.new()
var title_ui := Control.new()
var title_start: Button
var title_settings: Button
var pause_settings: Button
var master_slider: HSlider
var music_slider: HSlider
var fullscreen_toggle: CheckButton
var settings_return_view := "title"
var display_font := SystemFont.new()
var large_map = MapView.new()
var objective: Label
var weapon_card: PanelContainer
var weapon_raised := false
var equipment: Label
var ammo: Label
var equipment_hint: Label
var pickup_prompt: Label
var pickup_panel: PanelContainer
var respawn_prompt: Control
var respawn_flash := ColorRect.new()
var respawn_tween: Tween
var guard_alert: Label
var lesson_hint: Label
var progress: Label
var briefing: Label
var description: Label
var primary: Button
var secondary: Button
var result_title: Label
var result_detail: Label
var result_continue: Button
var result_retry: Button
var view := "title"
var level_name := "ПОЛИГОН"

func setup(bounds: Rect2, walls: Array[Rect2], cover: Array[Rect2], rooms: Array[Rect2], location := "ПОЛИГОН") -> void:
	level_name = location
	display_font.font_names = PackedStringArray(["Consolas", "Cascadia Mono", "Arial"])
	display_font.font_weight = 650
	add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mount(play_ui, ui, Rect2(0, 0, 1280, 720))
	_mount(overlay, ui, Rect2(0, 0, 1280, 720))
	_mount(result_ui, ui, Rect2(0, 0, 1280, 720))
	_mount(title_ui, ui, Rect2(0, 0, 1280, 720))
	_mount(settings_ui, ui, Rect2(0, 0, 1280, 720))
	_build_title()
	_build_play_ui()
	_build_overlay()
	_build_result()
	_build_settings()
	large_map.bounds = bounds
	large_map.walls = walls
	large_map.cover = cover
	large_map.rooms = rooms

func set_station(index: int) -> void:
	guard_alert.hide()
	large_map.active_room = index
	large_map.queue_redraw()

func set_lesson(title: String, hint: String, counter: String) -> void:
	objective.text = title
	progress.text = counter
	progress.visible = not counter.is_empty()
	lesson_hint.text = hint
	lesson_hint.visible = not hint.is_empty()

func set_equipment(kind: Item.Kind, loaded: int, spare: int, reload_left: float, nearby: Item) -> void:
	equipment.text = Item.label_for(kind)
	var has_gun := Item.is_firearm(kind)
	ammo.text = "%02d / %02d" % [loaded, spare] if has_gun else ""
	ammo.visible = has_gun
	ammo.modulate = PINK if has_gun and loaded == 0 else PAPER
	var hint := ""
	if reload_left > 0.0:
		hint = "Перезарядка…"
	elif has_gun and loaded == 0 and spare == 0:
		hint = "Нет патронов"
	elif has_gun and loaded == 0:
		hint = "R · перезарядить"
	equipment_hint.text = hint
	equipment_hint.visible = not hint.is_empty()
	pickup_panel.visible = nearby != null
	if nearby == null:
		return
	if nearby.kind == Item.Kind.AMMO:
		pickup_prompt.text = ("E · патроны +%d" % nearby.reserve) if has_gun else "Для патронов нужно оружие"
	else:
		pickup_prompt.text = "E · подобрать " + Item.label_for(nearby.kind).to_lower()

func set_player(position_on_map: Vector2) -> void:
	large_map.player_position = position_on_map
	# Keep the counter clear of the player when the camera reaches a corner.
	var screen_pos := play_ui.get_global_transform_with_canvas().affine_inverse() * (get_viewport().get_canvas_transform() * position_on_map)
	var normal := Rect2(Vector2(1261, 702) - weapon_card.size, weapon_card.size)
	var raise_card := normal.grow(104.0 if weapon_raised else 72.0).has_point(screen_pos)
	if raise_card != weapon_raised:
		weapon_raised = raise_card
		_place_weapon_card()
	if overlay.visible:
		large_map.queue_redraw()

func show_title() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	view = "title"
	overlay.hide()
	result_ui.hide()
	play_ui.hide()
	title_ui.show()
	title_start.grab_focus()

func show_pause() -> void:
	_show_overlay("pause", "Пауза", "WASD · движение   ЛКМ · атака\nR · перезарядить   E · подобрать   G · бросить", "Продолжить", "Начать заново")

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
	_show_result("warehouse_complete", "Полигон пройден", "Дальше — ночной клуб «Контур».", "В клуб", "Повторить полигон")

func show_club_complete() -> void:
	_show_result("arena_complete", "Клуб зачищен", "Осталась база банды.", "На базу", "Повторить клуб")

func show_final_complete() -> void:
	_show_result("arena_complete", "Смена окончена", "База банды зачищена. Все три локации пройдены.", "В главное меню", "Повторить базу")

func show_play() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	view = "play"
	title_ui.hide()
	overlay.hide()
	result_ui.hide()
	play_ui.show()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if view == "play":
			pause_requested.emit()
		elif view == "map":
			show_title()
		elif view == "pause":
			resume_requested.emit()
		elif view == "settings":
			_close_settings()
		get_viewport().set_input_as_handled()

func _build_play_ui() -> void:
	_mount(respawn_flash, play_ui, Rect2(0, 0, 1280, 720))
	respawn_flash.hide()

	var mission_card := _hud_card(Vector2(19, 17), Vector2.ZERO)
	var mission := VBoxContainer.new()
	_mount(mission, mission_card, Rect2())
	mission.add_theme_constant_override("separation", 2)
	var mission_row := HBoxContainer.new()
	_mount(mission_row, mission, Rect2())
	mission_row.add_theme_constant_override("separation", 12)
	objective = _label(mission_row, Rect2(), "", 17, PAPER)
	progress = _label(mission_row, Rect2(), "", 14, MINT)
	guard_alert = _label(mission_row, Rect2(), "ТРЕВОГА", 11, PINK)
	guard_alert.hide()
	lesson_hint = _label(mission, Rect2(), "", 13, MUTED)

	weapon_card = _hud_card(Vector2(1261, 702), Vector2.ONE)
	weapon_card.minimum_size_changed.connect(_place_weapon_card)
	var weapon_info := VBoxContainer.new()
	_mount(weapon_info, weapon_card, Rect2())
	weapon_info.add_theme_constant_override("separation", 2)
	var weapon_row := HBoxContainer.new()
	_mount(weapon_row, weapon_info, Rect2())
	weapon_row.add_theme_constant_override("separation", 12)
	equipment = _label(weapon_row, Rect2(), "", 14, MINT)
	ammo = _label(weapon_row, Rect2(), "", 18, PAPER)
	equipment_hint = _label(weapon_info, Rect2(), "", 12, MUTED)
	equipment_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	equipment_hint.hide()

	pickup_panel = _hud_card(Vector2(640, 702), Vector2(0.5, 1.0))
	pickup_prompt = _label(pickup_panel, Rect2(), "", 14, PAPER)
	pickup_panel.hide()

	respawn_prompt = _hud_card(Vector2(640, 663), Vector2(0.5, 1.0))
	_label(respawn_prompt, Rect2(), "Мышь · осмотреться    WASD / ЛКМ · начать", 13, PAPER)
	respawn_prompt.hide()

func _place_weapon_card() -> void:
	weapon_card.position = Vector2(1261 - weapon_card.size.x, 18 if weapon_raised else 702 - weapon_card.size.y)

func _hud_card(pin: Vector2, alignment: Vector2) -> PanelContainer:
	var card := PanelContainer.new()
	_mount(card, play_ui, Rect2(pin, Vector2.ZERO))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(INK, 0.80)
	for side in [SIDE_LEFT, SIDE_RIGHT]:
		panel.set_content_margin(side, 9.0)
	for side in [SIDE_TOP, SIDE_BOTTOM]:
		panel.set_content_margin(side, 5.0)
	card.add_theme_stylebox_override("panel", panel)
	card.minimum_size_changed.connect(func() -> void:
		card.reset_size()
		card.position = pin - card.size * alignment
	)
	return card

func _build_title() -> void:
	var backdrop = TitleBackdrop.new()
	_mount(backdrop, title_ui, Rect2(0, 0, 1280, 720))
	_panel(title_ui, Rect2(80, 377, 43, 3), Color("#ef9a98"))
	_label(title_ui, Rect2(138, 365, 390, 26), "НОЧНАЯ СМЕНА / ПОЛИГОН", 18, Color("#f5c5aa"))
	title_start = _title_button(435, "Начать обучение", true)
	var club := _title_button(490, "Ночной клуб", false)
	var plan := _title_button(545, "План полигона", false)
	title_settings = _title_button(600, "Настройки", false)
	var quit := _title_button(655, "Выйти", false)
	title_start.pressed.connect(func() -> void: start_requested.emit())
	club.pressed.connect(func() -> void: club_requested.emit())
	plan.pressed.connect(func() -> void:
		_show_overlay("map", "План полигона", "Четыре зала: прицеливание, стрельба из-за укрытий и два боя с охраной.", "Назад в меню", "")
	)
	title_settings.pressed.connect(_open_settings)
	quit.pressed.connect(func() -> void: quit_requested.emit())

func _title_button(top: float, value: String, bright: bool) -> Button:
	var button := _button(title_ui, Rect2(80, top, 320, 48), value, bright)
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
	_label(overlay, Rect2(80, 76, 500, 24), "NEON CARNAGE   /   " + level_name, 19, MINT)
	briefing = _label(overlay, Rect2(80, 155, 514, 100), "", 58, PAPER)
	description = _label(overlay, Rect2(84, 274, 486, 77), "", 21, MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primary = _button(overlay, Rect2(84, 400, 286, 58), "", true)
	secondary = _button(overlay, Rect2(84, 473, 286, 49), "", false)
	var quit := _button(overlay, Rect2(84, 594, 150, 43), "Выйти", false)
	pause_settings = _button(overlay, Rect2(250, 594, 162, 43), "Настройки", false)
	pause_settings.pressed.connect(_open_settings)
	primary.pressed.connect(_activate_primary)
	secondary.pressed.connect(func() -> void: restart_requested.emit())
	quit.pressed.connect(func() -> void: quit_requested.emit())
	_panel(overlay, Rect2(618, 182, 568, 335), CARD, Color("#9a6e77"))
	_label(overlay, Rect2(644, 202, 272, 29), "ПЛАН ЛОКАЦИИ", 15, MINT)
	_mount(large_map, overlay, Rect2(642, 236, 520, 232))
	_label(overlay, Rect2(644, 476, 508, 24), "● Ты    ▣ Зона    ▬ Стена    ▪ Укрытие", 14, MUTED)

func _build_result() -> void:
	var shade := Gradient.new()
	shade.offsets = PackedFloat32Array([0.0, 0.53, 1.0])
	shade.colors = PackedColorArray([
		Color("#190e22ed"), Color("#1b1127bd"), Color("#2f133d48"),
	])
	var texture := GradientTexture2D.new()
	texture.gradient = shade
	texture.height = 1
	var veil := TextureRect.new()
	veil.texture = texture
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mount(veil, result_ui, Rect2(0, 0, 1280, 720))

	var card := Panel.new()
	_mount(card, result_ui, Rect2(88, 192, 612, 336))
	card.add_theme_stylebox_override("panel", _style(Color("#20182a"), Color("#624964")))
	var accent := ColorRect.new()
	accent.color = MINT
	_mount(accent, card, Rect2(0, 0, 138, 4))

	result_title = _label(card, Rect2(32, 45, 548, 70), "", 48, PAPER)
	result_detail = _label(card, Rect2(34, 121, 542, 46), "", 19, MUTED)
	result_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_continue = _button(card, Rect2(32, 192, 244, 56), "", true)
	result_retry = _button(card, Rect2(294, 192, 286, 56), "", false)
	result_retry.add_theme_stylebox_override("normal", _style(Color("#2c2137"), Color("#786279")))
	var quit := _button(card, Rect2(32, 271, 198, 39), "Выйти из игры", false)
	quit.add_theme_stylebox_override("normal", _style(Color.TRANSPARENT, Color.TRANSPARENT))
	quit.add_theme_font_size_override("font_size", 15)
	quit.add_theme_color_override("font_color", MUTED)
	result_continue.pressed.connect(_activate_primary)
	result_retry.pressed.connect(func() -> void: restart_requested.emit())
	quit.pressed.connect(func() -> void: quit_requested.emit())
	result_continue.focus_neighbor_right = result_continue.get_path_to(result_retry)
	result_retry.focus_neighbor_left = result_retry.get_path_to(result_continue)
	result_continue.focus_neighbor_bottom = result_continue.get_path_to(quit)
	result_retry.focus_neighbor_bottom = result_retry.get_path_to(quit)
	quit.focus_neighbor_top = quit.get_path_to(result_continue)
	result_ui.hide()

func _show_result(mode: String, title: String, detail: String, action: String, retry: String) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	view = mode
	title_ui.hide()
	play_ui.hide()
	overlay.hide()
	result_title.text = title
	result_detail.text = detail
	result_continue.text = action
	result_retry.text = retry
	result_ui.show()
	result_continue.grab_focus()

func _build_settings() -> void:
	_panel(settings_ui, Rect2(0, 0, 1280, 720), Color("#1a1125c7"))
	var card := Panel.new()
	_mount(card, settings_ui, Rect2(363, 162, 554, 396))
	card.add_theme_stylebox_override("panel", _style(Color("#221a2d"), Color("#786279")))
	var accent := ColorRect.new()
	accent.color = MINT
	_mount(accent, card, Rect2(0, 0, 116, 4))
	_label(card, Rect2(32, 22, 490, 60), "Настройки", 38, PAPER)
	master_slider = _volume_slider(card, 99, "Общая громкость", GameSettings.master_volume, GameSettings.set_master_volume)
	music_slider = _volume_slider(card, 174, "Громкость музыки", GameSettings.music_volume, GameSettings.set_music_volume)

	fullscreen_toggle = CheckButton.new()
	fullscreen_toggle.text = "Полноэкранный режим"
	fullscreen_toggle.button_pressed = GameSettings.fullscreen
	fullscreen_toggle.add_theme_font_override("font", display_font)
	fullscreen_toggle.add_theme_font_size_override("font_size", 18)
	fullscreen_toggle.add_theme_color_override("font_color", PAPER)
	_mount(fullscreen_toggle, card, Rect2(32, 249, 490, 42))
	fullscreen_toggle.mouse_filter = Control.MOUSE_FILTER_STOP
	fullscreen_toggle.toggled.connect(GameSettings.set_fullscreen)
	var back := _button(card, Rect2(32, 314, 176, 50), "Назад", true)
	back.pressed.connect(_close_settings)
	settings_ui.hide()

func _volume_slider(parent: Control, top: float, title: String, initial: int, apply_volume: Callable) -> HSlider:
	_label(parent, Rect2(32, top, 318, 24), title, 18, PAPER)
	var percent := _label(parent, Rect2(435, top, 87, 24), "%d%%" % initial, 17, MINT)
	percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 1
	slider.value = initial
	slider.accessibility_name = title
	slider.focus_mode = Control.FOCUS_ALL
	_mount(slider, parent, Rect2(32, top + 31, 490, 22))
	slider.mouse_filter = Control.MOUSE_FILTER_STOP
	var track := _style(Color("#3c3048"), Color("#5b4865"))
	var fill := _style(Color("#739f90"), Color.TRANSPARENT)
	for bar in [track, fill]:
		bar.content_margin_top = 4
		bar.content_margin_bottom = 4
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	slider.value_changed.connect(func(value: float) -> void:
		percent.text = "%d%%" % int(value)
		apply_volume.call(int(value))
	)
	return slider

func _open_settings() -> void:
	settings_return_view = view
	view = "settings"
	title_ui.hide()
	overlay.hide()
	settings_ui.show()
	master_slider.grab_focus()

func _close_settings() -> void:
	GameSettings.save()
	settings_ui.hide()
	if settings_return_view == "pause":
		show_pause()
		pause_settings.grab_focus()
	else:
		show_title()
		title_settings.grab_focus()

func _show_overlay(mode: String, title: String, detail: String, action: String, alternative: String) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	view = mode
	title_ui.hide()
	play_ui.hide()
	result_ui.hide()
	briefing.text = title
	description.text = detail
	primary.text = action
	secondary.text = alternative
	secondary.visible = not alternative.is_empty()
	pause_settings.visible = mode == "pause"
	large_map.show_player = mode != "map"
	large_map.queue_redraw()
	overlay.show()
	primary.grab_focus()

func _activate_primary() -> void:
	match view:
		"map": show_title()
		"pause": resume_requested.emit()
		"warehouse_complete": club_requested.emit()
		"arena_complete": arena_continue_requested.emit()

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
