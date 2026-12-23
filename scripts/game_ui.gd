class_name GameUI
extends CanvasLayer

const FONT_HEI := preload("res://assets/fonts/simhei.ttf")
const FONT_KAI := preload("res://assets/fonts/simkai.ttf")

var main
var regular: SystemFont
var bold: SystemFont
var mono: SystemFont
var display: SystemFont
var dir: SystemFont
var root: Control
var post_rect: ColorRect
var post_mat: ShaderMaterial
var danger_rect: ColorRect
var danger_mat: ShaderMaterial
var hud: Control
var cam_overlay: CamOverlay
var menu_screen: Control
var settings_screen: Control
var howto_screen: Control
var pause_screen: Control
var result_screen: Control
var intro_screen: Control
var intro_tween: Tween

var clock_panel: PanelContainer
var clock_label: Label
var clock_bar: ProgressBar
var obj_panel: PanelContainer
var obj_label: Label
var photos_panel: PanelContainer
var photos_label: Label
var stamina_panel: PanelContainer
var stamina_bar: ProgressBar
var battery_panel: PanelContainer
var battery_bar: ProgressBar
var battery_fill: StyleBoxFlat
var battery_label: Label
var reticle: Control
var toast_label: Label
var toast_t: float = 0.0
var toast_total: float = 1.0
var stamina_alpha: float = 0.6

var result_title: Label
var result_sub: Label
var result_note: Label
var result_values: Array[Label] = []
var sens_value: Label
var sens_slider: HSlider
var vol_value: Label
var vol_slider: HSlider
var fs_check: Button
var settings_from_pause: bool = false

var cam_blend: float = 0.0
var battery_val: float = 100.0
var danger_target: float = 0.0
var danger_smooth: float = 0.0
var flash_v: float = 0.0
var hurt_v: float = 0.0

const C_BG := Color(0.020, 0.020, 0.022, 0.96)
const C_PANEL := Color(0.055, 0.055, 0.060, 0.94)
const C_TEXT := Color(0.86, 0.85, 0.80, 1.0)
const C_MUTED := Color(0.52, 0.51, 0.48, 1.0)
const C_ACCENT := Color(0.56, 0.17, 0.14, 1.0)
const C_LINE := Color(1.0, 1.0, 1.0, 0.10)

func _ready() -> void:
	layer = 20
	regular = _font(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei", "Noto Sans CJK SC", "sans-serif"], 400)
	bold = _font(["SimHei", "Microsoft YaHei", "Noto Sans CJK SC", "sans-serif"], 700)
	mono = _font(["Consolas", "Lucida Console", "Courier New", "monospace"], 400)
	display = _font(["Bahnschrift", "DIN Alternate", "Arial Narrow", "Impact", "sans-serif"], 700)
	display.font_stretch = 88
	dir = _font(["SimHei", "Microsoft YaHei", "Noto Sans CJK SC", "sans-serif"], 600)
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var th := Theme.new()
	th.default_font = regular
	th.default_font_size = 20
	root.theme = th
	_build_post()
	_build_hud()
	_build_menu()
	_build_settings()
	_build_pause()
	_build_result()
	_build_intro()
	show_menu()

func _font(names: Array, weight: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(names)
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.allow_system_fallback = true
	f.fallbacks = [FONT_HEI, FONT_KAI]
	return f

func _full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _screen(stop: bool = true) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_STOP if stop else Control.MOUSE_FILTER_IGNORE
	root.add_child(c)
	_full(c)
	c.visible = false
	return c

func _sfx(kind: String = "click") -> void:
	if main != null and main.audio != null:
		main.audio.play_ui(kind)

func _shadowed(l: Label, a: float = 0.9) -> void:
	l.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, a))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)

