extends SceneTree
## Line-timing bot (playtest 2026-11-28, production/qa/playtests/playtest-2026-11-28-bot.md).
## Loads the real main scene and drives the skater; prints observations
## (T telemetry lines once a second, LAND, CRASH, SHOT, RESULT). It emits
## observations, never verdicts. Run with tools/levels/time_lines.sh.
## Config via env vars (PT_MODE=tour also takes PT_TOUR_N, PT_SHOTDIR, PT_V):
##   PT_MODE=expert|launch|hold|tour
##   PT_ROUTE=<route name>      (expert)
##   PT_LAT_G=<g>               cornering budget for the speed planner (default 0.75)
##   PT_BRAKE=<m/s2>            braking assumed by the planner (default 5)
##   PT_START=x,z  PT_DIR=dx,dz PT_V=<m/s>  (launch: start spot, direction, speed)
##   PT_INPUT=forward|none      (launch: hold forward or coast)
##   PT_QUIT=<s>                quit after s seconds of run
##   PT_SHOT_AT=<s>[,<s>...]    (launch) save a screenshot to PT_SHOTDIR at these run times
##   PT_NAME=<label>

var main: Node
var skater
var course
var mode: String
var route := PackedVector2Array()
var marks: Array = []   # [index, hold]
var idx: int = 0
var t: float = 0.0
var next_tel: float = 0.0
var still_t: float = 0.0
var crashes: Array = []
var max_kmh: float = 0.0
var jump_hold: float = 0.0
var lat_g: float = 0.75
var brake_a: float = 5.0
var quit_s: float = 300.0
var started: bool = false
var last_land: String = ""
## Physics ticks since the run started (a wall clock that crash restarts don't reset).
var ticks: int = 0
var tour: Array = []
var tour_ticks: int = 0
var shot_i: int = 0


func _tour_place() -> void:
	var i: int = tour[0]
	idx = i
	var p: Vector2 = route[i]
	var q: Vector2 = route[i + 4]
	var dir := Vector3(q.x - p.x, 0, q.y - p.y).normalized()
	var pos := Vector3(p.x, course.terrain.height_at(p.x, p.y) + 0.3, p.y)
	skater.set_spawn(Transform3D(Basis.IDENTITY, pos), dir)
	skater.respawn()
	skater.waiting_for_start = false
	skater.heading = dir
	skater.velocity = dir * float(_env("PT_V", "12"))
	main.get("camera").snap()
	tour_ticks = 0


func _tour_tick() -> void:
	tour_ticks += 1
	if tour_ticks == int(_env("PT_TOUR_TICKS", "150")):
		await RenderingServer.frame_post_draw
		var img: Image = root.get_texture().get_image()
		var path := "%s/%02d.png" % [OS.get_environment("PT_SHOTDIR"), shot_i]
		img.save_png(path)
		var sp: Vector3 = skater.global_position
		print("SHOT %s at (%.0f,%.0f,%.0f) %.0f km/h" % [path, sp.x, sp.y, sp.z, skater.get_speed() * 3.6])
		shot_i += 1
		tour.pop_front()
		if tour.is_empty():
			quit()
		else:
			_tour_place()


func _launch_shot() -> void:
	var at: PackedStringArray = _env("PT_SHOT_AT", "").split(",", false)
	if shot_i >= at.size() or t < float(at[shot_i]):
		return
	var path := "%s/%s-%02d.png" % [OS.get_environment("PT_SHOTDIR"), _env("PT_NAME", "shot"), shot_i]
	shot_i += 1
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	var sp: Vector3 = skater.global_position
	print("SHOT %s at (%.0f,%.0f,%.0f) %.0f km/h" % [path, sp.x, sp.y, sp.z, skater.get_speed() * 3.6])


func _initialize() -> void:
	mode = OS.get_environment("PT_MODE")
	lat_g = float(_env("PT_LAT_G", "0.75"))
	brake_a = float(_env("PT_BRAKE", "5"))
	quit_s = float(_env("PT_QUIT", "300"))
	change_scene_to_file("res://src/main.tscn")
	process_frame.connect(_setup, CONNECT_ONE_SHOT)


func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k)
	return d if v.is_empty() else v


