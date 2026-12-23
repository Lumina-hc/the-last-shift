class_name Ghost
extends Node3D

enum State { HIDDEN, SPAWNING, HUNTING, CAPTURED, ATTACK }

const GHOST_SCENE := preload("res://assets/models/ghost.glb")

var main
var model: Node3D
var arm_l: Node3D
var arm_r: Node3D
var head_node: Node3D
var state: int = State.HIDDEN
var state_t: float = 0.0
var path: PackedVector3Array = PackedVector3Array()
var path_i: int = 0
var repath_t: float = 0.0
var speed: float = 2.55
var room_side: int = 0
var room_idx: int = 0
var t: float = 0.0
var step_timer: float = 0.0
var capture_start_y: float = 0.0
var target_yaw: float = 0.0
var cold_light: OmniLight3D
var whisper: AudioStreamPlayer3D
var step_player: AudioStreamPlayer3D
var spawn_player: AudioStreamPlayer3D
var scream_player: AudioStreamPlayer3D
var capture_player: AudioStreamPlayer3D
var burst: CPUParticles3D
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	rng.randomize()
	model = GHOST_SCENE.instantiate()
	add_child(model)
	_apply_emission()
	arm_l = model.find_child("ArmL", true, false)
	arm_r = model.find_child("ArmR", true, false)
	head_node = model.find_child("Head", true, false)
	cold_light = OmniLight3D.new()
	cold_light.position = Vector3(0, 1.15, 0)
	cold_light.light_color = Color(0.62, 0.74, 0.72)
	cold_light.light_energy = 0.0
	cold_light.omni_range = 6.0
	cold_light.omni_attenuation = 1.2
	cold_light.shadow_enabled = false
	add_child(cold_light)
	whisper = _make_3d("whisper", 3.2, 28.0, -60.0, true)
	whisper.position = Vector3(0, 1.35, 0)
	whisper.pitch_scale = 0.82
	whisper.play()
	step_player = _make_3d("step_1", 3.5, 22.0, -3.0, false)
	step_player.position = Vector3(0, 0.4, 0)
	spawn_player = _make_3d("whoosh", 4.0, 26.0, -1.0, false)
	spawn_player.position = Vector3(0, 1.0, 0)
	scream_player = _make_3d("scream", 5.0, 30.0, 0.0, false)
	scream_player.position = Vector3(0, 1.3, 0)
	capture_player = _make_3d("capture", 4.0, 28.0, 0.0, false)
	capture_player.position = Vector3(0, 1.2, 0)
	burst = CPUParticles3D.new()
	burst.emitting = false
	burst.one_shot = true
	burst.amount = 46
	burst.lifetime = 1.25
	burst.explosiveness = 0.94
	burst.direction = Vector3(0, 1, 0)
	burst.spread = 180.0
	burst.gravity = Vector3(0, -0.45, 0)
	burst.initial_velocity_min = 0.5
	burst.initial_velocity_max = 2.8
	burst.scale_amount_min = 0.06
	burst.scale_amount_max = 0.2
	burst.color = Color(0.78, 0.84, 0.70, 0.9)
	burst.local_coords = false
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 4
	sm.rings = 2
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color(0.80, 0.86, 0.72, 0.85)
	pm.emission_enabled = true
	pm.emission = Color(0.64, 0.76, 0.58)
	pm.emission_energy_multiplier = 1.9
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.material = pm
	burst.mesh = sm
	add_child(burst)
	reset_ghost()

func _apply_emission() -> void:
	var glow := {
		"skin_pale": [Color(0.50, 0.68, 0.64), 0.5],
		"skin_dark": [Color(0.36, 0.52, 0.48), 0.36],
		"gown": [Color(0.34, 0.46, 0.40), 0.24],
		"gown_dark": [Color(0.24, 0.32, 0.28), 0.18],
		"organ": [Color(0.52, 0.09, 0.08), 0.34],
		"organ_dark": [Color(0.36, 0.05, 0.05), 0.3],
		"tube": [Color(0.46, 0.08, 0.06), 0.32],
		"mouth": [Color(0.30, 0.02, 0.02), 0.4],
		"stain": [Color(0.30, 0.03, 0.03), 0.32],
		"blood_fresh": [Color(0.55, 0.03, 0.03), 0.5],
		"blood_dried": [Color(0.36, 0.03, 0.03), 0.38],
		"eyeball_white": [Color(0.82, 0.90, 0.78), 1.0],
		"eyeball_iris": [Color(0.88, 0.16, 0.10), 1.5],
		"teeth": [Color(0.80, 0.78, 0.58), 0.75],
		"hair": [Color(0.06, 0.09, 0.10), 0.05]
	}
	var stack: Array[Node] = [model]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and n.mesh != null:
			for i in n.mesh.get_surface_count():
				var m: Material = n.mesh.surface_get_material(i)
				if m is BaseMaterial3D and glow.has(m.resource_name):
					var bm: BaseMaterial3D = m
					var spec: Array = glow[m.resource_name]
					bm.emission_enabled = true
					bm.emission = spec[0]
					bm.emission_energy_multiplier = float(spec[1]) * 0.62
					n.set_surface_override_material(i, bm)