func _panel(bg: Color, pad_h: int = 22, pad_v: int = 16, border: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 1 if border.a > 0.0 else 0
	sb.border_width_right = 1 if border.a > 0.0 else 0
	sb.border_width_top = 1 if border.a > 0.0 else 0
	sb.border_width_bottom = 1 if border.a > 0.0 else 0
	sb.anti_aliasing = false
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb

func _hud_panel(accent: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.018, 0.018, 0.020, 0.82)
	sb.anti_aliasing = false
	if accent:
		sb.border_color = Color(0.62, 0.17, 0.13, 1.0)
		sb.border_width_left = 3
	sb.content_margin_left = 18.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 10.0
	sb.content_margin_bottom = 10.0
	return sb

func _button(text: String, primary: bool = false, btn_w: float = 420.0, btn_h: float = 54.0, align_center: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(btn_w, btn_h)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER if align_center else HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", dir)
	b.add_theme_font_size_override("font_size", 19)
	var n: StyleBoxFlat
	var h: StyleBoxFlat
	var p: StyleBoxFlat
	if primary:
		n = _sb(Color(0.58, 0.15, 0.12, 1.0), Color(0.58, 0.15, 0.12, 1.0), 22)
		h = _sb(Color(0.74, 0.21, 0.16, 1.0), Color(0.74, 0.21, 0.16, 1.0), 22)
		p = _sb(Color(0.38, 0.09, 0.07, 1.0), Color(0.38, 0.09, 0.07, 1.0), 22)
	else:
		n = _sb(Color(0.0, 0.0, 0.0, 0.28), Color(1, 1, 1, 0.14), 22)
		n.border_width_left = 0
		n.border_width_right = 0
		n.border_width_top = 0
		h = _sb(Color(0.58, 0.15, 0.12, 0.92), Color(0.58, 0.15, 0.12, 0.92), 22)
		p = _sb(Color(0.34, 0.08, 0.06, 0.95), Color(0.34, 0.08, 0.06, 0.95), 22)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	b.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90, 1.0) if primary else Color(0.82, 0.81, 0.77, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.94, 1.0))
	b.add_theme_color_override("font_pressed_color", Color(0.88, 0.84, 0.78, 1.0))
	return b

