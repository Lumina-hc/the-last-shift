class_name CamOverlay
extends Control

var font: Font
var bold_font: Font
var blend: float = 0.0
var battery: float = 100.0
var focal_mm: int = 35
var cooldown: float = 0.0
var focus_lock: bool = false
var clock_text: String = "00:00"
var photos: int = 0
var progress: float = 0.0
var zoom: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _draw() -> void:
	var a: float = clampf(blend, 0.0, 1.0)
	if a <= 0.01 or size.x < 10.0:
		return
	var s: Vector2 = size
	var c := Color(0.80, 0.82, 0.64, a * 0.86)
	var cd := Color(0.80, 0.82, 0.64, a * 0.42)
	var r := Rect2(56.0, 40.0, s.x - 112.0, s.y - 80.0)
	var x0: float = r.position.x
	var y0: float = r.position.y
	var x1: float = r.end.x
	var y1: float = r.end.y
	var arm: float = 44.0
	var th: float = 2.0
	draw_line(Vector2(x0, y0), Vector2(x0 + arm, y0), c, th)
	draw_line(Vector2(x0, y0), Vector2(x0, y0 + arm), c, th)
	draw_line(Vector2(x1, y0), Vector2(x1 - arm, y0), c, th)
	draw_line(Vector2(x1, y0), Vector2(x1, y0 + arm), c, th)
	draw_line(Vector2(x0, y1), Vector2(x0 + arm, y1), c, th)
	draw_line(Vector2(x0, y1), Vector2(x0, y1 - arm), c, th)
	draw_line(Vector2(x1, y1), Vector2(x1 - arm, y1), c, th)
	draw_line(Vector2(x1, y1), Vector2(x1, y1 - arm), c, th)
	var top: float = y0 + 74.0
	var bot: float = y1 - 62.0
	for i in [1, 2]:
		var gx: float = x0 + r.size.x * float(i) / 3.0
		var gy: float = top + (bot - top) * float(i) / 3.0
		draw_line(Vector2(gx, top), Vector2(gx, bot), Color(0.80, 0.82, 0.64, a * 0.05), 1.0)
		draw_line(Vector2(x0 + 18.0, gy), Vector2(x1 - 18.0, gy), Color(0.80, 0.82, 0.64, a * 0.05), 1.0)
	draw_line(Vector2(x0 + 18.0, y0 + 48.0), Vector2(x1 - 18.0, y0 + 48.0), cd, 1.0)
	draw_line(Vector2(x0 + 18.0, y1 - 46.0), Vector2(x1 - 18.0, y1 - 46.0), cd, 1.0)
	draw_circle(Vector2(s.x * 0.5, s.y * 0.5), 2.0, Color(0.86, 0.84, 0.66, a * 0.7))
	if font != null:
		var tcol := Color(0.86, 0.84, 0.66, a * 0.95)
		var tt: float = float(Time.get_ticks_msec()) * 0.001
		if fmod(tt, 1.4) < 0.85:
			draw_circle(Vector2(x0 + 28.0, y0 + 27.0), 5.0, Color(0.72, 0.16, 0.10, a * 0.95))
		draw_string(font, Vector2(x0 + 42.0, y0 + 34.0), "REC  /  DSLR-01  /  RAW", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cd)
		if bold_font != null:
			draw_string(bold_font, Vector2(x0 + 20.0, y0 + 90.0), clock_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, tcol)
			draw_string(bold_font, Vector2(x1 - 240.0, y0 + 90.0), "底片  %02d" % photos, HORIZONTAL_ALIGNMENT_RIGHT, 218.0, 26, tcol)
		draw_string(font, Vector2(x1 - 340.0, y0 + 34.0), "夜视  %d%%   ISO 12800" % int(round(progress * 100.0)), HORIZONTAL_ALIGNMENT_RIGHT, 318.0, 17, cd)
		draw_rect(Rect2(x0 + 22.0, y0 + 102.0, r.size.x - 44.0, 2.0), Color(0.80, 0.82, 0.64, a * 0.15), true)
		draw_rect(Rect2(x0 + 22.0, y0 + 102.0, (r.size.x - 44.0) * clampf(progress, 0.0, 1.0), 2.0), Color(0.52, 0.14, 0.10, a * 0.9), true)
		var low: bool = battery < 25.0
		var bcol: Color = UIKit.COL_WARN if low else tcol
		draw_string(font, Vector2(x0 + 22.0, y1 - 18.0), "焦距 %dmm   F2.8   1/60s" % focal_mm, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, tcol)
		draw_string(font, Vector2(x0 + 360.0, y1 - 18.0), "电量 %d%%" % int(round(battery)), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, bcol)
		draw_string(font, Vector2(x1 - 520.0, y1 - 18.0), "左键 快门   滚轮 变焦   右键 / F 放下", HORIZONTAL_ALIGNMENT_RIGHT, 498.0, 18, cd)
	var cx: float = s.x * 0.5
	var cy: float = s.y * 0.5
	var zoom_k: float = 1.0 - zoom * 0.18
	var hw: float = (64.0 if not focus_lock else 46.0) * zoom_k
	var hh: float = (46.0 if not focus_lock else 34.0) * zoom_k
	var fc: Color = (Color(0.82, 0.66, 0.30, a) if focus_lock else Color(0.84, 0.83, 0.67, a * 0.78))
	var tick: float = 11.0
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var px: float = cx + sx * hw
			var py: float = cy + sy * hh
			draw_line(Vector2(px, py), Vector2(px - sx * tick, py), fc, 2.0)
			draw_line(Vector2(px, py), Vector2(px, py - sy * tick), fc, 2.0)
	if focus_lock:
		draw_circle(Vector2(cx, cy), 3.0, Color(0.82, 0.66, 0.30, a))
		if bold_font != null:
			draw_string(bold_font, Vector2(cx + hw + 12.0, cy - 8.0), "合焦", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.82, 0.66, 0.30, a))
	if cooldown > 0.02:
		var k: float = clampf(1.0 - cooldown / 0.9, 0.0, 1.0)
		draw_rect(Rect2(cx - 44.0, cy + hh + 18.0, 88.0, 3.0), Color(0.80, 0.82, 0.64, a * 0.2), true)
		draw_rect(Rect2(cx - 44.0, cy + hh + 18.0, 88.0 * k, 3.0), Color(0.56, 0.16, 0.12, a * 0.9), true)
		if font != null:
			draw_string(font, Vector2(cx - 40.0, cy + hh + 42.0), "快门回充中", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 15, cd)