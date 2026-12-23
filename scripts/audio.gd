class_name GameAudio
extends Node

const STREAMS := {
	"ambient": preload("res://assets/audio/amb_hospital.wav"),
	"hum": preload("res://assets/audio/hum_light.wav"),
	"heartbeat": preload("res://assets/audio/heartbeat.wav"),
	"shutter": preload("res://assets/audio/shutter.wav"),
	"dry": preload("res://assets/audio/camera_dry.wav"),
	"flash_whine": preload("res://assets/audio/flash_whine.wav"),
	"whisper": preload("res://assets/audio/ghost_whisper.wav"),
	"scream": preload("res://assets/audio/ghost_scream.wav"),
	"capture": preload("res://assets/audio/ghost_capture.wav"),
	"whoosh": preload("res://assets/audio/spawn_whoosh.wav"),
	"step_1": preload("res://assets/audio/step_1.wav"),
	"step_2": preload("res://assets/audio/step_2.wav"),
	"step_3": preload("res://assets/audio/step_3.wav"),
	"step_4": preload("res://assets/audio/step_4.wav"),
	"chime": preload("res://assets/audio/clock_chime.wav"),
	"ui_click": preload("res://assets/audio/ui_click.wav"),
	"ui_confirm": preload("res://assets/audio/ui_confirm.wav"),
	"ui_deny": preload("res://assets/audio/ui_deny.wav"),
	"lose_sting": preload("res://assets/audio/lose_sting.wav")
}

var ambient: AudioStreamPlayer
var heartbeat: AudioStreamPlayer
var hum: AudioStreamPlayer
var pool: Array[AudioStreamPlayer] = []
var pool_i: int = 0
var danger: float = 0.0
var paused_flag: bool = false
var step_rng := RandomNumberGenerator.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ambient = AudioStreamPlayer.new()
	ambient.stream = looped_stream("ambient")
	ambient.volume_db = -9.0
	add_child(ambient)
	ambient.play()
	heartbeat = AudioStreamPlayer.new()
	heartbeat.stream = looped_stream("heartbeat")
	heartbeat.volume_db = -42.0
	add_child(heartbeat)
	heartbeat.play()
	hum = AudioStreamPlayer.new()
	hum.stream = looped_stream("hum")
	hum.volume_db = -30.0
	add_child(hum)
	hum.play()
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.volume_db = 0.0
		add_child(p)
		pool.append(p)
	step_rng.randomize()

func looped_stream(key: String) -> AudioStream:
	var s: AudioStream = STREAMS[key]
	var d: AudioStream = s.duplicate()
	if d is AudioStreamWAV:
		var w: AudioStreamWAV = d
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * float(w.mix_rate))
	return d

func raw_stream(key: String) -> AudioStream:
	return STREAMS[key]

func play_sfx(key: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	var p: AudioStreamPlayer = pool[pool_i]
	pool_i = (pool_i + 1) % pool.size()
	p.stream = STREAMS[key]
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.play()

func play_step(ghost: bool = false) -> void:
	var k: String = "step_%d" % step_rng.randi_range(1, 4)
	var pitch: float = step_rng.randf_range(0.92, 1.08) if not ghost else step_rng.randf_range(0.68, 0.82)
	var vol: float = -12.0 if not ghost else -5.0
	play_sfx(k, vol, pitch)

func play_ui(kind: String = "click") -> void:
	if kind == "confirm":
		play_sfx("ui_confirm", -6.0)
	elif kind == "deny":
		play_sfx("ui_deny", -6.0)
	else:
		play_sfx("ui_click", -8.0)

func set_danger(v: float) -> void:
	danger = clampf(v, 0.0, 1.0)

func set_paused(p: bool) -> void:
	paused_flag = p
	ambient.stream_paused = p
	hum.stream_paused = p
	heartbeat.stream_paused = p

func _process(delta: float) -> void:
	if paused_flag:
		return
	var target_db: float = -60.0
	if danger > 0.015:
		target_db = lerpf(-28.0, 1.0, pow(clampf(danger, 0.0, 1.0), 0.85))
	heartbeat.volume_db = lerpf(heartbeat.volume_db, target_db, clampf(delta * 6.0, 0.0, 1.0))
	heartbeat.pitch_scale = lerpf(heartbeat.pitch_scale, 0.62 + 1.25 * pow(danger, 0.9), clampf(delta * 4.0, 0.0, 1.0))
	ambient.volume_db = lerpf(ambient.volume_db, -9.0 - danger * 3.0, clampf(delta * 2.0, 0.0, 1.0))