func _sb(bg: Color, border: Color, pad_h: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 1 if border.a > 0.0 else 0
	sb.border_width_right = 1 if border.a > 0.0 else 0
	sb.border_width_top = 1 if border.a > 0.0 else 0
	sb.border_width_bottom = 1 if border.a > 0.0 else 0
	sb.anti_aliasing = false
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	return sb

func _lab(text: String, size: int, color: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if font != null else regular)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _sp(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(1, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _bar(fill: Color, bg: Color, w: float, h: float) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(w, h)
	pb.min_value = 0.0
	pb.max_value = 100.0
	pb.value = 100.0
	var s0 := StyleBoxFlat.new()
	s0.bg_color = bg
	var s1 := StyleBoxFlat.new()
	s1.bg_color = fill
	pb.add_theme_stylebox_override("background", s0)
	pb.add_theme_stylebox_override("fill", s1)
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pb

func _build_post() -> void:
	post_rect = ColorRect.new()
	post_rect.color = Color(1, 1, 1, 1)
	post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = preload("res://shaders/viewfinder.gdshader")
	post_mat.set_shader_parameter("amount", 0.0)
	post_mat.set_shader_parameter("danger", 0.0)
	post_mat.set_shader_parameter("flash", 0.0)
	post_mat.set_shader_parameter("hurt", 0.0)
	post_rect.material = post_mat
	root.add_child(post_rect)
	_full(post_rect)
	danger_rect = ColorRect.new()
	danger_rect.color = Color(1, 1, 1, 1)
	danger_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	danger_mat = ShaderMaterial.new()
	danger_mat.shader = preload("res://shaders/danger.gdshader")
	danger_mat.set_shader_parameter("danger", 0.0)
	danger_mat.set_shader_parameter("hurt", 0.0)
	danger_rect.material = danger_mat
	root.add_child(danger_rect)
	_full(danger_rect)

func _build_hud() -> void:
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud)
	_full(hud)
	clock_panel = PanelContainer.new()
	clock_panel.add_theme_stylebox_override("panel", _hud_panel(true))
	clock_panel.position = Vector2(28, 24)
	clock_panel.custom_minimum_size = Vector2(280, 0)
	clock_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(clock_panel)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 2)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_panel.add_child(cv)
	cv.add_child(_lab("夜班  00:00 - 06:00", 13, C_MUTED, regular))
	clock_label = _lab("00:00", 54, C_TEXT, mono)
	_shadowed(clock_label, 0.8)
	cv.add_child(clock_label)
	clock_bar = _bar(Color(0.62, 0.20, 0.16, 0.95), Color(0.20, 0.20, 0.20, 0.85), 244, 4)
	cv.add_child(_sp(4))
	cv.add_child(clock_bar)
	var chb := HBoxContainer.new()
	chb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chb.add_child(_lab("00:00", 12, C_MUTED, mono))
	var cf := Control.new()
	cf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chb.add_child(cf)
	chb.add_child(_lab("06:00", 12, C_MUTED, mono))
	cv.add_child(chb)

	obj_panel = PanelContainer.new()
	obj_panel.add_theme_stylebox_override("panel", _hud_panel(true))
	obj_panel.anchor_left = 0.5
	obj_panel.anchor_right = 0.5
	obj_panel.offset_left = -280
	obj_panel.offset_right = 280
	obj_panel.offset_top = 24
	obj_panel.offset_bottom = 64
	obj_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(obj_panel)
	obj_label = _lab("坚持到 06:00", 16, C_TEXT, regular)
	obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	obj_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	obj_panel.add_child(obj_label)

	photos_panel = PanelContainer.new()
	photos_panel.add_theme_stylebox_override("panel", _hud_panel(true))
	photos_panel.anchor_left = 1.0
	photos_panel.anchor_right = 1.0
	photos_panel.offset_left = -240
	photos_panel.offset_right = -28
	photos_panel.offset_top = 24
	photos_panel.offset_bottom = 84
	photos_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(photos_panel)
	var phb := HBoxContainer.new()
	phb.add_theme_constant_override("separation", 8)
	phb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photos_panel.add_child(phb)
	var pl := _lab("拍摄", 14, C_MUTED, regular)
	pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	phb.add_child(pl)
	var pf := Control.new()
	pf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	phb.add_child(pf)
	photos_label = _lab("00", 34, C_TEXT, mono)
	photos_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	phb.add_child(photos_label)
	var pu := _lab("张", 14, C_MUTED, regular)
	pu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	phb.add_child(pu)

	stamina_panel = PanelContainer.new()
	stamina_panel.add_theme_stylebox_override("panel", _hud_panel(false))
	stamina_panel.anchor_top = 1.0
	stamina_panel.anchor_bottom = 1.0
	stamina_panel.offset_left = 28
	stamina_panel.offset_right = 288
	stamina_panel.offset_top = -82
	stamina_panel.offset_bottom = -28
	stamina_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(stamina_panel)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stamina_panel.add_child(sv)
	var shb := HBoxContainer.new()
	shb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shb.add_child(_lab("体力", 14, C_MUTED, regular))
	var sf := Control.new()
	sf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(sf)
	shb.add_child(_lab("Shift 奔跑", 12, C_MUTED, mono))
	sv.add_child(shb)
	stamina_bar = _bar(Color(0.66, 0.66, 0.60, 0.95), Color(0.18, 0.18, 0.18, 0.85), 212, 4)
	sv.add_child(stamina_bar)

	battery_panel = PanelContainer.new()
	battery_panel.add_theme_stylebox_override("panel", _hud_panel(false))
	battery_panel.anchor_left = 1.0
	battery_panel.anchor_right = 1.0
	battery_panel.anchor_top = 1.0
	battery_panel.anchor_bottom = 1.0
	battery_panel.offset_left = -288
	battery_panel.offset_right = -28
	battery_panel.offset_top = -82
	battery_panel.offset_bottom = -28
	battery_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(battery_panel)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 6)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	battery_panel.add_child(bv)
	var bhb := HBoxContainer.new()
	bhb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bhb.add_child(_lab("相机电量", 14, C_MUTED, regular))
	var bf := Control.new()
	bf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bhb.add_child(bf)
	battery_label = _lab("100%", 14, C_TEXT, mono)
	bhb.add_child(battery_label)
	bv.add_child(bhb)
	battery_bar = _bar(Color(0.62, 0.20, 0.16, 0.95), Color(0.18, 0.18, 0.18, 0.85), 212, 4)
	battery_fill = StyleBoxFlat.new()
	battery_fill.bg_color = Color(0.62, 0.20, 0.16, 0.95)
	battery_bar.add_theme_stylebox_override("fill", battery_fill)
	bv.add_child(battery_bar)

	reticle = Control.new()
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.anchor_left = 0.5
	reticle.anchor_right = 0.5
	reticle.anchor_top = 0.5
	reticle.anchor_bottom = 0.5
	reticle.offset_left = -9
	reticle.offset_right = 9
	reticle.offset_top = -9
	reticle.offset_bottom = 9
	hud.add_child(reticle)
	var dot := ColorRect.new()
	dot.color = Color(0.86, 0.85, 0.80, 0.62)
	dot.position = Vector2(8, 8)
	dot.size = Vector2(2, 2)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.add_child(dot)

	toast_label = _lab("", 22, C_TEXT, regular)
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.anchor_top = 1.0
	toast_label.anchor_bottom = 1.0
	toast_label.offset_left = -520
	toast_label.offset_right = 520
	toast_label.offset_top = -176
	toast_label.offset_bottom = -122
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_shadowed(toast_label, 0.95)
	toast_label.visible = false
	hud.add_child(toast_label)

	cam_overlay = CamOverlay.new()
	cam_overlay.font = mono
	cam_overlay.bold_font = bold
	cam_overlay.visible = false
	root.add_child(cam_overlay)
	_full(cam_overlay)

