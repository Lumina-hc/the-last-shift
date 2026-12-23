class_name UIKit
extends RefCounted

const COL_BG := Color(0.014, 0.012, 0.010, 1.0)
const COL_PANEL := Color(0.032, 0.027, 0.022, 0.94)
const COL_PANEL_SOFT := Color(0.026, 0.022, 0.018, 0.74)
const COL_ACCENT := Color(0.56, 0.15, 0.11, 1.0)
const COL_ACCENT_DIM := Color(0.42, 0.15, 0.11, 1.0)
const COL_TEXT := Color(0.80, 0.76, 0.65, 1.0)
const COL_MUTED := Color(0.47, 0.44, 0.37, 1.0)
const COL_WARN := Color(0.82, 0.24, 0.15, 1.0)
const COL_GOLD := Color(0.71, 0.57, 0.33, 1.0)
const COL_LINE := Color(0.55, 0.47, 0.34, 0.18)

static func _box(bg: Color, border: Color, left_w: int, rest_w: int, pad_h: int, pad_v: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = left_w
	sb.border_width_right = rest_w
	sb.border_width_top = rest_w
	sb.border_width_bottom = rest_w
	sb.corner_radius_top_left = 0
	sb.corner_radius_top_right = 0
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb

static func stylebox(bg: Color, border: Color = Color(0.55, 0.47, 0.34, 0.22), accent_left: bool = false, pad_h: int = 22, pad_v: int = 16) -> StyleBoxFlat:
	var sb := _box(bg, border, 3 if accent_left else 1, 1, pad_h, pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(3, 4)
	return sb

static func label(text: String, size: int, color: Color, font: Font) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func accent_rule(font: Font = null, height: float = 2.0) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.52, 0.14, 0.10, 0.88)
	r.custom_minimum_size = Vector2(0, height)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func button(text: String, font: Font, primary: bool = false, btn_w: float = 360.0, btn_h: float = 56.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(btn_w, btn_h)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_constant_override("outline_size", 0)
	var n: StyleBoxFlat
	var h: StyleBoxFlat
	var p: StyleBoxFlat
	var f: StyleBoxFlat
	if primary:
		n = _box(Color(0.46, 0.12, 0.09, 0.96), Color(0.68, 0.22, 0.16, 0.9), 4, 1, 26, 12)
		h = _box(Color(0.64, 0.19, 0.13, 0.98), Color(0.82, 0.36, 0.24, 0.95), 4, 1, 26, 12)
		p = _box(Color(0.32, 0.08, 0.06, 0.98), Color(0.56, 0.18, 0.12, 0.9), 4, 1, 26, 12)
		f = _box(Color(0.46, 0.12, 0.09, 0.35), Color(0.78, 0.64, 0.38, 0.9), 4, 2, 26, 12)
		b.add_theme_color_override("font_color", Color(0.90, 0.84, 0.70, 1.0))
		b.add_theme_color_override("font_hover_color", Color(0.97, 0.92, 0.80, 1.0))
		b.add_theme_color_override("font_pressed_color", Color(0.78, 0.70, 0.56, 1.0))
		b.add_theme_color_override("font_focus_color", Color(0.93, 0.87, 0.74, 1.0))
	else:
		n = _box(Color(0.040, 0.034, 0.028, 0.84), Color(0.44, 0.37, 0.27, 0.32), 3, 1, 26, 12)
		h = _box(Color(0.30, 0.09, 0.065, 0.94), Color(0.68, 0.24, 0.17, 0.85), 3, 1, 26, 12)
		p = _box(Color(0.18, 0.055, 0.04, 0.96), Color(0.52, 0.18, 0.12, 0.85), 3, 1, 26, 12)
		f = _box(Color(0.30, 0.09, 0.065, 0.22), Color(0.74, 0.60, 0.36, 0.85), 3, 2, 26, 12)
		b.add_theme_color_override("font_color", Color(0.74, 0.70, 0.60, 1.0))
		b.add_theme_color_override("font_hover_color", Color(0.96, 0.90, 0.77, 1.0))
		b.add_theme_color_override("font_pressed_color", Color(0.82, 0.75, 0.62, 1.0))
		b.add_theme_color_override("font_focus_color", Color(0.93, 0.87, 0.74, 1.0))
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", f)
	b.add_theme_stylebox_override("disabled", n)
	return b

static func bar(fill: Color, bg: Color, bar_w: float, bar_h: float) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(bar_w, bar_h)
	pb.min_value = 0.0
	pb.max_value = 100.0
	pb.value = 100.0
	var s0 := _box(bg, Color(0, 0, 0, 0), 0, 0, 0, 0)
	var s1 := _box(fill, Color(0, 0, 0, 0), 0, 0, 0, 0)
	pb.add_theme_stylebox_override("background", s0)
	pb.add_theme_stylebox_override("fill", s1)
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pb

static func spacer(h: float = 12.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(1, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c