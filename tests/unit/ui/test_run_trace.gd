extends SceneTree
## Unit tests for the finish screen's line trace (RunTrace.fit, GhostTrack.path_2d).
## design/quick-specs/finish-line-trace-2026-11-29.md. Run headless:
##   godot --headless --script res://tests/unit/ui/test_run_trace.gd

var _fails: int = 0


func _init() -> void:
	test_downhill_runs_left_to_right()
	test_both_paths_share_one_scale()
	test_fit_stays_inside_the_box()
	test_empty_paths_stay_empty()
	test_path_2d_keeps_first_and_last_sample()
	print("RunTrace tests: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	quit(1 if _fails > 0 else 0)


func check(cond: bool, name: String) -> void:
	if not cond:
		_fails += 1
		printerr("FAIL: ", name)


func test_downhill_runs_left_to_right() -> void:
	# Arrange: start at z 0, finish 1000 m downhill (-z), drifting right (+x).
	var run := PackedVector2Array([Vector2(0, 0), Vector2(50, -1000)])
	# Act
	var out: Array[PackedVector2Array] = RunTrace.fit([run], Vector2(500, 200), 10.0)
	# Assert
	check(out[0][1].x > out[0][0].x, "the finish is right of the start")
	check(out[0][1].y > out[0][0].y, "+x (right looking downhill) is down the screen")


func test_both_paths_share_one_scale() -> void:
	var best := PackedVector2Array([Vector2(0, 0), Vector2(0, -1000)])
	var run := PackedVector2Array([Vector2(0, 0), Vector2(0, -500)])
	var out: Array[PackedVector2Array] = RunTrace.fit([best, run], Vector2(500, 200), 10.0)
	var best_len: float = out[0][0].distance_to(out[0][1])
	var run_len: float = out[1][0].distance_to(out[1][1])
	check(is_equal_approx(run_len * 2.0, best_len), "half the distance draws half as long (%.1f vs %.1f)" % [run_len, best_len])


func test_fit_stays_inside_the_box() -> void:
	var run := PackedVector2Array([Vector2(-300, 40), Vector2(250, -1100), Vector2(0, -600)])
	var size := Vector2(540, 200)
	var out: Array[PackedVector2Array] = RunTrace.fit([run], size, 10.0)
	var inside := true
	for p: Vector2 in out[0]:
		inside = inside and p.x >= 9.99 and p.y >= 9.99 and p.x <= size.x - 9.99 and p.y <= size.y - 9.99
	check(inside, "every point inside the margin")


func test_empty_paths_stay_empty() -> void:
	var out: Array[PackedVector2Array] = RunTrace.fit([PackedVector2Array(), PackedVector2Array()], Vector2(100, 50), 5.0)
	check(out.size() == 2 and out[0].is_empty() and out[1].is_empty(), "no points in, none out")


func test_path_2d_keeps_first_and_last_sample() -> void:
	var g := GhostTrack.new(10.0, 0)
	for i: int in 11:   # 0.0 .. 1.0 s, 11 samples
		g.record(i / 10.0, Vector3(i, 5, -10 * i), Quaternion.IDENTITY, PackedFloat32Array())
	var p: PackedVector2Array = g.path_2d(4)
	check(p[0] == Vector2(0, 0), "starts at the first sample")
	check(p[p.size() - 1] == Vector2(10, -100), "ends at the last sample (%s)" % str(p[p.size() - 1]))
	check(p.size() == 4, "every 4th sample plus the last (%d)" % p.size())