func _make_3d(stream_key: String, unit: float, max_dist: float, vol: float, looped: bool) -> AudioStreamPlayer3D:
	var pl := AudioStreamPlayer3D.new()
	if main != null and main.audio != null:
		pl.stream = main.audio.looped_stream(stream_key) if looped else main.audio.raw_stream(stream_key)
	pl.unit_size = unit
	pl.max_distance = max_dist
	pl.volume_db = vol
	pl.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	pl.panning_strength = 1.0
	add_child(pl)
	return pl

func reset_ghost() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	state = State.HIDDEN
	state_t = 0.0
	t = 0.0
	path = PackedVector3Array()
	path_i = 0
	repath_t = 0.0
	visible = false
	global_position = Vector3(0, -12, 0)
	rotation = Vector3.ZERO
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE
	if cold_light != null:
		cold_light.light_energy = 0.0
		cold_light.visible = false
	if whisper != null:
		whisper.volume_db = -60.0
		whisper.stream_paused = false
		step_player.stream_paused = false
		spawn_player.stream_paused = false
		scream_player.stream_paused = false
		capture_player.stream_paused = false
	if arm_l != null:
		arm_l.rotation = Vector3.ZERO
		arm_r.rotation = Vector3.ZERO
		head_node.rotation = Vector3.ZERO
	if burst != null:
		burst.emitting = false

func set_paused(p: bool) -> void:
	process_mode = Node.PROCESS_MODE_DISABLED if p else Node.PROCESS_MODE_INHERIT
	if whisper != null:
		whisper.stream_paused = p
		step_player.stream_paused = p
		spawn_player.stream_paused = p
		scream_player.stream_paused = p
		capture_player.stream_paused = p

func spawn(sp_pos: Vector3, spd: float, yaw: float) -> void:
	if state != State.HIDDEN:
		return
	process_mode = Node.PROCESS_MODE_INHERIT
	speed = spd
	global_position = sp_pos
	rotation = Vector3.ZERO
	target_yaw = yaw
	state = State.SPAWNING
	state_t = 0.0
	t = 0.0
	path = PackedVector3Array()
	path_i = 0
	repath_t = 0.0
	step_timer = 0.6
	model.position = Vector3(0, -0.85, 0)
	model.rotation = Vector3.ZERO
	model.scale = Vector3(0.45, 0.06, 0.45)
	visible = false
	cold_light.visible = false
	cold_light.light_energy = 0.0
	burst.emitting = false
	if spawn_player.stream == null and main != null and main.audio != null:
		spawn_player.stream = main.audio.raw_stream("whoosh")
	spawn_player.volume_db = -1.0
	spawn_player.play()
	if whisper.stream == null and main != null and main.audio != null:
		whisper.stream = main.audio.looped_stream("whisper")
		whisper.play()
	whisper.volume_db = -18.0

func _process(delta: float) -> void:
	if main == null or main.player == null:
		visible = false
		return
	t += delta
	if state == State.HIDDEN:
		visible = false
		cold_light.visible = false
		whisper.volume_db = -60.0
		return
	if state == State.CAPTURED:
		_update_capture(delta)
		return
	if state == State.ATTACK:
		_update_visibility()
		_pose_attack(delta)
		return
	var playing: bool = main.state == main.State.PLAYING
	_update_visibility()
	if not playing:
		return
	var cam_vis: bool = main.player.cam_blend > 0.55
	cold_light.visible = cam_vis
	cold_light.light_energy = (1.25 + 0.18 * sin(t * 7.0)) if cam_vis else 0.0
	whisper.volume_db = lerpf(whisper.volume_db, -9.0 if cam_vis else -24.0, clampf(delta * 3.0, 0.0, 1.0))
	if state == State.SPAWNING:
		state_t += delta
		var k: float = clampf(state_t / 0.95, 0.0, 1.0)
		var e: float = k * k * (3.0 - 2.0 * k)
		model.scale = Vector3(lerpf(0.45, 1.0, e), lerpf(0.06, 1.0, e), lerpf(0.45, 1.0, e))
		model.position = Vector3(0, lerpf(-0.85, 0.06 + sin(t * 2.3) * 0.04, e), 0)
		model.rotation.z = sin(t * 1.6) * 0.04
		model.rotation.x = lerpf(0.0, 0.08, e)
		_pose(lerpf(0.5, 0.2, e), 0.34, 0.0, 0.06)
		if state_t >= 0.95:
			state = State.HUNTING
			state_t = 0.0
			repath_t = 0.0
			model.scale = Vector3.ONE
	elif state == State.HUNTING:
		state_t += delta
		_hunt(delta)

