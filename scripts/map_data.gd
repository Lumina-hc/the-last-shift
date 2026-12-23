class_name MapData
extends RefCounted

const CELL := 0.5
const GRID_X0 := -10.75
const GRID_Z0 := -24.5
const COLS := 85
const ROWS := 113
const ROOM_CENTERS := [-15.1, -9.55, -4.0, 1.55, 7.1, 12.65]
const ROOM_HALF := 2.65
const B_CENTERS := [-9.734375, -5.703125, -1.671875, 1.859375, 5.390625, 8.921875, 12.453125, 15.984375]
const C_CENTERS := [5.4175, 9.1025, 12.7875, 16.4725, 20.1575]
const C_EDGES := [3.575, 7.26, 10.945, 14.63, 18.315, 22.0]

static func all_rooms() -> Array:
	var out: Array = [
		{"wing": "A", "side": -1, "idx": 0, "num": "101", "name": "病房", "ward": true, "light": true},
		{"wing": "A", "side": -1, "idx": 1, "num": "102", "name": "病房", "ward": true, "light": false},
		{"wing": "A", "side": -1, "idx": 2, "num": "103", "name": "病房", "ward": true, "light": true},
		{"wing": "A", "side": -1, "idx": 3, "num": "104", "name": "病房", "ward": true, "light": false},
		{"wing": "A", "side": -1, "idx": 4, "num": "105", "name": "处置室", "ward": false, "light": false},
		{"wing": "A", "side": -1, "idx": 5, "num": "106", "name": "标本室", "ward": false, "light": false},
		{"wing": "A", "side": 1, "idx": 0, "num": "107", "name": "病房", "ward": true, "light": true},
		{"wing": "A", "side": 1, "idx": 1, "num": "108", "name": "病房", "ward": true, "light": false},
		{"wing": "A", "side": 1, "idx": 2, "num": "109", "name": "病房", "ward": true, "light": true},
		{"wing": "A", "side": 1, "idx": 3, "num": "110", "name": "病房", "ward": true, "light": false},
		{"wing": "A", "side": 1, "idx": 4, "num": "111", "name": "值班室", "ward": false, "light": true},
		{"wing": "A", "side": 1, "idx": 5, "num": "112", "name": "楼梯间", "ward": false, "light": false}
	]
	var b_names := [
		["201", "病房", true, true], ["202", "病房", true, true], ["203", "病房", true, false], ["204", "病房", true, true],
		["205", "病房", true, true], ["206", "病房", true, true], ["207", "治疗室", false, false], ["208", "库房", false, false],
		["209", "病房", true, true], ["210", "病房", true, true], ["211", "病房", true, false], ["212", "病房", true, true],
		["213", "病房", true, true], ["214", "病房", true, true], ["215", "污洗间", false, false], ["216", "卫生间", false, false]
	]
	for i in 8:
		out.append({"wing": "B", "side": -1, "idx": i, "num": b_names[i][0], "name": b_names[i][1], "ward": b_names[i][2], "light": b_names[i][3]})
	for i in 8:
		out.append({"wing": "B", "side": 1, "idx": i, "num": b_names[8 + i][0], "name": b_names[8 + i][1], "ward": b_names[8 + i][2], "light": b_names[8 + i][3]})
	var c_names := [["301", "病房", true, true], ["302", "病房", true, false], ["303", "病房", true, true], ["304", "手术室", false, false], ["305", "污物暂存间", false, false]]
	for i in 5:
		out.append({"wing": "C", "side": 0, "idx": i, "num": c_names[i][0], "name": c_names[i][1], "ward": c_names[i][2], "light": c_names[i][3]})
	return out

static func wards() -> Array:
	var out: Array = []
	for r in all_rooms():
		if r["ward"]:
			out.append(r)
	return out

static func room_z(r: Dictionary) -> float:
	if r["wing"] == "A":
		return ROOM_CENTERS[r["idx"]]
	if r["wing"] == "B":
		return B_CENTERS[r["idx"]]
	return 0.0

static func room_xc(r: Dictionary) -> float:
	if r["wing"] == "C":
		return C_CENTERS[r["idx"]]
	return 0.0

