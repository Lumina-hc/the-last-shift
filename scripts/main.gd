extends Node

enum State { MENU, INTRO, PLAYING, PAUSED, WIN, LOSE }

const HOSPITAL_SCENE := preload("res://assets/models/hospital.glb")
const FONT_HEI := preload("res://assets/fonts/simhei.ttf")
const FONT_KAI := preload("res://assets/fonts/simkai.ttf")
const SHIFT_SECONDS := 360.0
const START_POS := Vector3(0.2, 0.05, 21.6)
const SURF_CFG := {
	"wall_upper": ["tex_plaster", 0.42, 1, 1.0, 0.85, 1.0, 0.0, 0.0],
	"wall_lower": ["tex_paint", 0.5, 1, 1.0, 0.7, 1.0, 0.0, 0.0],
	"wall_cap": ["tex_paint", 0.7, 1, 1.0, 0.5, 1.0, 0.0, 0.0],
	"baseboard": ["tex_paint", 1.1, 1, 1.0, 0.7, 1.0, 0.0, 0.0],
	"ceiling": ["tex_ceiling", 0.9, 3, 0.62, 0.9, 1.0, 0.0, 0.0],
	"ceil_dark": ["tex_ceiling", 0.9, 3, 0.62, 1.0, 1.0, 0.0, 0.0],
	"floor_slab": ["tex_concrete", 0.5, 0, 1.0, 0.5, 1.0, 0.0, 0.0],
	"tile_ca": ["tex_tile", 0.95, 2, 1.0, 0.6, 1.0, -0.08, 0.0],
	"tile_cb": ["tex_tile", 0.95, 2, 1.0, 0.6, 1.0, -0.08, 0.0],
	"tile_wa": ["tex_tile", 0.95, 2, 0.96, 0.55, 1.0, -0.06, 0.0],
	"tile_wb": ["tex_tile", 0.95, 2, 0.96, 0.55, 1.0, -0.06, 0.0],
	"tile_la": ["tex_tile", 0.95, 2, 1.075, 0.7, 1.0, -0.08, 0.0],
	"tile_lb": ["tex_tile", 0.95, 2, 1.075, 0.7, 1.0, -0.08, 0.0],
	"door": ["tex_wood", 0.95, 1, 1.0, 0.55, 1.0, 0.0, 0.0],
	"door_dark": ["tex_wood", 1.0, 1, 1.0, 0.55, 1.0, 0.0, 0.0],
	"wood_desk": ["tex_wood", 1.3, 0, 1.0, 0.4, 1.0, 0.0, 0.0],
	"wood_top": ["tex_wood", 1.3, 0, 1.0, 0.4, 1.0, 0.0, 0.0],
	"cork": ["tex_wood", 1.8, 0, 1.0, 0.5, 1.0, 0.0, 0.0],
	"frame": ["tex_paint", 1.1, 1, 1.0, 0.6, 1.0, 0.0, 0.0],
	"accent_dark": ["tex_paint", 1.1, 1, 1.0, 0.5, 1.0, 0.0, 0.0],
	"accent_teal": ["tex_paint", 1.1, 1, 1.0, 0.55, 1.0, 0.0, 0.0],
	"metal": ["tex_metal", 0.9, 0, 1.0, 0.5, 1.0, 0.0, -1.0],
	"metal_dark": ["tex_metal", 0.9, 0, 1.0, 0.6, 1.0, 0.0, -1.0],
	"metal_light": ["tex_metal", 0.9, 0, 1.0, 0.55, 1.0, 0.0, -1.0],
	"rail": ["tex_wood", 1.2, 0, 1.0, 0.5, 1.0, 0.0, 0.0],
	"fabric_teal": ["tex_fabric", 2.4, 0, 1.0, 0.5, 1.0, 0.05, 0.0],
	"fabric_blue": ["tex_fabric", 2.4, 0, 1.0, 0.5, 1.0, 0.05, 0.0],
	"fabric_cream": ["tex_fabric", 2.4, 0, 1.0, 0.55, 1.0, 0.05, 0.0],
	"fabric_rust": ["tex_fabric", 2.4, 0, 1.0, 0.55, 1.0, 0.05, 0.0],
	"curtain": ["tex_fabric", 1.5, 1, 1.0, 0.6, 1.0, 0.02, 0.0],
	"curtain_dark": ["tex_fabric", 1.5, 1, 1.0, 0.6, 1.0, 0.02, 0.0],
	"pillow": ["tex_fabric", 2.2, 0, 1.0, 0.55, 1.0, 0.03, 0.0],
	"mattress": ["tex_fabric", 2.0, 0, 1.0, 0.65, 1.0, 0.03, 0.0],
	"blanket_teal": ["tex_fabric", 2.2, 0, 1.0, 0.6, 1.0, 0.02, 0.0],
	"blanket_blue": ["tex_fabric", 2.2, 0, 1.0, 0.6, 1.0, 0.02, 0.0],
	"blanket_cream": ["tex_fabric", 2.2, 0, 1.0, 0.65, 1.0, 0.02, 0.0],
	"sheet_dirty": ["tex_fabric", 1.8, 0, 1.0, 0.7, 1.0, 0.02, 0.0],
	"sheet_blood": ["tex_fabric", 1.8, 0, 1.0, 0.6, 1.0, 0.05, 0.0],
	"gown": ["tex_fabric", 2.6, 0, 1.0, 0.5, 1.0, 0.03, 0.0],
	"gown_dark": ["tex_fabric", 2.6, 0, 1.0, 0.55, 1.0, 0.03, 0.0],
	"restraint": ["tex_fabric", 3.2, 0, 1.0, 0.4, 1.0, 0.0, 0.0],
	"paper": ["tex_paper", 2.4, 0, 1.0, 0.4, 1.0, 0.0, 0.0],
	"paper_old": ["tex_paper", 2.4, 0, 1.0, 0.6, 1.0, 0.0, 0.0],
	"plant_pot": ["tex_concrete", 1.8, 0, 1.0, 0.5, 1.0, 0.0, 0.0]
}

var state: int = State.MENU
var env: Environment
var world_env: WorldEnvironment
var moon: DirectionalLight3D
var menu_cam: Camera3D
var grid: Dictionary
var lights: Array = []
var window_mats: Array[BaseMaterial3D] = []
var audio: GameAudio
var player: Player
var ghost: Ghost
var ui: GameUI
var sign_font: SystemFont
var sign_font_regular: SystemFont
var scrawl_font: SystemFont

var elapsed: float = 0.0
var intro_timer: float = 0.0
var spawn_timer: float = 4.2
var photos: int = 0
var attempts: int = 0
var dawn_t: float = 0.0
var result_shown: bool = false
var lose_timer: float = 0.0
var jump_dir: Vector3 = Vector3(0, 0, -1)
var menu_t: float = 0.0
var et: float = 0.0
var last_ward_key: String = ""
var danger_s: float = 0.0
var rng := RandomNumberGenerator.new()
var debug_mode: String = ""
var sens_value: float = 1.0
var vol_value: float = 0.8
var fullscreen_on: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			debug_mode = a.substr(7)
		elif a.begins_with("--"):
			debug_mode = a.substr(2)
	_setup_input()
	grid = MapData.build_grid()
	sign_font = _make_sign_font(700)
	sign_font_regular = _make_sign_font(450)
	scrawl_font = _make_scrawl_font()
	_build_environment()
	_build_world()
	_build_lights()
	_build_labels()
	_build_menu_cam()
	audio = GameAudio.new()
	add_child(audio)
	player = Player.new()
	player.main = self
	add_child(player)
	_load_settings()
	player.reset_state(START_POS, 0.0)
	ghost = Ghost.new()
	ghost.main = self
	add_child(ghost)
	ui = GameUI.new()
	ui.main = self
	add_child(ui)
	_enter_menu()
	if debug_mode != "":
		call_deferred("_run_debug")