func _build_menu() -> void:
	menu_screen = _screen(false)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.025, 0.30)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_screen.add_child(shade)
	_full(shade)
	var left := ColorRect.new()
	left.color = Color(0.038, 0.038, 0.042, 0.94)
	left.anchor_left = 0.0
	left.anchor_right = 0.0
	left.anchor_top = 0.0
	left.anchor_bottom = 1.0
	left.offset_left = 0.0
	left.offset_right = 520.0
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_screen.add_child(left)
	var edge := ColorRect.new()
	edge.color = Color(0.58, 0.15, 0.12, 1.0)
	edge.anchor_left = 0.0
	edge.anchor_right = 0.0
	edge.anchor_top = 0.0
	edge.anchor_bottom = 1.0
	edge.offset_left = 520.0
	edge.offset_right = 522.0
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_screen.add_child(edge)

	var content := VBoxContainer.new()
	content.position = Vector2(64, 96)
	content.custom_minimum_size = Vector2(400, 0)
	content.add_theme_constant_override("separation", 0)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_screen.add_child(content)
	var top_tag := _lab("SECURITY  /  住院部 B 区", 13, C_MUTED, mono)
	_shadowed(top_tag, 0.85)
	content.add_child(top_tag)
	content.add_child(_sp(14))
	var title := _lab("THE LAST SHIFT", 62, C_TEXT, display)
	_shadowed(title, 0.85)
	content.add_child(title)
	content.add_child(_sp(8))
	content.add_child(_lab("最后一班岗", 22, Color(0.66, 0.20, 0.16, 1.0), dir))
	content.add_child(_sp(26))
	var rule := ColorRect.new()
	rule.color = Color(1, 1, 1, 0.16)
	rule.custom_minimum_size = Vector2(392, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(rule)
	content.add_child(_sp(44))
	var b1 := _button("开始游戏", true, 392, 56)
	b1.pressed.connect(func(): _sfx("confirm"); main.start_shift())
	content.add_child(b1)
	content.add_child(_sp(6))
	var b2 := _button("设置", false, 392, 50)
	b2.pressed.connect(func(): _sfx("click"); show_settings(false))
	content.add_child(b2)
	content.add_child(_sp(6))
	var b3 := _button("退出游戏", false, 392, 50)
	b3.pressed.connect(func(): _sfx("click"); main.quit_game())
	content.add_child(b3)

	var foot := _lab("v1.0", 13, C_MUTED, mono)
	foot.anchor_top = 1.0
	foot.anchor_bottom = 1.0
	foot.offset_left = 64
	foot.offset_top = -52
	foot.offset_right = 300
	foot.offset_bottom = -28
	menu_screen.add_child(foot)

func _build_settings() -> void:
	settings_screen = _screen(true)
	howto_screen = settings_screen
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.72)
	settings_screen.add_child(dim)
	_full(dim)
	var center := CenterContainer.new()
	settings_screen.add_child(center)
	_full(center)
	var panel := PanelContainer.new()
	var sset := _panel(Color(0.050, 0.050, 0.054, 0.985), 40, 32)
	sset.border_color = Color(0.58, 0.15, 0.12, 1.0)
	sset.border_width_left = 4
	panel.add_theme_stylebox_override("panel", sset)
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)
	vb.add_child(_lab("设置", 32, C_TEXT, bold))
	vb.add_child(_sp(4))
	var line := ColorRect.new()
	line.color = C_LINE
	line.custom_minimum_size = Vector2(560, 1)
	vb.add_child(line)
	vb.add_child(_sp(6))
	var sfh := HBoxContainer.new()
	sfh.add_theme_constant_override("separation", 14)
	var sl := _lab("鼠标灵敏度", 18, C_TEXT, regular)
	sl.custom_minimum_size = Vector2(150, 0)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sfh.add_child(sl)
	sens_slider = _slider(0.4, 2.4, 0.05, 1.0)
	sens_value = _lab("100%", 16, C_MUTED, mono)
	sens_value.custom_minimum_size = Vector2(64, 0)
	sens_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sens_value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sfh.add_child(sens_slider)
	sfh.add_child(sens_value)
	vb.add_child(sfh)
	sens_slider.value_changed.connect(func(v):
		sens_value.text = "%d%%" % int(round(v * 100.0))
		if main != null:
			main.set_sensitivity(v)
	)
	var vfh := HBoxContainer.new()
	vfh.add_theme_constant_override("separation", 14)
	var vl := _lab("主音量", 18, C_TEXT, regular)
	vl.custom_minimum_size = Vector2(150, 0)
	vl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vfh.add_child(vl)
	vol_slider = _slider(0.0, 1.0, 0.02, 0.8)
	vol_value = _lab("80%", 16, C_MUTED, mono)
	vol_value.custom_minimum_size = Vector2(64, 0)
	vol_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vol_value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vfh.add_child(vol_slider)
	vfh.add_child(vol_value)
	vb.add_child(vfh)
	vol_slider.value_changed.connect(func(v):
		vol_value.text = "%d%%" % int(round(v * 100.0))
		if main != null:
			main.set_volume(v)
	)
	var ffh := HBoxContainer.new()
	ffh.add_theme_constant_override("separation", 14)
	var fl := _lab("全屏显示", 18, C_TEXT, regular)
	fl.custom_minimum_size = Vector2(150, 0)
	fl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ffh.add_child(fl)
	fs_check = Button.new()
	fs_check.toggle_mode = true
	fs_check.custom_minimum_size = Vector2(96, 36)
	fs_check.focus_mode = Control.FOCUS_NONE
	fs_check.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	fs_check.add_theme_font_override("font", dir)
	fs_check.add_theme_font_size_override("font_size", 15)
	fs_check.add_theme_stylebox_override("normal", _sb(Color(0.04, 0.04, 0.045, 0.9), Color(1, 1, 1, 0.22), 12))
	fs_check.add_theme_stylebox_override("hover", _sb(Color(0.12, 0.12, 0.13, 0.95), Color(1, 1, 1, 0.35), 12))
	fs_check.add_theme_stylebox_override("pressed", _sb(Color(0.58, 0.15, 0.12, 0.95), Color(0.58, 0.15, 0.12, 0.95), 12))
	fs_check.add_theme_stylebox_override("focus", _sb(Color(0.04, 0.04, 0.045, 0.9), Color(1, 1, 1, 0.22), 12))
	fs_check.add_theme_color_override("font_color", C_MUTED)
	fs_check.add_theme_color_override("font_hover_color", C_TEXT)
	fs_check.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 1))
	fs_check.add_theme_color_override("font_hover_pressed_color", Color(1, 1, 1, 1))
	fs_check.toggled.connect(func(on):
		fs_check.text = "开启" if on else "关闭"
		if main != null:
			main.set_fullscreen(on)
	)
	ffh.add_child(fs_check)
	vb.add_child(ffh)
	vb.add_child(_sp(8))
	var bh := HBoxContainer.new()
	var back := _button("返回", false, 200, 50, true)
	back.pressed.connect(func(): _sfx("click"); hide_settings())
	bh.add_child(back)
	vb.add_child(bh)

