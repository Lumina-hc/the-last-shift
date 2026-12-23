class_name Player
extends CharacterBody3D

const DSLR_SCENE := preload("res://assets/models/dslr.glb")
const WALK_SPEED := 3.75
const SPRINT_SPEED := 5.45
const CAMERA_SPEED := 1.95
const SHOT_COST := 22.0
const SHOT_COOLDOWN := 0.9
const EYE_HEIGHT := 1.62
const START_POS := Vector3(0.2, 0.05, 21.6)

var main
var head: Node3D
var cam: Camera3D
var viewmodel: Node3D
var flash_light: SpotLight3D

var input_enabled: bool = false
var mouse_sens: float = 1.0
var yaw: float = 0.0
var pitch: float = 0.0
var cam_toggle: bool = false
var cam_hold: bool = false
var cam_blend: float = 0.0
var zoom: float = 0.0
var zoom_target: float = 0.0
var battery: float = 100.0
var stamina: float = 100.0
var sprint_lock: bool = false
var sprinting: bool = false
var shoot_cooldown: float = 0.0
var flash_t: float = 0.0
var flash_energy: float = 0.0
var shake: float = 0.0
var bob_time: float = 0.0
var bob_amt: float = 0.0
var step_accum: float = 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(46.0)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.72
	cs.shape = cap
	cs.position = Vector3(0, 0.86, 0)
	add_child(cs)
	head = Node3D.new()
	head.position = Vector3(0, EYE_HEIGHT, 0)
	add_child(head)
	cam = Camera3D.new()
	cam.fov = 72.0
	cam.near = 0.045
	cam.far = 90.0
	cam.current = false
	head.add_child(cam)
	viewmodel = Node3D.new()
	cam.add_child(viewmodel)
	var dslr: Node3D = DSLR_SCENE.instantiate()
	viewmodel.add_child(dslr)
	viewmodel.position = Vector3(0.33, -0.30, -0.62)
	viewmodel.rotation = Vector3(-0.20, -0.42, 0.10)
	viewmodel.scale = Vector3(0.75, 0.75, 0.75)
	flash_light = SpotLight3D.new()
	flash_light.position = Vector3(0.0, 0.04, -0.08)
	flash_light.light_color = Color(1.0, 0.96, 0.88)
	flash_light.spot_range = 24.0
	flash_light.spot_angle = 62.0
	flash_light.spot_angle_attenuation = 0.7
	flash_light.spot_attenuation = 0.85
	flash_light.shadow_enabled = false
	flash_light.light_energy = 0.0
	flash_light.visible = false
	cam.add_child(flash_light)
	rng.randomize()

func _input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		var s: float = 0.00205 * mouse_sens
		yaw -= mm.relative.x * s
		pitch = clampf(pitch - mm.relative.y * s, -1.32, 1.32)
		rotation.y = yaw
		head.rotation.x = pitch

func reset_state(pos: Vector3 = START_POS, yaw_rad: float = 0.0) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	yaw = yaw_rad
	pitch = 0.0
	rotation.y = yaw
	head.rotation.x = 0.0
	cam_toggle = false
	cam_hold = false
	cam_blend = 0.0
	zoom = 0.0
	zoom_target = 0.0
	battery = 100.0
	stamina = 100.0
	sprint_lock = false
	sprinting = false
	shoot_cooldown = 0.0
	flash_t = 0.0
	flash_energy = 0.0
	shake = 0.0
	bob_time = 0.0
	bob_amt = 0.0
	step_accum = 0.0
	input_enabled = false
	cam.fov = 72.0
	cam.current = true
	flash_light.visible = false
	flash_light.light_energy = 0.0
	_update_view(0.016)

func force_lower() -> void:
	cam_toggle = false
	cam_hold = false

func set_sensitivity(v: float) -> void:
	mouse_sens = clampf(v, 0.2, 3.0)

func is_camera_raised() -> bool:
	return cam_blend > 0.62

func get_zoom() -> float:
	return zoom

func cam_basis() -> Basis:
	return cam.global_transform.basis