func _make_sign_font(weight: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["SimHei", "Microsoft YaHei UI", "Microsoft YaHei", "Noto Sans CJK SC", "sans-serif"])
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.allow_system_fallback = true
	f.fallbacks = [FONT_HEI]
	return f

func _make_scrawl_font() -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["KaiTi", "STKaiti", "KaiTi_GB2312", "SimKai", "FangSong", "STFangsong", "SimSun", "serif"])
	f.font_weight = 500
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.allow_system_fallback = true
	f.fallbacks = [FONT_KAI, FONT_HEI]
	return f

func _add_key_action(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action, ev)

func _add_mouse_action(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("camera_toggle", KEY_F)
	_add_key_action("pause", KEY_ESCAPE)
	_add_mouse_action("camera_raise", MOUSE_BUTTON_RIGHT)
	_add_mouse_action("shoot", MOUSE_BUTTON_LEFT)
	_add_mouse_action("zoom_in", MOUSE_BUTTON_WHEEL_UP)
	_add_mouse_action("zoom_out", MOUSE_BUTTON_WHEEL_DOWN)

func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.004, 0.004)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.36, 0.38, 0.34)
	env.ambient_light_energy = 0.50
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.22
	env.tonemap_white = 1.3
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_strength = 1.0
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.8
	env.ssao_power = 1.6
	env.ssao_light_affect = 0.2
	env.fog_enabled = true
	env.fog_light_color = Color(0.050, 0.055, 0.044)
	env.fog_light_energy = 1.0
	env.fog_density = 0.011
	env.fog_sky_affect = 0.2
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.86
	world_env.environment = env
	add_child(world_env)
	moon = DirectionalLight3D.new()
	moon.light_color = Color(0.40, 0.47, 0.60)
	moon.light_energy = 0.12
	moon.rotation_degrees = Vector3(-48.0, 32.0, 0.0)
	moon.shadow_enabled = false
	add_child(moon)

func _build_world() -> void:
	var hospital: Node3D = HOSPITAL_SCENE.instantiate()
	var body := StaticBody3D.new()
	body.name = "HospitalBody"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	body.add_child(hospital)
	var stack: Array[Node] = [hospital]
	var meshes: Array[MeshInstance3D] = []
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			meshes.append(n)
		for c in n.get_children():
			stack.append(c)
	var glass_originals: Array[BaseMaterial3D] = []
	var seen: Dictionary = {}
	var glass_slots: Array = []
	var surf_shader: Shader = preload("res://shaders/surface.gdshader")
	var surf_cache: Dictionary = {}
	var surf_tex: Dictionary = {}
	for mi in meshes:
		if mi.mesh == null:
			continue
		var shape: ConcavePolygonShape3D = mi.mesh.create_trimesh_shape()
		if shape != null:
			var cs := CollisionShape3D.new()
			cs.shape = shape
			body.add_child(cs)
		for i in mi.mesh.get_surface_count():
			var mat: Material = mi.mesh.surface_get_material(i)
			if mat is BaseMaterial3D:
				var bm: BaseMaterial3D = mat
				if bm.resource_name.begins_with("window_glass"):
					var id: int = bm.get_instance_id()
					if not seen.has(id):
						seen[id] = glass_originals.size()
						glass_originals.append(bm)
					glass_slots.append([mi, i, seen[id]])
				elif SURF_CFG.has(bm.resource_name):
					var nm: String = bm.resource_name
					if not surf_cache.has(nm):
						var cfg: Array = SURF_CFG[nm]
						var sm := ShaderMaterial.new()
						sm.shader = surf_shader
						var tkey: String = cfg[0]
						if not surf_tex.has(tkey):
							surf_tex[tkey] = load("res://assets/textures/%s.png" % tkey)
						sm.set_shader_parameter("tex", surf_tex[tkey])
						sm.set_shader_parameter("tint", bm.albedo_color)
						sm.set_shader_parameter("scale", float(cfg[1]))
						sm.set_shader_parameter("mode", int(cfg[2]))
						sm.set_shader_parameter("tile_size", float(cfg[3]))
						sm.set_shader_parameter("grime_amount", float(cfg[4]))
						sm.set_shader_parameter("tex_strength", float(cfg[5]))
						sm.set_shader_parameter("rough_base", clampf(bm.roughness + float(cfg[6]), 0.05, 1.0))
						sm.set_shader_parameter("metallic_base", bm.metallic if float(cfg[7]) < 0.0 else float(cfg[7]))
						surf_cache[nm] = sm
					mi.set_surface_override_material(i, surf_cache[nm])
	for gm in glass_originals:
		var dup: BaseMaterial3D = gm.duplicate()
		dup.albedo_color = Color(0.016, 0.024, 0.036)
		dup.emission_enabled = true
		dup.emission = Color(0.03, 0.06, 0.10)
		dup.emission_energy_multiplier = 0.32
		window_mats.append(dup)
	for slot in glass_slots:
		var mi2: MeshInstance3D = slot[0]
		mi2.set_surface_override_material(slot[1], window_mats[slot[2]])

func _add_light(pos: Vector3, color: Color, energy: float, light_range: float, shadow: bool, flicker: float, side: int = 0, idx: int = -1) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = light_range
	l.omni_attenuation = 1.25
	l.light_specular = 0.35
	l.shadow_enabled = shadow
	add_child(l)
	lights.append({
		"node": l, "base": energy, "color": color, "flicker": flicker,
		"phase": rng.randf() * TAU, "cue": 0.0, "side": side, "idx": idx, "pos": pos
	})