func _setup() -> void:
	await process_frame
	main = current_scene
	skater = main.get("skater")
	course = main.get("course")
	skater.crashed.connect(func(r: String) -> void:
		var p: Vector3 = skater.global_position
		crashes.append(r)
		print("CRASH t=%.2f at (%.0f,%.0f,%.0f) %.0f km/h: %s" % [t, p.x, p.y, p.z, skater.get_speed() * 3.6, r]))
	skater.landed.connect(func(at: float) -> void:
		if at > 0.3:
			var p: Vector3 = skater.global_position
			print("LAND t=%.2f air=%.2fs at (%.0f,%.0f,%.0f) %.0f km/h" % [t, at, p.x, p.y, p.z, skater.get_speed() * 3.6]))
	physics_frame.connect(_tick)
	if mode == "expert":
		var raw: Array = course.routes.get(OS.get_environment("PT_ROUTE"), [])
		var pts: Array = []
		var hold_z: Array = []
		for q: Array in raw:
			pts.append([q[0], q[1]])
			if q.size() > 3 and float(q[3]) > 0.0:
				hold_z.append([float(q[1]), float(q[3])])
		route = CourseMath.sample_spline(pts, 2.0)
		for hz: Array in hold_z:
			var best := 0
			for i in route.size():
				if absf(route[i].y - hz[0]) < absf(route[best].y - hz[0]):
					best = i
			marks.append([best, hz[1]])
		skater.input_override = _expert
	elif mode == "launch":
		var s: PackedStringArray = OS.get_environment("PT_START").split(",")
		var d: PackedStringArray = _env("PT_DIR", "0,-1").split(",")
		var p := Vector2(float(s[0]), float(s[1]))
		var dir := Vector3(float(d[0]), 0, float(d[1])).normalized()
		var pos := Vector3(p.x, course.terrain.height_at(p.x, p.y) + 0.3, p.y)
		skater.set_spawn(Transform3D(Basis.IDENTITY, pos), dir)
		skater.respawn()
		skater.waiting_for_start = false
		skater.heading = dir
		skater.velocity = dir * float(_env("PT_V", "10"))
		main.get("camera").snap()
		var fwd := 1.0 if _env("PT_INPUT", "forward") == "forward" else 0.0
		var popz: float = float(_env("PT_POPZ", "99999"))
		skater.input_override = func() -> Dictionary:
			var z: float = skater.global_position.z
			var j: bool = z < popz + float(_env("PT_POPLEAD", "6")) and z > popz
			return {"steer": 0.0, "forward": fwd, "brake": 0.0, "jump": j}
	elif mode == "tour":
		var raw: Array = course.routes.get(OS.get_environment("PT_ROUTE"), [])
		var pts: Array = []
		for q: Array in raw:
			pts.append([q[0], q[1]])
		route = CourseMath.sample_spline(pts, 2.0)
		var n: int = int(_env("PT_TOUR_N", "8"))
		for k in n:
			tour.append(int(float(route.size() - 12) * (float(k) + 0.5) / float(n)))
		skater.input_override = _expert
		_tour_place()
	else:
		skater.input_override = func() -> Dictionary:
			return {"steer": 0.0, "forward": 1.0, "brake": 0.0, "jump": false}


func _nearest(p: Vector2, lo: int, hi: int) -> int:
	var best := lo
	var bd := INF
	for i in range(maxi(lo, 0), mini(hi, route.size())):
		var d := p.distance_squared_to(route[i])
		if d < bd:
			bd = d
			best = i
	return best


func _expert() -> Dictionary:
	var p := Vector2(skater.global_position.x, skater.global_position.z)
	var v: float = skater.get_speed()
	idx = _nearest(p, idx - 5, idx + 40)
	if p.distance_to(route[idx]) > 25.0:
		idx = _nearest(p, 0, route.size())
	# pure pursuit
	var look_n: int = int(clampf(3.0 + v * 0.45, 4.0, 14.0))   # points are 2 m apart
	var target: Vector2 = route[mini(idx + look_n, route.size() - 1)]
	var to: Vector2 = (target - p).normalized()
	var h := Vector2(skater.heading.x, skater.heading.z).normalized()
	if skater.fakie:
		h = -h
	var err: float = h.angle_to(to)
	var steer: float = clampf(err * 2.2, -1.0, 1.0)
	# speed planner: curvature ahead -> limit, back-propagated with braking
	var allowed: float = 60.0
	for k in range(2, 70):
		var i: int = idx + k
		if i + 3 >= route.size():
			break
		var a: Vector2 = route[i - 3]
		var b: Vector2 = route[i]
		var c: Vector2 = route[i + 3]
		var ang: float = absf((b - a).angle_to(c - b))
		var r: float = 6.0 / maxf(ang, 0.001)
		var vlim: float = sqrt(r * 9.81 * lat_g)
		var dist: float = k * 2.0
		allowed = minf(allowed, sqrt(vlim * vlim + 2.0 * brake_a * dist))
	var fwd := 1.0
	var brake := 0.0
	if v > allowed + 0.5:
		fwd = 0.0
		brake = 1.0
	elif v > allowed - 0.5:
		fwd = 0.0
	if absf(err) > 0.6:
		fwd = 0.0
	if skater.fakie:
		fwd = 1.0
	for m: Array in marks:
		if idx >= m[0] and idx < m[0] + 3 and jump_hold <= 0.0 and m.size() == 2:
			jump_hold = float(m[1])
			m.append(true)
	return {"steer": steer, "forward": fwd, "brake": brake, "jump": jump_hold > 0.0}


func _tick() -> void:
	if skater == null:
		return
	if mode == "tour":
		_tour_tick()
		return
	var dt := 1.0 / 120.0
	jump_hold = maxf(jump_hold - dt, 0.0)
	if not main.get("running") and not main.get("finished") and not started:
		if mode != "launch":
			return
	started = true
	ticks += 1
	if mode == "launch":
		t += dt
		_launch_shot()
	else:
		t = main.get("run_time")
	var v: float = skater.get_speed() * 3.6
	if skater.state != 2:
		max_kmh = maxf(max_kmh, v)
	if t >= next_tel:
		next_tel += 1.0
		var p: Vector3 = skater.global_position
		print("T t=%.1f pos=(%.0f,%.0f,%.0f) %.0f km/h %s%s%s" % [t, p.x, p.y, p.z, v, ["G", "A", "X"][skater.state],
			" tuck" if skater.tucking else "", " brake" if skater.t_stopping else ""])
	if v < 1.0 and skater.state != 2 and not main.get("finished"):
		still_t += dt
	else:
		still_t = 0.0
	var done := false
	var why := ""
	if main.get("finished"):
		why = "FINISHED %.2f" % main.get("run_time")
		done = true
	elif still_t > 4.0:
		why = "STUCK"
		done = true
	elif t > quit_s or ticks > int(quit_s * 120.0 * 2.0):
		why = "TIMEOUT"
		done = true
	if done:
		var p: Vector3 = skater.global_position
		print("RESULT %s %s crashes=%d max=%.0f km/h end=(%.0f,%.0f,%.0f) run_time=%.2f reasons=%s" % [
			_env("PT_NAME", "?"), why, crashes.size(), max_kmh, p.x, p.y, p.z, main.get("run_time"), str(crashes)])
		quit()