static func room_key(r: Dictionary) -> String:
	if r["wing"] == "A":
		return "A%d_%d" % [r["side"], r["idx"]]
	if r["wing"] == "B":
		return "B%d_%d" % [r["side"], r["idx"]]
	return "C%d" % r["idx"]

static func ward_spawn_pt(r: Dictionary) -> Vector3:
	if r["wing"] == "A":
		return Vector3(r["side"] * 4.45, 0.0, ROOM_CENTERS[r["idx"]] - 0.85)
	if r["wing"] == "B":
		var zc: float = B_CENTERS[r["idx"]]
		if r["side"] < 0:
			return Vector3(15.0, 0.0, zc + 0.55)
		return Vector3(25.0, 0.0, zc - 0.55)
	return Vector3(C_CENTERS[r["idx"]] + 0.8, 0.0, 26.3)

static func ward_spawn_yaw(r: Dictionary) -> float:
	if r["wing"] == "A":
		return atan2(r["side"] * 1.0, 0.0)
	if r["wing"] == "B":
		return atan2(r["side"] * 1.0, 0.0)
	return 0.0

static func _cell_of(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int(floor((p.x - GRID_X0) / CELL)), 0, COLS - 1), clampi(int(floor((p.z - GRID_Z0) / CELL)), 0, ROWS - 1))

static func _center_of(cx: int, cz: int) -> Vector3:
	return Vector3(GRID_X0 + (cx + 0.5) * CELL, 0.0, GRID_Z0 + (cz + 0.5) * CELL)

static func _fill(g: Dictionary, x0: float, x1: float, z0: float, z1: float, val: int) -> void:
	var lx: float = minf(x0, x1)
	var hx: float = maxf(x0, x1)
	var lz: float = minf(z0, z1)
	var hz: float = maxf(z0, z1)
	var walk: PackedByteArray = g["walk"]
	for cz in ROWS:
		var z: float = GRID_Z0 + (cz + 0.5) * CELL
		if z < lz or z > hz:
			continue
		for cx in COLS:
			var x: float = GRID_X0 + (cx + 0.5) * CELL
			if x < lx or x > hx:
				continue
			walk[cz * COLS + cx] = val
	g["walk"] = walk