func _build_lights() -> void:
	var warm := Color(0.93, 0.82, 0.58)
	var cool := Color(0.66, 0.76, 0.68)
	var corridor_energy := [1.9, 0.30, 1.7, 1.9, 0.28, 1.5]
	var corridor_flicker := [0.24, 0.72, 0.66, 0.22, 0.70, 0.72]
	for i in MapData.ROOM_CENTERS.size():
		var zc: float = MapData.ROOM_CENTERS[i]
		var on_c: bool = corridor_energy[i] > 0.5
		_add_light(Vector3(0.0, 2.9, zc), warm if on_c else Color(0.60, 0.70, 0.74), corridor_energy[i], 9.5, i in [0, 2], corridor_flicker[i], 0, i)
	for r in MapData.all_rooms():
		if not r["light"]:
			continue
		var side: int = r["side"]
		var idx: int = r["idx"]
		var en: float = 1.25 if r["ward"] else 0.95
		var fl: float = 0.16
		if r["wing"] == "A":
			var zc2: float = MapData.ROOM_CENTERS[idx] - 0.2
			var col: Color = cool if idx % 2 == 0 else warm
			if idx == 2:
				fl = 0.70
			_add_light(Vector3(side * 5.9, 2.85, zc2), col, en, 7.0, false, fl, side, idx)
		elif r["wing"] == "B":
			var zcb: float = MapData.B_CENTERS[idx]
			var colb: Color = cool if (idx + (0 if side < 0 else 1)) % 2 == 0 else warm
			_add_light(Vector3(18.0 - side * 3.83, 2.85, zcb), colb, 1.2, 7.0, false, fl, side, idx)
		else:
			var xc: float = MapData.C_CENTERS[idx]
			var colc: Color = warm if idx % 2 == 0 else cool
			_add_light(Vector3(xc, 2.85, 27.4), colc, 1.2, 7.0, false, fl, idx, 30)
	_add_light(Vector3(0.15, 2.9, -19.9), warm, 1.45, 9.0, true, 0.18, 10, -1)
	_add_light(Vector3(0.0, 2.9, 19.35), warm, 1.45, 9.0, true, 0.16, 11, -1)
	_add_light(Vector3(-2.25, 1.25, 18.75), Color(0.30, 0.56, 0.54), 0.42, 2.8, false, 0.12, 12, -1)
	_add_light(Vector3(3.05, 1.42, -20.45), Color(0.30, 0.56, 0.54), 0.36, 2.8, false, 0.12, 13, -1)
	_add_light(Vector3(0.0, 2.58, -21.45), Color(1.0, 0.22, 0.18), 0.42, 2.6, false, 0.26, 14, -1)
	_add_light(Vector3(9.0, 2.9, -20.0), warm, 1.5, 8.5, false, 0.14, 20, -1)
	_add_light(Vector3(12.4, 2.9, -20.0), Color(0.60, 0.70, 0.74), 0.32, 7.5, false, 0.72, 20, -2)
	var hub_lights: Array = [
		[16.6, -21.9, 1.65, 0.14, warm, true], [23.4, -21.9, 0.30, 0.72, cool, false],
		[16.4, -15.0, 1.55, 0.16, cool, false], [23.4, -15.0, 1.6, 0.14, warm, false],
		[21.5, -14.0, 0.24, 0.74, cool, false], [28.4, -19.0, 0.24, 0.70, cool, false]
	]
	for h in hub_lights:
		_add_light(Vector3(h[0], 2.9, h[1]), h[4], h[2], 9.0, h[5], h[3], 30, 0)
	_add_light(Vector3(17.5, 1.55, -23.5), Color(0.32, 0.62, 0.60), 0.34, 3.0, false, 0.10, 30, 1)
	_add_light(Vector3(21.4, 2.7, -18.6), Color(1.0, 0.22, 0.18), 0.34, 4.8, false, 0.24, 30, 2)
	var bz := [-8.4, -3.4, 1.6, 6.6, 11.6, 16.6, 21.4]
	var be := [1.7, 0.26, 1.65, 1.6, 0.30, 1.55, 0.22]
	var bf := [0.12, 0.74, 0.14, 0.12, 0.72, 0.14, 0.74]
	for i in bz.size():
		var onb: bool = be[i] > 0.5
		_add_light(Vector3(20.0, 2.9, bz[i]), warm if onb else Color(0.60, 0.70, 0.74), be[i], 8.5, i == 2, bf[i], 40, i)
	_add_light(Vector3(6.6, 2.9, 22.25), warm, 1.85, 11.0, true, 0.18, 21, 0)
	_add_light(Vector3(12.4, 2.9, 22.25), Color(0.60, 0.70, 0.74), 0.28, 8.0, false, 0.72, 21, 1)
	_add_light(Vector3(18.6, 2.9, 22.7), warm, 1.8, 10.5, false, 0.20, 21, 2)