func _update_visibility() -> void:
	var p = main.player
	var allowed: bool = main.state == main.State.PLAYING or main.state == main.State.LOSE
	if state == State.ATTACK:
		visible = allowed
	else:
		visible = allowed and p.cam_blend > 0.55

func _pose(arm: float, head_tilt: float, lean: float, spread: float) -> void:
	if arm_l != null:
		arm_l.rotation = Vector3(arm + sin(t * 3.1) * 0.07 + sin(t * 7.3) * 0.035, 0.0, -spread - 0.03 * sin(t * 2.0))
		arm_r.rotation = Vector3(arm * 0.94 + sin(t * 2.8 + 0.8) * 0.07 + sin(t * 6.7) * 0.035, 0.0, spread + 0.03 * sin(t * 2.0 + 0.6))
	if head_node != null:
		head_node.rotation = Vector3(lean, sin(t * 1.3) * 0.12, head_tilt + sin(t * 1.1) * 0.06)

func _hunt(delta: float) -> void:
	var p = main.player
	var target: Vector3 = p.global_position
	var dist: float = Vector2(target.x - global_position.x, target.z - global_position.z).length()
	if dist < 1.12:
		_start_attack()
		return
	repath_t -= delta
	if repath_t <= 0.0 or path.size() == 0 or path_i >= path.size():
		path = MapData.find_path(main.grid, global_position, target)
		path_i = 0
		repath_t = 0.26
	var move_dir := Vector3.ZERO
	var step: float = speed * delta
	var guard: int = 0
	while step > 0.0001 and path_i < path.size() and guard < 8:
		guard += 1
		var tp: Vector3 = path[path_i]
		var dv := Vector3(tp.x - global_position.x, 0.0, tp.z - global_position.z)
		var dl: float = dv.length()
		if dl <= step:
			global_position.x = tp.x
			global_position.z = tp.z
			step -= dl
			path_i += 1
			if dl > 0.001:
				move_dir = dv / dl
		else:
			move_dir = dv / dl
			global_position.x += move_dir.x * step
			global_position.z += move_dir.z * step
			step = 0.0
	if move_dir.length() < 0.01 and dist > 0.9:
		var dv2 := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
		if dv2.length() > 0.01:
			move_dir = dv2.normalized()
			global_position.x += move_dir.x * speed * delta
			global_position.z += move_dir.z * speed * delta
	if move_dir.length() > 0.01:
		target_yaw = atan2(-move_dir.x, -move_dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 9.0, 0.0, 1.0))
	model.position = Vector3(0, 0.06 + sin(t * 2.3) * 0.04, 0)
	var jerk: float = 0.10 * sin(t * 27.0) if sin(t * 6.3) > 0.88 else 0.0
	model.rotation.z = sin(t * 1.6) * 0.045 + jerk
	model.rotation.x = 0.15 + sin(t * 2.3) * 0.03
	var reach: float = 1.02 + 0.07 * sin(t * 3.1) + 0.12 * clampf(1.0 - dist / 6.0, 0.0, 1.0)
	var spread: float = 0.16 + 0.09 * clampf(1.0 - dist / 5.0, 0.0, 1.0)
	_pose(reach, 0.14 + 0.24 * clampf(dist / 12.0, 0.0, 1.0), -0.08, spread)
	step_timer -= delta
	if step_timer <= 0.0:
		step_timer = clampf(0.62 - speed * 0.065, 0.3, 0.52)
		if main.audio != null:
			step_player.stream = main.audio.raw_stream("step_%d" % rng.randi_range(1, 4))
		step_player.pitch_scale = rng.randf_range(0.66, 0.8)
		step_player.volume_db = -3.0
		step_player.play()

func _start_attack() -> void:
	state = State.ATTACK
	state_t = 0.0
	var p = main.player
	var dv := Vector3(p.global_position.x - global_position.x, 0.0, p.global_position.z - global_position.z)
	if dv.length() > 0.01:
		target_yaw = atan2(-dv.x, -dv.z)
	if main.audio != null:
		scream_player.stream = main.audio.raw_stream("scream")
	scream_player.volume_db = 0.0
	scream_player.pitch_scale = 1.0
	scream_player.play()
	if main != null:
		main.on_player_caught()