static func build_grid() -> Dictionary:
	var g: Dictionary = {"walk": PackedByteArray()}
	var walk: PackedByteArray = g["walk"]
	walk.resize(COLS * ROWS)
	walk.fill(0)
	g["walk"] = walk

	_fill(g, -1.80, 1.80, -18.4, 15.6, 1)
	_fill(g, -4.15, 4.15, -21.6, -18.2, 1)
	_fill(g, -2.95, 2.95, 15.4, 22.75, 1)
	for r in all_rooms():
		if not r["ward"]:
			continue
		if r["wing"] == "A":
			var side: int = r["side"]
			var zca: float = ROOM_CENTERS[r["idx"]]
			_fill(g, side * 2.25, side * 9.65, zca - 2.4, zca + 2.4, 1)
			_fill(g, side * 1.7, side * 2.3, zca - 0.42, zca + 0.42, 1)
			_fill(g, side * 6.65, side * 9.85, zca + 0.38, zca + 1.86, 0)
		elif r["wing"] == "B":
			var zcb: float = B_CENTERS[r["idx"]]
			if r["side"] < 0:
				_fill(g, 10.95, 17.72, zcb - 1.72, zcb + 1.72, 1)
				_fill(g, 17.65, 18.32, zcb - 0.55, zcb + 0.55, 1)
				_fill(g, 10.80, 13.95, zcb - 1.45, zcb - 0.10, 0)
			else:
				_fill(g, 22.28, 29.05, zcb - 1.72, zcb + 1.72, 1)
				_fill(g, 21.68, 22.35, zcb - 0.55, zcb + 0.55, 1)
				_fill(g, 26.00, 29.20, zcb + 0.10, zcb + 1.45, 0)
		else:
			var xc: float = C_CENTERS[r["idx"]]
			_fill(g, xc - 1.60, xc + 1.60, 24.30, 30.85, 1)
			_fill(g, xc - 0.55, xc + 0.55, 23.65, 24.35, 1)
			_fill(g, xc - 1.45, xc - 0.05, 28.00, 30.90, 0)

	_fill(g, 4.0, 14.15, -21.45, -18.55, 1)
	_fill(g, 14.10, 25.85, -23.65, -12.35, 1)
	_fill(g, 18.30, 21.70, -12.60, -11.45, 1)
	_fill(g, 25.60, 26.40, -20.45, -17.55, 1)
	_fill(g, 26.20, 30.70, -20.45, -17.55, 1)
	_fill(g, 18.30, 21.70, -11.75, 23.65, 1)
	_fill(g, 4.30, 18.40, 20.90, 23.65, 1)

	_fill(g, -1.98, -1.05, 8.75, 11.05, 0)
	_fill(g, -1.98, -1.18, 11.12, 12.12, 0)
	_fill(g, -3.2, -1.3, 16.6, 21.55, 0)
	_fill(g, 1.7, 4.4, -21.7, -20.25, 0)
	_fill(g, 3.65, 4.45, -21.70, -20.95, 0)
	_fill(g, -4.5, -3.6, -20.9, -18.3, 0)
	_fill(g, 1.4, 2.1, -21.7, -21.0, 0)
	_fill(g, -2.1, -1.4, -21.7, -21.0, 0)

	_fill(g, 14.55, 15.45, -20.15, -18.00, 0)
	_fill(g, 14.55, 15.35, -15.65, -14.85, 0)
	_fill(g, 19.40, 23.70, -21.95, -20.00, 0)
	_fill(g, 25.20, 26.10, -17.00, -12.90, 0)
	_fill(g, 15.40, 17.65, -17.05, -12.95, 0)
	_fill(g, 24.20, 25.10, -22.75, -21.85, 0)
	_fill(g, 23.30, 24.55, -14.75, -13.50, 0)
	_fill(g, 24.60, 25.55, -18.60, -17.60, 0)
	_fill(g, 29.80, 30.80, -20.45, -18.30, 0)

	_fill(g, 18.20, 19.05, -7.40, -6.30, 0)
	_fill(g, 21.00, 21.75, -1.60, -0.80, 0)
	_fill(g, 18.75, 19.30, 5.05, 6.15, 0)
	_fill(g, 21.05, 21.80, 9.75, 10.65, 0)
	_fill(g, 20.80, 21.45, 14.45, 16.35, 0)
	_fill(g, 18.75, 19.65, 17.75, 18.65, 0)

	_fill(g, 5.85, 7.95, 20.60, 21.65, 0)
	_fill(g, 20.85, 21.80, 20.70, 21.50, 0)
	_fill(g, 13.75, 15.05, 22.60, 23.75, 0)
	return g

static func cell_walkable(g: Dictionary, cx: int, cz: int) -> bool:
	if cx < 0 or cz < 0 or cx >= COLS or cz >= ROWS:
		return false
	var walk: PackedByteArray = g["walk"]
	return walk[cz * COLS + cx] == 1

static func _nearest(g: Dictionary, c: Vector2i) -> Vector2i:
	if cell_walkable(g, c.x, c.y):
		return c
	for r in range(1, 7):
		var best := Vector2i(-1, -1)
		var best_d := 1e9
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				if cell_walkable(g, c.x + dx, c.y + dz):
					var d := float(dx * dx + dz * dz)
					if d < best_d:
						best_d = d
						best = Vector2i(c.x + dx, c.y + dz)
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)

static func nearest_world(g: Dictionary, p: Vector3) -> Vector3:
	var c := _nearest(g, _cell_of(p))
	if c.x < 0:
		return p
	return _center_of(c.x, c.y)

static func line_clear(g: Dictionary, a: Vector3, b: Vector3) -> bool:
	var d: Vector3 = b - a
	var length: float = d.length()
	if length < 0.001:
		return true
	var steps: int = maxi(1, int(ceil(length / 0.12)))
	for i in range(steps + 1):
		var p: Vector3 = a + d * (float(i) / float(steps))
		var c := _cell_of(p)
		if not cell_walkable(g, c.x, c.y):
			return false
	return true

static func _heuristic(x: int, z: int, tx: int, tz: int) -> float:
	var dx: int = absi(x - tx)
	var dz: int = absi(z - tz)
	return float(maxi(dx, dz)) + 0.4142 * float(mini(dx, dz))

