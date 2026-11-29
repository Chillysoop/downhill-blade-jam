extends SceneTree
## Integration test: grinding rails (story-002). Run headless:
##   godot --headless --script res://tests/integration/skater/test_skater_grind.gd
## Brief: "jump onto a rail or ledge and you lock on automatically. Jump again
## to leave it." Speed carries through; balance is steered.

var _fails: int = 0
var _input: Dictionary = {"steer": 0.0, "forward": 0.0, "brake": 0.0, "jump": false}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await test_dropping_onto_rail_locks_on_and_carries_speed()
	await test_jump_leaves_the_rail_to_the_steered_side()
	await test_unsteered_balance_falls_off()
	await test_crossing_a_rail_at_right_angles_does_not_lock()
	test_grind_math_rules()
	print("SkaterGrind tests: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	quit(1 if _fails > 0 else 0)


func check(cond: bool, name: String) -> void:
	if not cond:
		_fails += 1
		printerr("FAIL: ", name)


## Flat floor, a 30 m rail 0.6 m up along -Z, a skater; returns [world, skater].
func _setup(rail_len: float = 30.0) -> Array:
	var world := Node3D.new()
	root.add_child(world)
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400, 1, 400)
	shape.shape = box
	ground.add_child(shape)
	ground.position = Vector3(0, -0.5, 0)
	world.add_child(ground)
	world.add_child(GrindRail.make(Vector3(0, 0.6, -2), Vector3(0, 0.6, -2 - rail_len)))
	var sk := Skater.new()
	world.add_child(sk)
	sk.waiting_for_start = false
	_input = {"steer": 0.0, "forward": 0.0, "brake": 0.0, "jump": false}
	sk.input_override = func() -> Dictionary: return _input
	return [world, sk]


func _launch(sk: Skater, speed: float) -> void:
	# Coming down onto the rail from 0.4 m above it, travelling along it.
	sk.global_position = Vector3(0.2, 1.0, -3)
	sk.heading = Vector3.FORWARD
	sk.velocity = Vector3(0, -1.0, -speed)
	sk.state = Skater.State.AIR


func test_dropping_onto_rail_locks_on_and_carries_speed() -> void:
	# Arrange
	var w: Array = await _setup()
	var sk: Skater = w[1]
	_launch(sk, 12.0)
	var locked := false
	var crashes: Array = []   # lambdas capture locals by value; append to share
	sk.crashed.connect(func(r: String) -> void: crashes.append(r))
	# Act: ride the 30 m rail, steering against the balance like a player.
	var speed_on_rail := 0.0
	for i: int in 600:
		_input["steer"] = clampf(-sk.grind_balance * 3.0, -1.0, 1.0)
		await physics_frame
		if sk.state == Skater.State.GRIND:
			locked = true
			speed_on_rail = sk.get_speed()
			check(absf(sk.global_position.y - 0.6) < 0.01, "feet on the rail top")
		elif locked:
			break
	# Assert
	check(locked, "locked onto the rail")
	check(crashes.is_empty(), "a balanced grind does not bail %s" % str(crashes))
	check(speed_on_rail > 5.0, "speed carried along the rail (%.1f m/s at the end)" % speed_on_rail)
	check(sk.global_position.z < -30.0, "slid to the far end (z %.1f)" % sk.global_position.z)
	check(sk.state != Skater.State.GRIND, "left the rail at its end")
	w[0].queue_free()
	await process_frame


func test_jump_leaves_the_rail_to_the_steered_side() -> void:
	var w: Array = await _setup()
	var sk: Skater = w[1]
	_launch(sk, 8.0)
	for i: int in 30:
		_input["steer"] = clampf(-sk.grind_balance * 3.0, -1.0, 1.0)
		await physics_frame
	check(sk.state == Skater.State.GRIND, "grinding before the jump")
	# Act: hold jump, then release while steering right.
	_input["jump"] = true
	for i: int in 10:
		await physics_frame
	_input["steer"] = 1.0
	_input["jump"] = false
	await physics_frame
	await physics_frame
	# Assert
	check(sk.state == Skater.State.AIR, "popped off the rail")
	check(sk.velocity.y > 2.0, "popped upward (%.1f m/s)" % sk.velocity.y)
	var right: Vector3 = Vector3.FORWARD.cross(Vector3.UP)
	check(sk.velocity.dot(right) > 1.0, "hopped off to the steered side")
	w[0].queue_free()
	await process_frame


func test_unsteered_balance_falls_off() -> void:
	var w: Array = await _setup(200.0)
	var sk: Skater = w[1]
	_launch(sk, 8.0)
	var crashes: Array = []
	sk.crashed.connect(func(r: String) -> void: crashes.append(r))
	for i: int in 600:
		await physics_frame
		if not crashes.is_empty():
			break
	var reason: String = crashes[0] if not crashes.is_empty() else ""
	check(reason.begins_with("Lost balance"), "no steering on a long rail loses balance (%s)" % reason)
	w[0].queue_free()
	await process_frame


func test_crossing_a_rail_at_right_angles_does_not_lock() -> void:
	var w: Array = await _setup()
	var sk: Skater = w[1]
	sk.global_position = Vector3(-3, 1.0, -10)
	sk.heading = Vector3.RIGHT
	sk.velocity = Vector3(8, -1.0, 0)
	sk.state = Skater.State.AIR
	var locked := false
	for i: int in 60:
		await physics_frame
		locked = locked or sk.state == Skater.State.GRIND
	check(not locked, "flying across a rail does not lock on")
	w[0].queue_free()
	await process_frame


func test_grind_math_rules() -> void:
	var t := SkaterTuning.new()
	# Downhill rails speed you up, flat rails slow you a little.
	var down := Vector3(0, -0.3, -1).normalized()
	check(SkateMath.grind_speed_step(t, 10.0, down, 1.0) > 10.0, "sloped-down rail gains speed")
	check(SkateMath.grind_speed_step(t, 10.0, Vector3.FORWARD, 1.0) < 10.0, "flat rail bleeds speed")
	check(SkateMath.grind_speed_step(t, 0.1, Vector3.FORWARD, 1.0) == 0.0, "never below zero")
	# Balance grows on its own and steering against it brings it back.
	check(SkateMath.grind_balance_step(t, 0.2, 0.0, 0.1) > 0.2, "balance drifts away from centre")
	check(SkateMath.grind_balance_step(t, 0.2, -1.0, 0.1) < 0.2, "steering against it recovers")
	# Lock-on keeps only the speed along the rail.
	check(is_equal_approx(SkateMath.grind_entry_speed(Vector3(3, 0, -4), Vector3.FORWARD), 4.0), "entry keeps the along-rail part")
	# Climbing away from a rail never catches.
	var up_c: Dictionary = SkateMath.grind_catch(t, Vector3(0, 0.7, -5), Vector3(0, 3, -8), Vector3(0, 0.6, 0), Vector3(0, 0.6, -20), 1.0 / 120.0)
	check(not up_c["ok"], "rising past the rail does not lock")