func _slider(mn: float, mx: float, step: float, val: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = step
	s.value = val
	s.custom_minimum_size = Vector2(260, 28)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.focus_mode = Control.FOCUS_NONE
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.20, 0.20, 0.21, 0.95)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.62, 0.20, 0.16, 0.95)
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	s.add_theme_icon_override("grabber", _grab_icon(Color(0.80, 0.78, 0.72, 1.0)))
	s.add_theme_icon_override("grabber_highlight", _grab_icon(Color(0.95, 0.93, 0.88, 1.0)))
	s.add_theme_icon_override("grabber_disabled", _grab_icon(Color(0.4, 0.4, 0.4, 1.0)))
	return s

func _grab_icon(c: Color) -> ImageTexture:
	var img := Image.create(6, 22, false, Image.FORMAT_RGBA8)
	img.fill(c)
	return ImageTexture.create_from_image(img)

func _build_pause() -> void:
	pause_screen = _screen(true)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.66)
	pause_screen.add_child(dim)
	_full(dim)
	var center := CenterContainer.new()
	pause_screen.add_child(center)
	_full(center)
	var panel := PanelContainer.new()
	var spst := _panel(Color(0.050, 0.050, 0.054, 0.985), 40, 30)
	spst.border_color = Color(0.58, 0.15, 0.12, 1.0)
	spst.border_width_left = 4
	panel.add_theme_stylebox_override("panel", spst)
	panel.custom_minimum_size = Vector2(480, 0)
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	vb.add_child(_lab("已暂停", 30, C_TEXT, dir))
	vb.add_child(_sp(6))
	var r1 := _button("继续游戏", true, 400, 52)
	r1.pressed.connect(func(): _sfx("click"); main.resume_game())
	vb.add_child(r1)
	var r2 := _button("重新开始", false, 400, 50)
	r2.pressed.connect(func(): _sfx("confirm"); main.start_shift())
	vb.add_child(r2)
	var r3 := _button("设置", false, 400, 50)
	r3.pressed.connect(func(): _sfx("click"); show_settings(true))
	vb.add_child(r3)
	var r4 := _button("返回主菜单", false, 400, 50)
	r4.pressed.connect(func(): _sfx("click"); main.return_to_menu())
	vb.add_child(r4)
	var r5 := _button("退出游戏", false, 400, 50)
	r5.pressed.connect(func(): _sfx("click"); main.quit_game())
	vb.add_child(r5)