static func _hp_push(hk: Array, hf: Array, key: int, fval: float) -> void:
	hk.append(key)
	hf.append(fval)
	var i: int = hk.size() - 1
	while i > 0:
		var p: int = (i - 1) >> 1
		if hf[p] <= hf[i]:
			break
		var tk = hk[p]
		hk[p] = hk[i]
		hk[i] = tk
		var tf = hf[p]
		hf[p] = hf[i]
		hf[i] = tf
		i = p

static func _hp_pop(hk: Array, hf: Array) -> int:
	var top: int = hk[0]
	var last: int = hk.size() - 1
	hk[0] = hk[last]
	hf[0] = hf[last]
	hk.pop_back()
	hf.pop_back()
	var n: int = hk.size()
	var i: int = 0
	while true:
		var l: int = i * 2 + 1
		var r: int = l + 1
		var m: int = i
		if l < n and hf[l] < hf[m]:
			m = l
		if r < n and hf[r] < hf[m]:
			m = r
		if m == i:
			break
		var tk = hk[m]
		hk[m] = hk[i]
		hk[i] = tk
		var tf = hf[m]
		hf[m] = hf[i]
		hf[i] = tf
		i = m
	return top

static func find_path(g: Dictionary, from_p: Vector3, to_p: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var start_c := _nearest(g, _cell_of(from_p))
	var goal_c := _nearest(g, _cell_of(to_p))
	if start_c.x < 0 or goal_c.x < 0:
		return out
	var start_i: int = start_c.y * COLS + start_c.x
	var goal_i: int = goal_c.y * COLS + goal_c.x
	if start_i == goal_i:
		out.append(_center_of(goal_c.x, goal_c.y))
		return out
	var walk: PackedByteArray = g["walk"]
	var total: int = COLS * ROWS
	var gscore := PackedFloat32Array()
	gscore.resize(total)
	gscore.fill(1e9)
	var came := PackedInt32Array()
	came.resize(total)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(total)
	closed.fill(0)
	var hk: Array = []
	var hf: Array = []
	gscore[start_i] = 0.0
	_hp_push(hk, hf, start_i, _heuristic(start_c.x, start_c.y, goal_c.x, goal_c.y))
	var found: bool = false
	while hk.size() > 0:
		var k: int = _hp_pop(hk, hf)
		if closed[k] == 1:
			continue
		closed[k] = 1
		if k == goal_i:
			found = true
			break
		var cz: int = int(k / COLS)
		var cx: int = k - cz * COLS
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				if dx == 0 and dz == 0:
					continue
				var nx: int = cx + dx
				var nz: int = cz + dz
				if nx < 0 or nz < 0 or nx >= COLS or nz >= ROWS:
					continue
				var nk: int = nz * COLS + nx
				if walk[nk] == 0 or closed[nk] == 1:
					continue
				if dx != 0 and dz != 0:
					if walk[cz * COLS + nx] == 0 or walk[nz * COLS + cx] == 0:
						continue
				var step: float = 1.4142 if (dx != 0 and dz != 0) else 1.0
				var ng: float = gscore[k] + step
				if ng + 0.0001 < gscore[nk]:
					gscore[nk] = ng
					came[nk] = k
					_hp_push(hk, hf, nk, ng + _heuristic(nx, nz, goal_c.x, goal_c.y))
	if not found:
		return out
	var cells: Array[int] = []
	var cur: int = goal_i
	while cur != -1:
		cells.append(cur)
		if cur == start_i:
			break
		cur = came[cur]
	cells.reverse()
	var pts: PackedVector3Array = PackedVector3Array()
	for c in cells:
		var cz2: int = int(c / COLS)
		pts.append(_center_of(c - cz2 * COLS, cz2))
	var i: int = 0
	while i < pts.size() - 1:
		var j: int = pts.size() - 1
		while j > i + 1:
			if line_clear(g, pts[i], pts[j]):
				break
			j -= 1
		out.append(pts[j])
		i = j
	if out.size() > 0 and line_clear(g, out[out.size() - 1], to_p):
		out.append(Vector3(to_p.x, 0.0, to_p.z))
	return out