func _make_label(text: String, pos: Vector3, rot_y: float, pixel: float, fsize: int, color: Color, use_bold: bool = true, outline: int = 0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.rotation.y = rot_y
	l.pixel_size = pixel
	l.font_size = fsize
	l.font = sign_font if use_bold else sign_font_regular
	l.modulate = color
	l.outline_size = outline
	l.outline_modulate = Color(0.02, 0.014, 0.01, 1.0)
	l.shaded = false
	l.double_sided = false
	l.no_depth_test = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	add_child(l)
	return l

func _make_scrawl(text: String, pos: Vector3, rot_y: float, fsize: int, pixel: float, color: Color, tilt: float = 0.0, outline: int = 10) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.rotation = Vector3(0.0, rot_y, tilt)
	l.pixel_size = pixel
	l.font_size = fsize
	l.font = scrawl_font
	l.modulate = color
	l.outline_size = outline
	l.outline_modulate = Color(0.012, 0.007, 0.006, 0.92)
	l.shaded = false
	l.double_sided = false
	l.no_depth_test = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	add_child(l)
	return l

func _build_labels() -> void:
	var red_a := Color(0.48, 0.075, 0.055, 1.0)
	var red_b := Color(0.58, 0.12, 0.085, 1.0)
	var red_c := Color(0.26, 0.045, 0.035, 1.0)
	for r in MapData.all_rooms():
		var side: int = r["side"]
		var idx: int = r["idx"]
		var txt: String = "%s  %s" % [r["num"], r["name"]]
		var col := Color(0.68, 0.63, 0.51, 1.0) if r["ward"] else Color(0.52, 0.48, 0.40, 1.0)
		if r["wing"] == "A":
			var zc: float = MapData.ROOM_CENTERS[idx]
			_make_label(txt, Vector3(side * 1.948, 2.585, zc), -side * PI * 0.5, 0.00275, 42, col, true)
		elif r["wing"] == "B":
			var zcb: float = MapData.B_CENTERS[idx]
			_make_label(txt, Vector3(18.0 - side * 0.03, 2.585, zcb), -side * PI * 0.5, 0.00275, 42, col, true)
		else:
			var xc: float = MapData.C_CENTERS[idx]
			_make_label(txt, Vector3(xc, 2.585, 23.97), PI, 0.00275, 42, col, true)
	_make_label("夜间封闭 · 06:00 开启", Vector3(0.0, 2.42, 22.80), PI, 0.0031, 40, Color(0.70, 0.40, 0.32, 1.0), true, 8)
	_make_label("手术部 · 夜间封闭", Vector3(0.0, 2.90, -21.69), 0.0, 0.0029, 38, Color(0.68, 0.38, 0.30, 1.0), true)
	_make_label("护士站", Vector3(3.15, 0.72, -20.372), 0.0, 0.0032, 44, Color(0.64, 0.60, 0.48, 1.0), true)
	_make_label("夜 班 守 则\n\n一  零点以后，不许停下巡逻。\n二  相机不许离手。\n三  病房里有人叫你，不要答应。\n四  看见她，先按快门，再想别的。\n五  06:00 之前，不要离开住院部。\n\n—— 安保科（旧）", Vector3(3.112, 1.66, 19.6), -PI * 0.5, 0.0022, 31, Color(0.70, 0.65, 0.53, 1.0), false)
	_make_label("B 区 住院部", Vector3(-0.0, 2.99, -10.0), 0.0, 0.0025, 34, Color(0.48, 0.44, 0.34, 0.82), false)

	var wall_scrawls: Array = [
		["好 冷", -1, -16.6, 1.84, 122, 0.0026, red_b, 0.05],
		["没 人 来 看 我", -1, -13.4, 1.66, 96, 0.0024, red_a, -0.04],
		["别 回 头", -1, -11.1, 1.72, 124, 0.0027, red_a, -0.05],
		["床 底 下\n有 人", -1, -8.0, 1.55, 104, 0.0025, red_b, 0.04],
		["听 见 你 了", -1, -5.55, 1.68, 110, 0.0026, red_b, -0.03],
		["她 出 来 了", -1, 0.05, 1.72, 112, 0.0027, red_a, 0.04],
		["别 靠 近", -1, 3.0, 1.6, 116, 0.0026, red_b, -0.05],
		["它 们\n还 活 着", -1, 10.78, 2.16, 102, 0.0025, red_c, 0.03],
		["床 底 下", 1, -16.6, 1.66, 122, 0.0026, red_a, 0.04],
		["我 看 见 你 了\n别 回 头", 1, -13.4, 1.58, 100, 0.0024, red_b, -0.04],
		["别 数 了", 1, -11.1, 1.8, 122, 0.0026, red_b, 0.05],
		["她 在 门 后", 1, -8.0, 1.62, 108, 0.0025, red_a, -0.03],
		["她 在 看 你", 1, -5.55, 1.74, 116, 0.0027, red_b, 0.04],
		["别 抬 头", 1, -2.35, 1.62, 118, 0.0026, red_c, -0.04],
		["别 眨 眼", 1, 0.05, 1.66, 124, 0.0027, red_a, 0.05],
		["我 数 到 六 点", 1, 3.05, 1.58, 104, 0.0024, red_b, -0.03]
	]
	for ws in wall_scrawls:
		var side: int = ws[1]
		_make_scrawl(ws[0], Vector3(side * 1.974, ws[3], ws[2]), -side * PI * 0.5, ws[4], ws[5], ws[6], ws[7])

	var door_scrawls: Array = [
		["别 拍 我", -2.045, 1.9, -4.0, PI * 0.5, 118, 0.0027, red_b, 0.05],
		["别 进", -2.045, 1.9, 7.1, PI * 0.5, 124, 0.0029, red_a, -0.04],
		["还 活 着", -2.045, 1.94, 12.65, PI * 0.5, 108, 0.0026, red_a, 0.04],
		["有 人", 2.045, 1.92, 7.1, -PI * 0.5, 116, 0.0027, red_b, -0.04],
		["没 有 出 口", 2.045, 1.92, 12.65, -PI * 0.5, 100, 0.0025, red_c, 0.04]
	]
	for ds in door_scrawls:
		_make_scrawl(ds[0], Vector3(ds[1], ds[2], ds[3]), ds[4], ds[5], ds[6], ds[7], ds[8])

	_make_scrawl("06:00 之 前 别 停 下", Vector3(-3.05, 2.2, -21.775), 0.0, 116, 0.0025, red_a, 0.025)
	_make_scrawl("她 从 这 里 出 来", Vector3(2.95, 2.1, -21.775), 0.0, 108, 0.0024, red_b, -0.04)
	_make_scrawl("别 上 电 梯", Vector3(-4.485, 1.72, -19.5), PI * 0.5, 116, 0.0026, red_b, 0.05)
	_make_scrawl("她 怕 光", Vector3(4.485, 2.42, -19.0), -PI * 0.5, 110, 0.0026, red_a, -0.05)
	_make_scrawl("没 人 值 班", Vector3(3.15, 0.44, -20.375), 0.0, 104, 0.0023, red_a, -0.02)
	_make_scrawl("放 我 出 去", Vector3(0.1, 2.04, 22.835), PI, 162, 0.0029, Color(0.45, 0.065, 0.05, 1.0), 0.025, 14)
	_make_scrawl("她 怕 光", Vector3(-0.42, 1.3, 22.835), PI, 100, 0.0024, red_b, -0.05)
	_make_scrawl("天 亮 了 吗", Vector3(0.62, 1.4, 22.835), PI, 96, 0.0024, red_a, 0.05)
	_make_scrawl("几 点 了", Vector3(-3.185, 1.88, 16.6), PI * 0.5, 110, 0.0026, red_b, 0.04)
	_make_scrawl("别 相 信 相 机", Vector3(3.185, 1.92, 21.2), -PI * 0.5, 100, 0.0025, red_c, -0.04)

	var ward_text := {
		"101": "好 冷\n没 人 来 看 我",
		"102": "他 们 把 我 忘 了\n就 在 这 张 床 上",
		"103": "床 底 下\n有 人 在 喘 气",
		"104": "我 看 见 你 了\n你 举 着 相 机",
		"107": "护 士 站 没 人\n她 不 在 那 里",
		"108": "别 拍 我\n拍 了 我 就 跟 着 你",
		"109": "一 起 值 班 吧\n值 到 六 点",
		"110": "数 到 六 点\n就 放 你 走",
		"201": "这 层 都 是 我 的",
		"202": "护 士 不 来 了",
		"203": "别 敲 门",
		"204": "我 住 这 间",
		"205": "你 拍 不 到 我",
		"206": "天 亮 还 早",
		"209": "床 是 空 的",
		"210": "你 后 面",
		"211": "别 关 灯",
		"212": "一 起 躺 一 会",
		"213": "没 有 二 楼",
		"214": "数 到 六 点",
		"301": "手 术 没 做 完",
		"302": "麻 药 还 在",
		"303": "别 看 那 张 床"
	}
	var wi: int = 0
	for r in MapData.all_rooms():
		if not r["ward"]:
			continue
		var side: int = r["side"]
		var wc: Color = red_c if wi % 2 == 0 else red_a
		if r["wing"] == "A":
			var zc: float = MapData.ROOM_CENTERS[r["idx"]]
			_make_scrawl(ward_text[r["num"]], Vector3(side * 9.986, 2.3, zc + 0.9), -side * PI * 0.5, 108, 0.0026, wc, 0.03 if side < 0 else -0.03, 12)
		elif r["wing"] == "B":
			var zcb: float = MapData.B_CENTERS[r["idx"]]
			_make_scrawl(ward_text[r["num"]], Vector3(10.804 if side < 0 else 29.196, 2.25, zcb + side * 0.55), -side * PI * 0.5, 104, 0.0024, wc, 0.03 if side < 0 else -0.03, 12)
		else:
			var xc: float = MapData.C_CENTERS[r["idx"]]
			_make_scrawl(ward_text[r["num"]], Vector3(xc + 0.3, 2.25, 31.196), PI, 104, 0.0024, wc, 0.03, 12)
		wi += 1
	var bc_scrawls: Array = [
		["别 进 那 扇 门", 18.026, 1.7, -7.8, PI * 0.5, 110, 0.0026, red_b, 0.04],
		["她 在 走 廊", 18.026, 1.6, 1.0, PI * 0.5, 100, 0.0025, red_a, -0.04],
		["别 数 房 门", 18.026, 1.72, 9.5, PI * 0.5, 112, 0.0026, red_b, 0.04],
		["出 不 去", 21.974, 1.66, -9.2, -PI * 0.5, 120, 0.0027, red_a, 0.04],
		["她 跟 着 你", 21.974, 1.6, 4.2, -PI * 0.5, 108, 0.0025, red_b, -0.04],
		["回 头", 21.974, 1.8, 13.5, -PI * 0.5, 130, 0.0028, red_c, 0.05],
		["没 有 出 口", 22.6, 2.2, -23.97, 0.0, 120, 0.0028, red_b, 0.03],
		["别 按 电 梯", 20.2, 2.2, -23.97, 0.0, 100, 0.0024, red_c, -0.04],
		["都 是 你 的", 16.4, 2.3, -12.02, PI, 112, 0.0026, red_a, 0.04],
		["一 起 等 天 亮", 23.6, 2.2, -12.02, PI, 104, 0.0024, red_b, -0.03],
		["回 去 吧", 25.98, 2.25, -15.8, -PI * 0.5, 106, 0.0025, red_c, 0.03],
		["手 术 室 在 里 面", 12.2, 2.1, 20.53, 0.0, 102, 0.0024, red_b, 0.03],
		["别 进 304", 16.5, 2.2, 23.97, PI, 108, 0.0026, red_a, -0.04]
	]
	for bs in bc_scrawls:
		_make_scrawl(bs[0], Vector3(bs[1], bs[2], bs[3]), bs[4], bs[5], bs[6], bs[7], bs[8])

func _build_menu_cam() -> void:
	menu_cam = Camera3D.new()
	menu_cam.fov = 64.0
	menu_cam.near = 0.05
	menu_cam.far = 90.0
	menu_cam.position = Vector3(0.35, 1.62, 11.5)
	add_child(menu_cam)
	menu_cam.look_at(Vector3(0.0, 1.42, -6.0), Vector3.UP)
	menu_cam.current = true

func _enter_menu() -> void:
	state = State.MENU
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.reset_state(START_POS, 0.0)
	player.cam.current = false
	menu_cam.current = true
	ghost.reset_ghost()
	audio.set_paused(false)
	audio.set_danger(0.0)
	_reset_environment()
	ui.show_menu()
	elapsed = 0.0
	photos = 0
	attempts = 0
	spawn_timer = 4.2
	dawn_t = 0.0
	result_shown = false
	lose_timer = 0.0
	danger_s = 0.0
	last_ward_key = ""
	menu_t = 0.0

func _reset_environment() -> void:
	env.ambient_light_color = Color(0.36, 0.38, 0.34)
	env.ambient_light_energy = 0.50
	env.fog_light_color = Color(0.050, 0.055, 0.044)
	env.fog_density = 0.011
	env.tonemap_exposure = 1.22
	env.background_color = Color(0.004, 0.004, 0.004)
	moon.light_color = Color(0.40, 0.47, 0.60)
	moon.light_energy = 0.12
	for m in window_mats:
		m.albedo_color = Color(0.016, 0.024, 0.036)
		m.emission = Color(0.03, 0.06, 0.10)
		m.emission_energy_multiplier = 0.32
	for ld in lights:
		var l: OmniLight3D = ld["node"]
		l.light_color = ld["color"]
		ld["cue"] = 0.0

func start_shift() -> void:
	state = State.INTRO
	intro_timer = 2.8
	elapsed = 0.0
	photos = 0
	attempts = 0
	spawn_timer = 4.2
	dawn_t = 0.0
	result_shown = false
	lose_timer = 0.0
	danger_s = 0.0
	last_ward_key = ""
	_reset_environment()
	ghost.reset_ghost()
	ghost.set_paused(false)
	audio.set_paused(false)
	audio.set_danger(0.0)
	player.reset_state(START_POS, 0.0)
	player.cam.current = true
	menu_cam.current = false
	player.input_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ui.hide_pause()
	ui.hide_result()
	ui.show_hud()
	ui.play_intro()
	ui.set_clock("00:00", 0.0)
	ui.set_photos(0)
	ui.set_objective("坚持到 06:00")
	ui.set_danger(0.0)
	ui.set_focus_lock(false)
	ui.set_cam_blend(0.0)
	ui.set_battery(100.0, 0.0)
	ui.set_stamina(100.0, false)

func pause_game() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	player.input_enabled = false
	player.cam_hold = false
	ghost.set_paused(true)
	audio.set_paused(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.show_pause()

func resume_game() -> void:
	if state != State.PAUSED:
		return
	state = State.PLAYING
	ghost.set_paused(false)
	audio.set_paused(false)
	player.input_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ui.hide_pause()

func return_to_menu() -> void:
	ui.hide_pause()
	ui.hide_result()
	ghost.set_paused(false)
	audio.set_paused(false)
	_enter_menu()

func quit_game() -> void:
	get_tree().quit()

func set_sensitivity(v: float) -> void:
	sens_value = clampf(v, 0.4, 2.4)
	if player != null:
		player.set_sensitivity(sens_value)

func set_volume(v: float) -> void:
	vol_value = clampf(v, 0.0, 1.0)
	AudioServer.set_bus_mute(0, vol_value <= 0.001)
	if vol_value > 0.001:
		AudioServer.set_bus_volume_db(0, linear_to_db(vol_value))

func set_fullscreen(on: bool) -> void:
	fullscreen_on = on
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		sens_value = clampf(float(cfg.get_value("settings", "sens", 1.0)), 0.4, 2.4)
		vol_value = clampf(float(cfg.get_value("settings", "volume", 0.8)), 0.0, 1.0)
		fullscreen_on = bool(cfg.get_value("settings", "fullscreen", false))
	set_volume(vol_value)
	set_sensitivity(sens_value)
	if fullscreen_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "sens", sens_value)
	cfg.set_value("settings", "volume", vol_value)
	cfg.set_value("settings", "fullscreen", fullscreen_on)
	cfg.save("user://settings.cfg")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if state == State.PLAYING:
			pause_game()
			get_viewport().set_input_as_handled()
		elif state == State.PAUSED:
			resume_game()
			get_viewport().set_input_as_handled()

func _spawn_ghost() -> void:
	var wards: Array = MapData.wards()
	var ppos: Vector3 = player.global_position
	var candidates: Array = []
	for w in wards:
		var sp: Vector3 = MapData.ward_spawn_pt(w)
		var key: String = MapData.room_key(w)
		var d: float = Vector2(sp.x - ppos.x, sp.z - ppos.z).length()
		if d > 6.0 and key != last_ward_key:
			candidates.append(w)
	if candidates.size() == 0:
		for w in wards:
			var key2: String = MapData.room_key(w)
			if key2 != last_ward_key:
				candidates.append(w)
	if candidates.size() == 0:
		candidates = wards
	var pick: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	last_ward_key = MapData.room_key(pick)
	var spd: float = 3.55 + minf(1.45, float(photos) * 0.105) + clampf(elapsed / SHIFT_SECONDS, 0.0, 1.0) * 0.40
	var sp3: Vector3 = MapData.ward_spawn_pt(pick)
	ghost.spawn(sp3, spd, MapData.ward_spawn_yaw(pick))

func on_player_shoot() -> void:
	if state != State.PLAYING:
		return
	attempts += 1
	var max_range: float = 13.0 + player.get_zoom() * 9.0
	var hit: bool = ghost.try_capture(player.cam, max_range, 0.9)
	if not hit:
		ui.show_toast("没拍到。", Color(0.68, 0.66, 0.60, 1.0), 1.0)

func on_ghost_captured() -> void:
	photos += 1
	ui.set_photos(photos)
	spawn_timer = maxf(3.6, 6.4 - float(photos) * 0.075)
	ui.show_toast("拍到了。", Color(0.88, 0.84, 0.76, 1.0), 1.6)

func on_player_caught() -> void:
	if state != State.PLAYING:
		return
	state = State.LOSE
	lose_timer = 0.0
	result_shown = false
	player.input_enabled = false
	player.cam_hold = false
	player.cam_toggle = false
	player.velocity = Vector3.ZERO
	var jf: Vector3 = -player.cam.global_transform.basis.z
	jf.y = 0.0
	if jf.length() < 0.05:
		jf = Vector3(player.global_position.x - ghost.global_position.x, 0.0, player.global_position.z - ghost.global_position.z)
	if jf.length() < 0.05:
		jf = Vector3(0, 0, -1)
	jf = jf.normalized()
	var ray_from: Vector3 = player.global_position + Vector3(0.0, 1.2, 0.0)
	var ray_q := PhysicsRayQueryParameters3D.create(ray_from, ray_from + jf * 1.5, 1)
	var ray_hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(ray_q)
	if not ray_hit.is_empty():
		var alt: Vector3 = Vector3(player.global_position.x - ghost.global_position.x, 0.0, player.global_position.z - ghost.global_position.z)
		jf = alt.normalized() if alt.length() > 0.1 else -jf
	jump_dir = jf
	audio.play_sfx("lose_sting", -1.0)
	audio.set_danger(1.0)
	env.ambient_light_energy = 0.13
	env.fog_density = 0.024
	env.tonemap_exposure = 0.96
	ui.trigger_flash(0.85)
	ui.trigger_hurt(1.0)
	ui.set_focus_lock(false)

func _update_jumpscare(delta: float) -> void:
	var fwd: Vector3 = jump_dir
	var cp: Vector3 = player.global_position
	var k: float = clampf(lose_timer / 0.32, 0.0, 1.0)
	var fd: float = lerpf(0.78, 0.42, k * k * (3.0 - 2.0 * k))
	var side: float = sin(lose_timer * 47.0) * 0.02 * k
	var gx: float = cp.x + fwd.x * fd + fwd.z * side
	var gz: float = cp.z + fwd.z * fd - fwd.x * side
	ghost.global_position = Vector3(gx, 0.0, gz)
	var ty: float = atan2(gx - cp.x, gz - cp.z)
	ghost.rotation.y = ty
	ghost.target_yaw = ty
	var eye: Vector3 = cp + Vector3(0.0, 1.62, 0.0)
	var look: Vector3 = Vector3(gx, 1.64 + sin(lose_timer * 23.0) * 0.025, gz) - eye
	var lyaw: float = atan2(-look.x, -look.z)
	var lpitch: float = atan2(look.y, Vector2(look.x, look.z).length())
	player.yaw = lyaw
	player.rotation.y = lyaw
	player.pitch = clampf(lpitch, -1.15, 1.15)
	player.head.rotation.x = player.pitch
	player.shake = 1.5
	if lose_timer > 0.15 and lose_timer < 0.4 and int(lose_timer * 30.0) % 6 == 0:
		ui.trigger_flash(0.45)

func _win_shift() -> void:
	if state != State.PLAYING:
		return
	state = State.WIN
	dawn_t = 0.0
	result_shown = false
	player.input_enabled = false
	player.force_lower()
	ghost.dawn_vanish()
	audio.play_sfx("chime", -1.0)
	audio.set_danger(0.0)
	ui.set_danger(0.0)
	ui.set_focus_lock(false)
	ui.show_toast("06:00。下班。", UIKit.COL_GOLD, 2.4)
	ui.set_objective("已到 06:00")

func _clock_text(sec: float) -> String:
	var total_min: int = int(floor(clampf(sec, 0.0, SHIFT_SECONDS)))
	return "%02d:%02d" % [int(total_min / 60), total_min % 60]

func _show_result(win: bool) -> void:
	result_shown = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var acc: float = 0.0
	if attempts > 0:
		acc = clampf(100.0 * float(photos) / float(attempts), 0.0, 100.0)
	var stats: Dictionary = {
		"time": "06:00" if win else _clock_text(elapsed),
		"photos": photos,
		"attempts": attempts,
		"accuracy": acc
	}
	ui.set_result(win, stats)

func _process(delta: float) -> void:
	et += delta
	if state == State.MENU:
		menu_t += delta
		var z: float = 11.4 + sin(menu_t * 0.07) * 2.6
		menu_cam.position = Vector3(0.35 + sin(menu_t * 0.11) * 0.35, 1.62 + sin(menu_t * 0.19) * 0.035, z)
		menu_cam.look_at(Vector3(sin(menu_t * 0.05) * 0.25, 1.42, -6.0), Vector3.UP)
		_update_lights(delta)
		return
	if state == State.INTRO:
		_update_lights(delta)
		_update_hud_sync(delta)
		intro_timer -= delta
		ui.set_focus_lock(false)
		if intro_timer <= 0.0:
			state = State.PLAYING
			player.input_enabled = true
			ui.show_toast("WASD 移动   Shift 奔跑   右键 / F 举起相机   左键 拍照", Color(0.80, 0.79, 0.74, 1.0), 3.2)
		return
	if state == State.PAUSED:
		return
	if state == State.PLAYING:
		elapsed += delta
		if elapsed >= SHIFT_SECONDS:
			elapsed = SHIFT_SECONDS
			_win_shift()
			_update_hud_sync(delta)
			_update_lights(delta)
			return
		if ghost.state == Ghost.State.HIDDEN:
			spawn_timer -= delta
			if spawn_timer <= 0.0:
				_spawn_ghost()
		_update_hud_sync(delta)
		_update_lights(delta)
		return
	if state == State.LOSE:
		lose_timer += delta
		if lose_timer < 1.18:
			_update_jumpscare(delta)
		_update_hud_sync(delta)
		_update_lights(delta)
		if lose_timer > 1.18 and not result_shown:
			ghost.dawn_vanish()
			_show_result(false)
		return
	if state == State.WIN:
		dawn_t = minf(1.0, dawn_t + delta * 0.55)
		_apply_dawn(dawn_t)
		_update_hud_sync(delta)
		_update_lights(delta)
		if dawn_t > 0.55 and not result_shown:
			_show_result(true)

func _update_hud_sync(delta: float) -> void:
	ui.set_cam_blend(player.cam_blend)
	ui.set_battery(player.battery, player.shoot_cooldown)
	ui.set_stamina(player.stamina, player.sprinting)
	var zf: float = player.zoom
	ui.set_focal(int(round(lerpf(35.0, 85.0, zf))), zf)
	var tsec: float = clampf(elapsed, 0.0, SHIFT_SECONDS)
	ui.set_clock(_clock_text(tsec), tsec / SHIFT_SECONDS)
	ui.set_photos(photos)
	var locked: bool = false
	if state == State.PLAYING and player.cam_blend > 0.82 and (ghost.state == Ghost.State.SPAWNING or ghost.state == Ghost.State.HUNTING):
		locked = ghost.can_focus(player.cam)
	ui.set_focus_lock(locked)
	var target_d: float = 0.0
	if state == State.PLAYING:
		var gs: int = ghost.state
		if gs == Ghost.State.HUNTING or gs == Ghost.State.SPAWNING or gs == Ghost.State.ATTACK:
			var gp: Vector3 = ghost.global_position
			var pp: Vector3 = player.global_position
			var dist: float = Vector2(gp.x - pp.x, gp.z - pp.z).length()
			target_d = clampf(1.0 - dist / 24.0, 0.0, 1.0)
			target_d = pow(target_d, 1.25)
			if gs == Ghost.State.SPAWNING:
				target_d *= 0.7
	elif state == State.LOSE:
		target_d = 1.0
	danger_s = lerpf(danger_s, target_d, clampf(delta * 3.6, 0.0, 1.0))
	ui.set_danger(danger_s)
	audio.set_danger(danger_s)
	if state == State.PLAYING:
		var obj: String = "坚持到 06:00"
		var gs2: int = ghost.state
		if player.cam_blend > 0.55 and (gs2 == Ghost.State.SPAWNING or gs2 == Ghost.State.HUNTING):
			obj = "左键拍照"
		ui.set_objective(obj)

func _update_lights(delta: float) -> void:
	var ghost_active: bool = state == State.PLAYING and (ghost.state == Ghost.State.HUNTING or ghost.state == Ghost.State.SPAWNING)
	var gp: Vector3 = ghost.global_position if ghost_active else Vector3.ZERO
	var dawn: float = dawn_t if state == State.WIN else (1.0 if result_shown and state == State.WIN else 0.0)
	for ld in lights:
		var l: OmniLight3D = ld["node"]
		var e: float = ld["base"]
		var f: float = ld["flicker"]
		var ph: float = ld["phase"]
		if f > 0.0:
			var s: float = sin(et * 29.0 + ph) * sin(et * 16.3 + ph * 1.7)
			var k: float = 1.0 + s * f * 0.38
			if sin(et * 6.7 + ph * 2.3) > 0.965:
				k *= 0.3
			e *= maxf(0.06, k)
		if ld["cue"] > 0.0:
			ld["cue"] = maxf(0.0, ld["cue"] - delta)
			var fl: float = absf(sin(et * 46.0 + ph * 2.0))
			var gate: float = 1.0 if fmod(et * 3.3 + ph, 2.0) < 1.25 else 0.35
			e *= maxf(0.05, (0.12 + 0.88 * fl) * gate)
			e += 0.16 * fl
		if ghost_active:
			var d: float = Vector2(gp.x - ld["pos"].x, gp.z - ld["pos"].z).length()
			if d < 5.5:
				var prox: float = clampf(1.0 - d / 5.5, 0.0, 1.0)
				e *= 1.0 - 0.62 * prox * (0.5 + 0.5 * sin(et * 41.0 + ph))
		if dawn > 0.0:
			l.light_color = (ld["color"] as Color).lerp(Color(1.0, 0.82, 0.62), dawn * 0.7)
			e = lerpf(e, maxf(e, float(ld["base"]) * 1.15), dawn)
		else:
			l.light_color = ld["color"]
		l.light_energy = e

func _apply_dawn(k: float) -> void:
	env.ambient_light_color = Color(0.36, 0.38, 0.34).lerp(Color(0.66, 0.52, 0.40), k)
	env.ambient_light_energy = lerpf(0.50, 0.85, k)
	env.fog_light_color = Color(0.050, 0.055, 0.044).lerp(Color(0.34, 0.25, 0.18), k)
	env.fog_density = lerpf(0.011, 0.005, k)
	env.tonemap_exposure = lerpf(1.22, 1.30, k)
	env.background_color = Color(0.004, 0.004, 0.004).lerp(Color(0.12, 0.085, 0.06), k)
	moon.light_color = Color(0.40, 0.47, 0.60).lerp(Color(0.95, 0.68, 0.45), k)
	moon.light_energy = lerpf(0.12, 0.42, k)
	for m in window_mats:
		m.albedo_color = Color(0.016, 0.024, 0.036).lerp(Color(0.62, 0.38, 0.22), k)
		m.emission = Color(0.03, 0.06, 0.10).lerp(Color(1.0, 0.52, 0.26), k)
		m.emission_energy_multiplier = lerpf(0.32, 2.4, k)

func _save_shot(shot_name: String) -> void:
	var dir: String = ProjectSettings.globalize_path("res://screenshots")
	DirAccess.make_dir_recursive_absolute(dir)
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png(dir.path_join(shot_name + ".png"))

func _debug_prepare_play(keep_ghost: bool) -> void:
	start_shift()
	state = State.PLAYING
	intro_timer = 0.0
	ui.intro_screen.visible = false
	elapsed = 97.0
	photos = 2
	attempts = 3
	spawn_timer = 9999.0
	ghost.reset_ghost()
	ui.intro_screen.visible = false
	ui.set_clock("01:37", 97.0 / SHIFT_SECONDS)
	ui.set_photos(2)
	if keep_ghost:
		pass

func _run_debug() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if debug_mode == "selftest":
		_selftest()
		return
	if debug_mode == "trailer":
		_run_trailer()
		return
	if debug_mode == "menu":
		await get_tree().create_timer(1.2).timeout
		await _save_shot("menu")
		get_tree().quit()
		return
	if debug_mode == "howto":
		ui.show_howto()
		await get_tree().create_timer(0.3).timeout
		await _save_shot("howto")
		get_tree().quit()
		return
	if debug_mode == "play":
		_debug_prepare_play(false)
		player.reset_state(Vector3(0.0, 0.05, 8.0), 0.0)
		player.cam.current = true
		player.input_enabled = true
		await get_tree().create_timer(0.8).timeout
		await _save_shot("play")
		get_tree().quit()
		return
	if debug_mode == "cam" or debug_mode == "ghost":
		_debug_prepare_play(true)
		if debug_mode == "cam":
			player.reset_state(Vector3(0.0, 0.05, 4.5), 0.0)
			ghost.global_position = Vector3(0.15, 0.0, -1.5)
		else:
			player.reset_state(Vector3(-0.9, 0.05, -15.1), PI * 0.5)
			ghost.global_position = Vector3(-8.0, 0.0, -15.55)
		ghost.state = Ghost.State.HUNTING
		ghost.state_t = 1.0
		ghost.t = 0.0
		ghost.model.scale = Vector3.ONE
		ghost.model.position = Vector3.ZERO
		ghost.model.rotation = Vector3.ZERO
		ghost.repath_t = 0.0
		ghost.path = PackedVector3Array()
		ghost.target_yaw = 0.0
		player.cam.current = true
		player.input_enabled = true
		player.cam_toggle = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		await get_tree().create_timer(0.82).timeout
		await _save_shot(debug_mode)
		get_tree().quit()
		return
	if debug_mode == "hub" or debug_mode == "wingb" or debug_mode == "wingc":
		_debug_prepare_play(false)
		if debug_mode == "hub":
			player.reset_state(Vector3(15.0, 0.05, -19.9), -PI * 0.5)
		elif debug_mode == "wingb":
			player.reset_state(Vector3(20.0, 0.05, -11.0), PI)
		else:
			player.reset_state(Vector3(19.6, 0.05, 22.2), PI * 0.5)
		player.cam.current = true
		player.input_enabled = true
		await get_tree().create_timer(0.8).timeout
		await _save_shot(debug_mode)
		get_tree().quit()
		return
	if debug_mode == "jump":
		_debug_prepare_play(true)
		player.reset_state(Vector3(0.0, 0.05, 6.0), 0.0)
		player.input_enabled = true
		ghost.global_position = Vector3(0.0, 0.0, 4.0)
		ghost.state = Ghost.State.HUNTING
		ghost.state_t = 1.0
		ghost.t = 0.0
		ghost.model.scale = Vector3.ONE
		ghost.model.position = Vector3.ZERO
		ghost.model.rotation = Vector3.ZERO
		ghost.speed = 4.0
		ghost.repath_t = 0.0
		player.cam.current = true
		await get_tree().create_timer(0.9).timeout
		await _save_shot("jump")
		get_tree().quit()
		return
	if debug_mode == "win" or debug_mode == "lose":
		_debug_prepare_play(false)
		player.reset_state(Vector3(0.0, 0.05, 8.0), 0.0)
		player.cam.current = true
		player.input_enabled = false
		if debug_mode == "win":
			elapsed = SHIFT_SECONDS
			state = State.WIN
			dawn_t = 0.8
			_apply_dawn(dawn_t)
			_show_result(true)
		else:
			elapsed = 133.0
			state = State.LOSE
			_show_result(false)
		ui.intro_screen.visible = false
		await get_tree().create_timer(0.5).timeout
		await _save_shot(debug_mode)
		get_tree().quit()
		return
	get_tree().quit()

func _selftest() -> void:
	var ok: bool = true
	var probes: Array = [Vector3(9.0, 0.0, -20.0), Vector3(20.0, 0.0, -18.0), Vector3(28.4, 0.0, -19.0), Vector3(20.0, 0.0, 2.0), Vector3(20.0, 0.0, 22.2), Vector3(6.0, 0.0, 22.2)]
	for pr in probes:
		var pp: PackedVector3Array = MapData.find_path(grid, START_POS, pr)
		if pp.size() < 2:
			ok = false
			print("PROBEFAIL ", pr)
	for w in MapData.wards():
		var sp: Vector3 = MapData.ward_spawn_pt(w)
		var p1: PackedVector3Array = MapData.find_path(grid, START_POS, sp)
		var p2: PackedVector3Array = MapData.find_path(grid, sp, START_POS)
		if p1.size() < 2 or p2.size() < 2:
			ok = false
			print("PATHFAIL ", w["num"], " ", sp)
	print("SELFTEST_PATHS ", ok)
	print("LIGHTS ", lights.size(), " WINDOW_MATS ", window_mats.size(), " CHILDREN ", get_child_count())
	get_tree().quit()

func _trailer_place(p: Vector3, yaw_v: float, pitch_v: float = 0.0) -> void:
	Input.action_release("move_forward")
	Input.action_release("sprint")
	player.global_position = Vector3(p.x, 0.05, p.z)
	player.velocity = Vector3.ZERO
	player.yaw = yaw_v
	player.pitch = pitch_v
	player.rotation.y = yaw_v
	player.head.rotation.x = pitch_v
	player.cam_toggle = false
	player.cam_hold = false
	player.battery = 100.0
	player.stamina = 100.0
	player.zoom = 0.0
	player.zoom_target = 0.0
	player.shoot_cooldown = 0.0
	player.shake = 0.0
	player.flash_t = 0.0
	spawn_timer = 99999.0
	ghost.reset_ghost()
	ui.hide_result()

func _trailer_aim(yaw_v: float, pitch_v: float) -> void:
	player.yaw = yaw_v
	player.pitch = pitch_v
	player.rotation.y = yaw_v
	player.head.rotation.x = pitch_v

func _trailer_run(sec: float, fn: Callable) -> void:
	var fr: int = int(round(sec * 30.0))
	for i in fr:
		fn.call(float(i) / 30.0)
		await get_tree().process_frame

func _run_trailer() -> void:
	await get_tree().process_frame
	start_shift()
	state = State.PLAYING
	intro_timer = 0.0
	ui.intro_screen.visible = false
	player.input_enabled = true
	player.cam.current = true
	menu_cam.current = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await get_tree().process_frame

	photos = 0
	attempts = 0
	elapsed = 38.0
	_trailer_place(Vector3(0.15, 0, 13.6), 0.0)
	Input.action_press("move_forward")
	await _trailer_run(5.6, func(tt: float) -> void:
		_trailer_aim(0.075 * sin(tt * 0.55) + 0.045 * sin(tt * 1.45 + 0.8), 0.02 * sin(tt * 0.9))
	)

	elapsed = 118.0
	_trailer_place(Vector3(5.2, 0, -20.7), -PI * 0.5)
	Input.action_press("move_forward")
	await _trailer_run(2.9, func(tt: float) -> void:
		_trailer_aim(-PI * 0.5, 0.015 * sin(tt * 1.7))
	)
	Input.action_release("move_forward")
	await _trailer_run(1.5, func(tt: float) -> void:
		var k: float = smoothstep(0.0, 1.0, tt / 1.5)
		_trailer_aim(lerpf(-PI * 0.5, -2.05, k), lerpf(0.0, 0.03, k))
	)
	await _trailer_run(1.0, func(tt: float) -> void:
		_trailer_aim(-2.05 + 0.02 * sin(tt * 1.8), 0.03 + 0.01 * sin(tt * 1.2))
	)

	elapsed = 146.0
	_trailer_place(Vector3(19.8, 0, -13.1), 0.02)
	ghost.spawn(Vector3(20.6, 0, -19.2), 1.15, 0.0)
	var fired: Array = [false, false]
	var raised3: bool = false
	await _trailer_run(6.6, func(tt: float) -> void:
		_trailer_aim(0.02 + 0.012 * sin(tt * 1.3), 0.0)
		if tt >= 1.6 and not raised3:
			raised3 = true
			player.cam_toggle = true
		if tt >= 2.3:
			player.zoom_target = 0.125
		if tt >= 3.85 and not fired[0]:
			fired[0] = true
			player.try_shoot()
		if tt >= 4.9:
			player.cam_toggle = false
	)

	elapsed = 211.0
	photos = 1
	attempts = 1
	_trailer_place(Vector3(20.0, 0, -2.4), PI)
	ghost.spawn(Vector3(20.0, 0, -10.2), 3.2, PI)
	Input.action_press("move_forward")
	await _trailer_run(1.4, func(tt: float) -> void:
		_trailer_aim(PI + 0.03 * sin(tt * 2.0), 0.012 * sin(tt * 3.0))
	)
	Input.action_release("move_forward")
	await _trailer_run(0.55, func(tt: float) -> void:
		var k: float = clampf(tt / 0.5, 0.0, 1.0)
		var kk: float = k * k * (3.0 - 2.0 * k)
		_trailer_aim(lerpf(PI, 0.0, kk), 0.0)
	)
	var raised4: bool = false
	await _trailer_run(4.45, func(tt: float) -> void:
		_trailer_aim(0.02 * sin(tt * 1.1), 0.0)
		if tt >= 0.05 and not raised4:
			raised4 = true
			player.cam_toggle = true
		if tt >= 1.9 and not fired[1]:
			fired[1] = true
			player.try_shoot()
		if tt >= 2.35:
			player.cam_toggle = false
		if tt >= 2.55:
			Input.action_press("move_forward")
	)
	Input.action_release("move_forward")

	elapsed = 305.0
	photos = 2
	attempts = 2
	_trailer_place(Vector3(20.8, 0, 22.15), PI * 0.5)
	Input.action_press("move_forward")
	await _trailer_run(3.4, func(tt: float) -> void:
		_trailer_aim(PI * 0.5 + 0.03 * sin(tt * 0.9), 0.015 * sin(tt * 1.4))
	)
	Input.action_release("move_forward")
	await _trailer_run(1.2, func(tt: float) -> void:
		var k: float = smoothstep(0.0, 1.0, tt / 1.2)
		_trailer_aim(lerpf(PI * 0.5, PI * 0.5 - 0.32, k), 0.0)
	)

	elapsed = 318.0
	photos = 2
	attempts = 2
	_trailer_place(Vector3(20.0, 0, 6.0), PI)
	ghost.spawn(Vector3(20.0, 0, 2.6), 4.2, PI)
	await _trailer_run(3.95, func(tt: float) -> void:
		if state == State.PLAYING:
			_trailer_aim(PI + 0.04 * sin(tt * 2.3), 0.015 * sin(tt * 3.1))
			if tt > 0.85:
				player.shake = 0.55
	)

	_trailer_reset_play()
	await get_tree().process_frame
	elapsed = 357.2
	photos = 2
	attempts = 2
	_trailer_place(Vector3(14.5, 0, -20.9), -PI * 0.5)
	await _trailer_run(6.6, func(tt: float) -> void:
		if state == State.PLAYING:
			_trailer_aim(-PI * 0.5 + 0.025 * sin(tt * 0.7), 0.015 * sin(tt * 0.9))
	)
	get_tree().quit()

func _trailer_reset_play() -> void:
	start_shift()
	state = State.PLAYING
	intro_timer = 0.0
	ui.intro_screen.visible = false
	ui.hide_result()
	player.input_enabled = true
	player.cam.current = true
	menu_cam.current = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ghost.reset_ghost()
	ghost.set_paused(false)
	audio.set_paused(false)
	audio.set_danger(0.0)