func _build_result() -> void:
	result_screen = _screen(true)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.76)
	result_screen.add_child(dim)
	_full(dim)
	var center := CenterContainer.new()
	result_screen.add_child(center)
	_full(center)
	var panel := PanelContainer.new()
	var rset := _panel(Color(0.050, 0.050, 0.054, 0.985), 40, 32)
	rset.border_color = Color(0.58, 0.15, 0.12, 1.0)
	rset.border_width_top = 4
	panel.add_theme_stylebox_override("panel", rset)
	panel.custom_minimum_size = Vector2(760, 0)
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	result_title = _lab("值班结束", 44, C_TEXT, bold)
	vb.add_child(result_title)
	result_sub = _lab("", 19, C_MUTED, regular)
	result_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(result_sub)
	vb.add_child(_sp(8))
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	var labels := ["撑到", "拍下", "按快门", "命中率"]
	for i in 4:
		var sp := PanelContainer.new()
		var ssb := _panel(Color(0.075, 0.075, 0.080, 0.95), 14, 14)
		ssb.border_color = Color(1, 1, 1, 0.16)
		ssb.border_width_top = 2
		sp.add_theme_stylebox_override("panel", ssb)
		sp.custom_minimum_size = Vector2(148, 96)
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.add_theme_constant_override("separation", 2)
		sp.add_child(sv)
		var val := _lab("00:00", 30, C_TEXT, mono)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(val)
		var lab := _lab(labels[i], 14, C_MUTED, regular)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(lab)
		stats.add_child(sp)
		result_values.append(val)
	vb.add_child(stats)
	result_note = _lab("", 16, C_MUTED, regular)
	result_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(result_note)
	vb.add_child(_sp(10))
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 12)
	var again := _button("再来一次", true, 330, 52, true)
	again.pressed.connect(func(): _sfx("confirm"); main.start_shift())
	bh.add_child(again)
	var menu_b := _button("返回主菜单", false, 330, 52, true)
	menu_b.pressed.connect(func(): _sfx("click"); main.return_to_menu())
	bh.add_child(menu_b)
	vb.add_child(bh)