func _physics_process(delta: float) -> void:
	if shoot_cooldown > 0.0:
		shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	if input_enabled:
		if Input.is_action_just_pressed("camera_toggle"):
			cam_toggle = not cam_toggle
			if main != null and main.audio != null:
				main.audio.play_sfx("dry", -22.0, 1.25)
		cam_hold = Input.is_action_pressed("camera_raise")
		if cam_blend > 0.35:
			if Input.is_action_just_pressed("zoom_in"):
				zoom_target = clampf(zoom_target + 0.125, 0.0, 1.0)
				if main != null and main.audio != null:
					main.audio.play_sfx("dry", -24.0, 1.6)
			if Input.is_action_just_pressed("zoom_out"):
				zoom_target = clampf(zoom_target - 0.125, 0.0, 1.0)
				if main != null and main.audio != null:
					main.audio.play_sfx("dry", -24.0, 1.4)
			if Input.is_action_just_pressed("shoot"):
				try_shoot()
	else:
		cam_hold = false
	var want_cam: bool = input_enabled and (cam_hold or cam_toggle)
	var target_blend: float = 1.0 if want_cam else 0.0
	cam_blend = move_toward(cam_blend, target_blend, delta * 5.2)
	zoom = lerpf(zoom, zoom_target, clampf(delta * 8.0, 0.0, 1.0))
	var recharge: float = 16.0 if cam_blend < 0.35 else 4.5
	battery = minf(100.0, battery + recharge * delta)

	var iv := Vector2.ZERO
	if input_enabled:
		iv = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3.ZERO
	if iv.length() > 0.01:
		dir = global_transform.basis * Vector3(iv.x, 0.0, iv.y)
		dir.y = 0.0
		dir = dir.normalized()
	var cam_up: bool = cam_blend > 0.45 or want_cam
	sprinting = false
	if input_enabled and not cam_up and Input.is_action_pressed("sprint") and not sprint_lock and dir.length() > 0.1:
		sprinting = true
	if sprinting:
		stamina = maxf(0.0, stamina - 21.0 * delta)
		if stamina <= 0.5:
			sprint_lock = true
			sprinting = false
	else:
		var regen: float = 9.0 if cam_up else 16.0
		stamina = minf(100.0, stamina + regen * delta)
	if sprint_lock and stamina >= 28.0:
		sprint_lock = false
	var speed: float = WALK_SPEED
	if cam_up:
		speed = CAMERA_SPEED
	elif sprinting:
		speed = SPRINT_SPEED
	var desired: Vector3 = dir * speed
	var accel: float = 20.0 if cam_up else 26.0
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	hv = hv.move_toward(desired, accel * delta)
	velocity.x = hv.x
	velocity.z = hv.z
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= 24.0 * delta
	move_and_slide()
	if global_position.y < -4.0:
		global_position = START_POS
		velocity = Vector3.ZERO

func try_shoot() -> void:
	if not input_enabled or shoot_cooldown > 0.0:
		return
	if cam_blend < 0.62:
		return
	if battery < SHOT_COST:
		shoot_cooldown = 0.25
		if main != null:
			main.audio.play_sfx("dry", -2.0)
			main.ui.show_toast("电量不足。", UIKit.COL_WARN, 1.2)
		return
	battery -= SHOT_COST
	shoot_cooldown = SHOT_COOLDOWN
	flash_t = 0.2
	flash_energy = 13.0
	shake = 0.45
	if main != null:
		main.audio.play_sfx("shutter", -1.0, rng.randf_range(0.97, 1.03))
		main.audio.play_sfx("flash_whine", -7.0)
		main.ui.trigger_flash(0.94)
		main.on_player_shoot()

func _process(delta: float) -> void:
	_update_view(delta)

func _update_view(delta: float) -> void:
	var hspeed: float = Vector2(velocity.x, velocity.z).length()
	var moving: bool = hspeed > 0.6 and is_on_floor()
	if input_enabled and moving:
		bob_time += delta * hspeed * 1.7
		step_accum += hspeed * delta
		if step_accum > 2.05:
			step_accum = 0.0
			if main != null and main.audio != null:
				main.audio.play_step(false)
	else:
		step_accum = minf(step_accum, 1.2)
	bob_amt = lerpf(bob_amt, 1.0 if moving else 0.0, clampf(delta * 7.0, 0.0, 1.0))
	var t: float = cam_blend * cam_blend * (3.0 - 2.0 * cam_blend)
	var calm: float = 1.0 - 0.6 * t
	var bob_y: float = sin(bob_time * 2.0) * 0.020 * bob_amt * calm
	var bob_x: float = cos(bob_time) * 0.014 * bob_amt * calm
	shake = maxf(0.0, shake - delta * 0.75)
	var shake_off := Vector3.ZERO
	if shake > 0.001:
		shake_off = Vector3(sin(shake * 173.0) * 0.008 * shake, cos(shake * 149.0) * 0.010 * shake, 0.0)
	head.position = Vector3(0, EYE_HEIGHT + bob_y, 0)
	cam.position = Vector3(bob_x, 0.0, 0.0) + shake_off
	cam.rotation.z = sin(bob_time) * 0.0032 * bob_amt * calm + sin(shake * 91.0) * 0.012 * shake
	cam.rotation.x = sin(shake * 77.0) * 0.008 * shake
	var raised_fov: float = lerpf(48.0, 26.0, zoom)
	var target_fov: float = lerpf(72.0, raised_fov, t)
	cam.fov = lerpf(cam.fov, target_fov, clampf(delta * 12.0, 0.0, 1.0))
	var np := Vector3(0.33 + bob_x * 0.7, -0.30 + bob_y * 1.4, -0.62)
	var nr := Vector3(-0.20, -0.42, 0.10 + sin(bob_time) * 0.012 * bob_amt)
	var rp := Vector3(0.0, -0.154 + bob_y * 0.25, -0.31)
	var rr := Vector3(-0.02, 0.0, 0.0)
	viewmodel.position = np.lerp(rp, t)
	viewmodel.rotation = nr.lerp(rr, t)
	if flash_t > 0.0:
		flash_t -= delta
		var k: float = clampf(flash_t / 0.2, 0.0, 1.0)
		flash_light.visible = true
		flash_light.light_energy = flash_energy * k * k
	else:
		flash_light.visible = false
		flash_light.light_energy = 0.0