func _pose_attack(delta: float) -> void:
	state_t += delta
	var p = main.player
	if p != null:
		var dv := Vector3(p.global_position.x - global_position.x, 0.0, p.global_position.z - global_position.z)
		if dv.length() > 1.3:
			global_position.x += dv.normalized().x * 1.6 * delta
			global_position.z += dv.normalized().z * 1.6 * delta
		if dv.length() > 0.01:
			target_yaw = atan2(-dv.x, -dv.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 12.0, 0.0, 1.0))
	_update_visibility()
	if visible:
		cold_light.visible = true
		cold_light.light_energy = 3.1 + 1.1 * sin(t * 31.0)
		model.position = Vector3(0, 0.12 + sin(t * 34.0) * 0.025, 0)
		model.rotation.z = sin(t * 26.0) * 0.09
		model.rotation.x = 0.16
		_pose(1.52 + sin(t * 19.0) * 0.14, 0.26 + sin(t * 11.0) * 0.2, 0.0, 0.24)

func _in_shot(cam: Camera3D, max_range: float, margin: float) -> bool:
	var fwd: Vector3 = -cam.global_transform.basis.z
	var origin: Vector3 = cam.global_position
	var pts: Array[Vector3] = [
		global_position + Vector3(0, 1.15, 0),
		global_position + Vector3(0, 1.55, 0),
		global_position + Vector3(-0.28, 1.05, 0),
		global_position + Vector3(0.28, 1.05, 0),
		global_position + Vector3(0, 0.65, 0)
	]
	var cone: float = cos(deg_to_rad(cam.fov * 0.5 * margin))
	for pt in pts:
		var to_pt: Vector3 = pt - origin
		var dist: float = to_pt.length()
		if dist > max_range or dist < 0.05:
			continue
		if fwd.dot(to_pt / dist) < cone:
			continue
		if _line_clear(origin, pt):
			return true
	return false

func _line_clear(from: Vector3, to: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return true
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.collide_with_bodies = true
	q.collide_with_areas = false
	var hit: Dictionary = space.intersect_ray(q)
	return hit.is_empty()

func can_focus(cam: Camera3D) -> bool:
	if state != State.SPAWNING and state != State.HUNTING:
		return false
	return _in_shot(cam, 20.0, 0.86)

func try_capture(cam: Camera3D, max_range: float, margin: float = 0.92) -> bool:
	if state != State.SPAWNING and state != State.HUNTING:
		return false
	if not _in_shot(cam, max_range, margin):
		return false
	state = State.CAPTURED
	state_t = 0.0
	capture_start_y = model.position.y
	burst.global_position = global_position + Vector3(0, 1.0, 0)
	burst.restart()
	burst.emitting = true
	if main.audio != null:
		capture_player.stream = main.audio.raw_stream("capture")
	capture_player.volume_db = 0.0
	capture_player.play()
	whisper.volume_db = -50.0
	cold_light.visible = true
	cold_light.light_energy = 2.2
	visible = true
	if main != null:
		main.on_ghost_captured()
	return true

func _update_capture(delta: float) -> void:
	state_t += delta
	var k: float = clampf(state_t / 0.62, 0.0, 1.0)
	model.position.y = lerpf(capture_start_y, 1.5, k * k)
	model.scale = Vector3(lerpf(1.0, 0.42, k), lerpf(1.0, 1.2, k), lerpf(1.0, 0.42, k))
	model.rotation.y += delta * 4.0
	if arm_l != null:
		arm_l.rotation.x = lerpf(arm_l.rotation.x, 2.2, clampf(delta * 12.0, 0.0, 1.0))
		arm_r.rotation.x = lerpf(arm_r.rotation.x, 2.2, clampf(delta * 12.0, 0.0, 1.0))
	cold_light.visible = true
	cold_light.light_energy = (1.0 - k) * 2.4
	visible = main.player.cam_blend > 0.55 and main.state == main.State.PLAYING
	if k >= 1.0:
		state = State.HIDDEN
		visible = false
		cold_light.visible = false
		model.scale = Vector3.ONE
		model.position = Vector3.ZERO
		model.rotation = Vector3.ZERO
		global_position = Vector3(0, -12, 0)
		whisper.volume_db = -60.0

func dawn_vanish() -> void:
	if state == State.HIDDEN:
		return
	burst.global_position = global_position + Vector3(0, 1.0, 0)
	burst.restart()
	burst.emitting = true
	state = State.HIDDEN
	visible = false
	cold_light.visible = false
	whisper.volume_db = -60.0