func _build_intro() -> void:
	intro_screen = _screen(false)
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.01, 0.012, 1.0)
	intro_screen.add_child(bg)
	_full(bg)
	var center := CenterContainer.new()
	intro_screen.add_child(center)
	_full(center)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	center.add_child(vb)
	var big := _lab("00:00", 84, C_TEXT, mono)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shadowed(big, 0.9)
	vb.add_child(big)
	var sub := _lab("值班开始", 24, C_MUTED, regular)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(sub)
	intro_screen.visible = false

func show_menu() -> void:
	menu_screen.visible = true
	settings_screen.visible = false
	pause_screen.visible = false
	result_screen.visible = false
	intro_screen.visible = false
	hud.visible = false
	cam_overlay.visible = false
	toast_label.visible = false
	cam_blend = 0.0
	danger_target = 0.0
	flash_v = 0.0
	hurt_v = 0.0

func show_settings(from_pause: bool = false) -> void:
	settings_from_pause = from_pause
	settings_screen.visible = true
	if main != null:
		sens_slider.set_value_no_signal(main.sens_value)
		vol_slider.set_value_no_signal(main.vol_value)
		fs_check.set_pressed_no_signal(main.fullscreen_on)
		sens_value.text = "%d%%" % int(round(main.sens_value * 100.0))
		vol_value.text = "%d%%" % int(round(main.vol_value * 100.0))
		fs_check.text = "开启" if main.fullscreen_on else "关闭"

func hide_settings() -> void:
	settings_screen.visible = false
	if main != null:
		main.save_settings()

func show_howto() -> void:
	show_settings(false)

func hide_howto() -> void:
	hide_settings()

func show_hud() -> void:
	menu_screen.visible = false
	settings_screen.visible = false
	pause_screen.visible = false
	result_screen.visible = false
	hud.visible = true
	cam_overlay.visible = false
	flash_v = 0.0
	hurt_v = 0.0

func show_pause() -> void:
	pause_screen.visible = true

func hide_pause() -> void:
	pause_screen.visible = false
	settings_screen.visible = false

func play_intro() -> void:
	if intro_tween != null and intro_tween.is_valid():
		intro_tween.kill()
	intro_screen.visible = true
	intro_screen.modulate.a = 0.0
	intro_tween = create_tween()
	intro_tween.tween_property(intro_screen, "modulate:a", 1.0, 0.4)
	intro_tween.tween_interval(1.5)
	intro_tween.tween_property(intro_screen, "modulate:a", 0.0, 0.55)
	intro_tween.tween_callback(func(): intro_screen.visible = false)

func set_result(win: bool, stats: Dictionary) -> void:
	if win:
		result_title.text = "值班结束"
		result_title.add_theme_color_override("font_color", Color(0.82, 0.76, 0.60, 1.0))
		result_sub.text = "你撑到了 06:00。"
		result_note.text = "按快门 %d 次，拍下 %d 次。" % [int(stats.get("attempts", 0)), int(stats.get("photos", 0))]
	else:
		result_title.text = "值班失败"
		result_title.add_theme_color_override("font_color", Color(0.82, 0.34, 0.28, 1.0))
		result_sub.text = "你没能撑到 06:00。"
		result_note.text = "按快门 %d 次，拍下 %d 次。" % [int(stats.get("attempts", 0)), int(stats.get("photos", 0))]
	result_values[0].text = str(stats.get("time", "00:00"))
	result_values[1].text = str(stats.get("photos", 0))
	result_values[2].text = str(stats.get("attempts", 0))
	result_values[3].text = "%d%%" % int(stats.get("accuracy", 0.0))
	result_screen.visible = true

func hide_result() -> void:
	result_screen.visible = false

func set_clock(text: String, prog: float) -> void:
	clock_label.text = text
	clock_bar.value = clampf(prog, 0.0, 1.0) * 100.0
	cam_overlay.clock_text = text
	cam_overlay.progress = clampf(prog, 0.0, 1.0)

func set_objective(text: String) -> void:
	obj_label.text = text

func set_photos(n: int) -> void:
	photos_label.text = "%02d" % n
	cam_overlay.photos = n

func set_battery(v: float, cooldown: float) -> void:
	battery_val = v
	battery_bar.value = clampf(v, 0.0, 100.0)
	battery_label.text = "%d%%" % int(round(v))
	var low: bool = v < 25.0
	battery_fill.bg_color = Color(0.86, 0.30, 0.22, 0.95) if low else Color(0.62, 0.20, 0.16, 0.95)
	battery_label.add_theme_color_override("font_color", Color(0.86, 0.38, 0.30, 1.0) if low else C_TEXT)
	cam_overlay.battery = v
	cam_overlay.cooldown = cooldown

func set_stamina(v: float, sprinting: bool) -> void:
	stamina_bar.value = clampf(v, 0.0, 100.0)
	stamina_alpha = 1.0 if (sprinting or v < 99.0) else 0.58

func set_focal(mm: int, zoom: float) -> void:
	cam_overlay.focal_mm = mm
	cam_overlay.zoom = zoom

func set_focus_lock(locked: bool) -> void:
	cam_overlay.focus_lock = locked

func set_cam_blend(b: float) -> void:
	cam_blend = clampf(b, 0.0, 1.0)

func set_danger(v: float) -> void:
	danger_target = clampf(v, 0.0, 1.0)

func show_toast(text: String, color: Color = C_TEXT, dur: float = 1.7) -> void:
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", color)
	toast_t = dur
	toast_total = dur
	toast_label.modulate.a = 1.0
	toast_label.visible = true

func trigger_flash(v: float = 1.0) -> void:
	flash_v = maxf(flash_v, v)

func trigger_hurt(v: float = 1.0) -> void:
	hurt_v = maxf(hurt_v, v)

func _process(delta: float) -> void:
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			toast_label.visible = false
		else:
			var fade_in: float = clampf((toast_total - toast_t) / 0.12, 0.0, 1.0)
			var fade_out: float = clampf(toast_t / 0.4, 0.0, 1.0)
			toast_label.modulate.a = minf(fade_in, fade_out)
	flash_v = maxf(0.0, flash_v - delta * 4.0)
	hurt_v = maxf(0.0, hurt_v - delta * 1.3)
	danger_smooth = lerpf(danger_smooth, danger_target, clampf(delta * 4.5, 0.0, 1.0))
	if post_mat != null:
		post_mat.set_shader_parameter("amount", smoothstep(0.0, 1.0, cam_blend))
		post_mat.set_shader_parameter("danger", danger_smooth)
		post_mat.set_shader_parameter("flash", flash_v)
		post_mat.set_shader_parameter("hurt", hurt_v)
		danger_mat.set_shader_parameter("danger", danger_smooth)
		danger_mat.set_shader_parameter("hurt", hurt_v)
	if hud.visible:
		var top_dim: float = 1.0 - 0.92 * cam_blend
		clock_panel.modulate.a = top_dim
		photos_panel.modulate.a = top_dim
		obj_panel.modulate.a = 1.0 - 0.9 * cam_blend
		reticle.modulate.a = 1.0 - cam_blend
		stamina_panel.modulate.a = stamina_alpha * (1.0 - cam_blend)
		battery_panel.modulate.a = 1.0 - cam_blend
		cam_overlay.blend = cam_blend
		cam_overlay.visible = cam_blend > 0.012