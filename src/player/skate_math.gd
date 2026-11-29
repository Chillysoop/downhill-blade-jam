class_name SkateMath
extends RefCounted
## Pure functions for the skater's movement rules, kept free of nodes so they
## can be unit tested. Implements design/game-brief.md "Core Mechanics",
## grounded in real inline skating physics.


## Removes the part of [param v] that points along [param n] (n must be unit length).
static func project_on_plane(v: Vector3, n: Vector3) -> Vector3:
	return v - n * v.dot(n)


## Moves the tuck amount (0 = upright, 1 = full tuck) toward [param want].
## Standing up takes tuck_out_time, folding down takes tuck_in_time.
static func step_tuck(t: SkaterTuning, amount: float, want: bool, dt: float) -> float:
	var secs: float = t.tuck_in_time if want else t.tuck_out_time
	return clampf(move_toward(amount, 1.0 if want else 0.0, dt / maxf(secs, 0.001)), 0.0, 1.0)


## Air drag for a body [param tuck_amount] of the way into a tuck.
static func drag_for(t: SkaterTuning, tuck_amount: float) -> float:
	return lerpf(t.drag, t.drag_tuck, clampf(tuck_amount, 0.0, 1.0))


## Steepest lean (radians) available [param tuck_amount] of the way into a
## tuck: a tuck only allows a shallow lean.
static func lean_limit(t: SkaterTuning, tuck_amount: float) -> float:
	return deg_to_rad(lerpf(t.lean_max_deg, t.lean_max_tuck_deg, clampf(tuck_amount, 0.0, 1.0)))


## Moves the body's lean angle (radians, positive = leaning right) toward the
## lean that [param steer] (-1..1) asks for, at the tuning's lean rate.
static func step_lean(t: SkaterTuning, lean: float, steer: float, tuck_amount: float, dt: float) -> float:
	var limit: float = lean_limit(t, tuck_amount)
	var target: float = clampf(steer, -1.0, 1.0) * limit
	return clampf(move_toward(lean, target, deg_to_rad(t.lean_rate_deg) * dt), -limit, limit)


## Sideways grip coefficient at [param speed]: full grip when slow, fading
## by grip_fade between grip_fade_start and grip_fade_end.
static func side_grip_at(t: SkaterTuning, speed: float) -> float:
	var k: float = clampf((absf(speed) - t.grip_fade_start) / maxf(t.grip_fade_end - t.grip_fade_start, 0.001), 0.0, 1.0)
	return t.side_grip * (1.0 - t.grip_fade * k)


## How much of the wheels' grip a carve is using: 1 or more means the skates
## are (or are about to start) sliding. Sliding sideways faster than
## slip_threshold always counts as grip gone.
static func grip_usage(t: SkaterTuning, speed: float, turn_rate: float, v_lateral: float) -> float:
	var usage: float = absf(speed * turn_rate) / (side_grip_at(t, speed) * t.gravity)
	if absf(v_lateral) > t.slip_threshold:
		usage = maxf(usage, 1.0)
	return usage


## Turn rate (rad/s, positive = turning right) of a balanced carve at
## [param lean] radians. Lateral acceleration is g * tan(lean), so the radius
## is v² / (g tan lean): the faster you go the wider the arc. At low speed the
## frame's tightest circle caps the turn, and when nearly stopped you can
## still step the skates around.
static func carve_turn_rate(t: SkaterTuning, speed: float, lean: float) -> float:
	if lean == 0.0:
		return 0.0
	var a_lat: float = t.gravity * tan(absf(lean))
	var physics_rate: float = a_lat / maxf(speed, 0.001)
	var cap: float = maxf(speed / t.min_turn_radius, t.pivot_turn_rate)
	return signf(lean) * minf(physics_rate, cap)


## Wheel side friction: sideways sliding (m/s, relative to the skates) is
## stopped by up to grip * g of friction (grip from side_grip_at). Speed lost
## here is gone, it is never turned into forward speed. A carve that asks for
## more than this makes the skates slide: they wash wide.
static func apply_side_friction(t: SkaterTuning, v_lateral: float, speed: float, dt: float) -> float:
	return move_toward(v_lateral, 0.0, side_grip_at(t, speed) * t.gravity * dt)


## Speed lost to wheel scrub while turning at [param turn_rate] rad/s at
## [param speed] m/s. Proportional to the turn's lateral g.
static func apply_carve_scrub(t: SkaterTuning, v_forward: float, speed: float, turn_rate: float, dt: float) -> float:
	var a_lat: float = absf(speed * turn_rate)
	return move_toward(v_forward, 0.0, t.carve_scrub * a_lat * dt)


## Share of a push stroke's peak that the whole stroke averages (sine pulse
## over stride_push_share, then a glide).
static func stride_duty(t: SkaterTuning) -> float:
	return t.stride_push_share * (2.0 / PI)


## Forward acceleration (m/s²) from striding at [param speed], at
## [param phase] (0..1) through one push stroke. Each stroke pushes in a
## smooth pulse then glides. Slow, the legs' strength caps the push
## (stride_peak_accel); faster, their power does: a = P / v, so pushes keep
## helping at speed, just less and less, as for real skaters.
static func stride_accel(t: SkaterTuning, speed: float, phase: float) -> float:
	if phase < 0.0 or phase >= t.stride_push_share:
		return 0.0
	var power_cap: float = t.stride_power / (maxf(absf(speed), 0.1) * stride_duty(t))
	return minf(t.stride_peak_accel, power_cap) * sin(PI * phase / t.stride_push_share)


## Braking deceleration (m/s²) of the T-stop: light when slow, harder when
## [param sliding] (which Skater sets above hard_brake_speed).
static func brake_decel(t: SkaterTuning, _speed: float, sliding: bool) -> float:
	return t.hard_brake_decel if sliding else t.t_stop_decel


## Applies rolling resistance and quadratic drag to a forward speed.
static func apply_resistance(t: SkaterTuning, v_forward: float, drag_coeff: float, dt: float) -> float:
	var v: float = move_toward(v_forward, 0.0, t.rolling_resistance * t.gravity * dt)
	var loss: float = drag_coeff * v * v * dt
	return move_toward(v, 0.0, loss)


## Velocity just after touching down on a surface with normal [param n]: the
## knees absorb the into-ground part, and the wheels biting on impact take a
## share of it out of the rolling speed too.
static func landing_velocity(t: SkaterTuning, velocity: Vector3, n: Vector3) -> Vector3:
	var impact: float = maxf(-velocity.dot(n), 0.0)
	var tang: Vector3 = project_on_plane(velocity, n)
	var sp: float = tang.length()
	if sp < 0.001:
		return Vector3.ZERO
	return tang / sp * maxf(sp - t.landing_friction * impact, 0.0)


## Skate direction just after touching down: within landing_align_deg of the
## travel direction the feet straighten out onto it; further off, the skates
## stay where they point and the wheels scrub off the sideways speed.
## Landing backwards (a 180) straightens the same way onto the reverse of
## the travel direction: you roll away fakie.
static func landing_heading(t: SkaterTuning, heading: Vector3, velocity: Vector3, n: Vector3) -> Vector3:
	var h: Vector3 = project_on_plane(heading, n)
	var v: Vector3 = project_on_plane(velocity, n)
	if v.length() < 1.0 or h.length() < 0.01:
		return heading
	var ang: float = rad_to_deg(h.angle_to(v))
	if ang <= t.landing_align_deg:
		return v.normalized()
	if ang >= 180.0 - t.landing_align_deg:
		return -v.normalized()
	return h.normalized()


## True when the skater is rolling toward their heels (backwards, "fakie")
## faster than fakie_min_speed.
static func is_fakie(t: SkaterTuning, heading: Vector3, velocity: Vector3) -> bool:
	return velocity.dot(heading) < -t.fakie_min_speed


## One step of turning round from backwards to forwards (a mohawk step): the
## skates swing toward [param travel] at PI / turnaround_time rad/s, opening
## toward the [param steer] side (right when steer is 0 or positive). The
## speed keeps going the same way; only the feet turn.
static func step_turnaround(t: SkaterTuning, heading: Vector3, travel: Vector3, n: Vector3, steer: float, dt: float) -> Vector3:
	var h: Vector3 = project_on_plane(heading, n).normalized()
	var goal: Vector3 = project_on_plane(travel, n).normalized()
	var left_to_go: float = h.angle_to(goal)
	var step: float = PI / maxf(t.turnaround_time, 0.01) * dt
	if left_to_go <= step:
		return goal
	# Which way round: the side the steer picks while the feet are still near
	# backwards, otherwise the shorter way.
	var side: float = signf(h.cross(goal).dot(n))
	if left_to_go > PI * 0.9:
		side = -1.0 if steer >= 0.0 else 1.0
	return h.rotated(n, side * step).normalized()


## Tightest carve radius (m) at [param speed] with [param tuck_amount]: the
## wider of what full lean gives and what the wheels' grip can hold.
static func tightest_radius(t: SkaterTuning, speed: float, tuck_amount: float) -> float:
	var v: float = maxf(absf(speed), 0.01)
	var lean_r: float = v / maxf(carve_turn_rate(t, v, lean_limit(t, tuck_amount)), 0.001)
	var grip_r: float = v * v / (side_grip_at(t, v) * t.gravity)
	return maxf(lean_r, grip_r)


## Phase (0..1) a stride starts at when you first press forward: part way into
## the push, so the first push bites at once instead of easing in.
static func stride_start_phase(t: SkaterTuning) -> float:
	return t.stride_push_share * t.stride_start_share


## True when a floor normal [param new_n] differs from the ground the
## skater was rolling on ([param old_n]) by more than max_normal_jump_deg in
## one step: a collision seam or box corner, not real ground.
## A normal that is flatter than the old one is always real ground, so a stale
## steep normal can never get stuck.
static func is_seam_normal(t: SkaterTuning, old_n: Vector3, new_n: Vector3) -> bool:
	if new_n.angle_to(Vector3.UP) <= old_n.angle_to(Vector3.UP):
		return false
	return rad_to_deg(old_n.angle_to(new_n)) > t.max_normal_jump_deg


## Average forward acceleration (m/s²) over whole push strokes at
## [param speed]: the sine pulse during the push share, nothing while gliding.
static func stride_avg_accel(t: SkaterTuning, speed: float) -> float:
	return minf(t.stride_peak_accel * stride_duty(t), t.stride_power / maxf(absf(speed), 0.1))


## Whether holding forward should stride (true) or tuck (false) at
## [param speed]: stride while a push adds more speed than a tuck's lower drag
## would save. [param tucking] is the current choice, kept near the switch.
static func prefer_stride(t: SkaterTuning, speed: float, tucking: bool) -> bool:
	var push: float = stride_avg_accel(t, speed)
	var tuck_saving: float = (t.drag - t.drag_tuck) * speed * speed
	var margin: float = t.stride_tuck_hysteresis
	if tucking:
		return push > tuck_saving * (1.0 + margin)
	return push > tuck_saving * (1.0 - margin)


## Floor snap distance (m) for one physics step of [param dt]: what gravity
## pulls you down in that step plus what the legs can reach. Anything further
## below is air.
static func snap_length(t: SkaterTuning, dt: float) -> float:
	return t.snap_absorb + 0.5 * t.gravity * dt * dt


## Yaw spin (rad/s, positive = turning right) the skater takes into the air:
## the carve's turn rate at takeoff, plus any wind-up from steering on the pop
## (bigger on a charged pop). Spin can't be made from nothing once airborne.
static func air_takeoff_spin(t: SkaterTuning, carve_rate: float, steer: float, charge: float) -> float:
	var share: float = lerpf(t.air_windup_tap_share, 1.0, clampf(charge, 0.0, 1.0))
	return carve_rate + clampf(steer, -1.0, 1.0) * t.air_windup_max * share


## In-air spin after one step: steering can only nudge it by up to
## air_correction_rate around the takeoff spin, building at air_correction_accel.
static func step_air_spin(t: SkaterTuning, spin: float, takeoff_spin: float, steer: float, dt: float) -> float:
	var target: float = takeoff_spin + clampf(steer, -1.0, 1.0) * t.air_correction_rate
	return move_toward(spin, target, t.air_correction_accel * dt)


## How hard the ground pushes on the skater (m/s², 1 g on the flat): gravity's
## share into the surface plus the centripetal load of the terrain curving
## under you, read from how the ground normal turned over one step.
## Dips and transitions press you down; crests unweight you. Never negative.
static func ground_load(t: SkaterTuning, n_old: Vector3, n_new: Vector3, travel: Vector3, speed: float, dt: float) -> float:
	var curve: float = -speed * (n_new - n_old).dot(travel) / maxf(dt, 0.0001)
	return maxf(t.gravity * n_new.dot(Vector3.UP) + curve, 0.0)


## Speed after the body moves by [param crouch_change] (positive = crouching,
## negative = standing up, in shares of pump_leg_travel) under the terrain's
## curve load [param curve_load] (m/s²: ground_load minus gravity's share;
## positive in dips, negative over crests). Gravity's share only lifts or
## lowers the hips, so on a steady slope nothing changes. Standing up while
## pressed into a dip, or crouching while unweighted over a crest, turns leg
## work into speed. That is pumping.
static func pump_speed(t: SkaterTuning, speed: float, crouch_change: float, curve_load: float) -> float:
	var work: float = -crouch_change * t.pump_leg_travel * curve_load * t.pump_efficiency
	return sqrt(maxf(speed * speed + 2.0 * work, 0.0))


## Pop speed for a jump charged for [param charge] (0..1).
static func pop_speed(t: SkaterTuning, charge: float) -> float:
	return lerpf(t.pop_min, t.pop_max, clampf(charge, 0.0, 1.0))


## Judges a landing. Returns a Dictionary with:
## "ok" (bool), "reason" (String), "angle_deg" (float: off the nearer of
## forwards or backwards), "impact" (float), "fakie" (bool: landed backwards).
static func judge_landing(t: SkaterTuning, heading: Vector3, velocity: Vector3, normal: Vector3) -> Dictionary:
	var impact: float = -velocity.dot(normal)
	var tangential: Vector3 = project_on_plane(velocity, normal)
	var angle_deg: float = 0.0
	var fakie: bool = false
	if tangential.length() > t.crash_land_angle_min_speed:
		var h: Vector3 = project_on_plane(heading, normal)
		if h.length() > 0.01:
			var raw: float = rad_to_deg(h.normalized().angle_to(tangential.normalized()))
			# Backwards is as good as forwards on inline skates: measure how far
			# off whichever line (toes or heels first) the skates are nearer.
			fakie = raw > 90.0
			angle_deg = 180.0 - raw if fakie else raw
	var out: Dictionary = {"ok": true, "reason": "", "angle_deg": angle_deg, "impact": impact, "fakie": fakie}
	if impact > t.crash_land_impact:
		out["ok"] = false
		out["reason"] = "Landed too hard"
	elif angle_deg > t.crash_land_angle_deg:
		out["ok"] = false
		out["reason"] = "Landed sideways"
	return out


## The bail message for hitting [param collider] at [param speed_ms]:
## "Hit a tree at 31 mph". Courses tag bodies with a "crash_name" meta;
## untagged ground (terrain faces) reads as the ground, anything else as an obstacle.
static func obstacle_crash_reason(collider: Object, speed_ms: float) -> String:
	var what: String = "an obstacle"
	if collider != null and collider.has_meta(&"crash_name"):
		what = String(collider.get_meta(&"crash_name"))
	elif collider is Node and String((collider as Node).name).begins_with("Ground_"):
		what = "a steep bank"
	return "Hit %s at %d mph" % [what, roundi(speed_ms * 2.2369)]


## Rail lock-on test. [param feet] is where the skates are, [param vel] the
## velocity, [param a] and [param b] the rail top's ends, [param dt] the step.
## Returns {"ok": bool, "s": 0..1 along a->b, "dir": +1 (toward b) or -1,
## "offset": signed sideways distance (m, + = right of travel)}.
static func grind_catch(t: SkaterTuning, feet: Vector3, vel: Vector3, a: Vector3, b: Vector3, dt: float) -> Dictionary:
	var no := {"ok": false, "s": 0.0, "dir": 1.0, "offset": 0.0}
	var ab: Vector3 = b - a
	var len2: float = ab.length_squared()
	if len2 < 0.01:
		return no
	var s: float = clampf((feet - a).dot(ab) / len2, 0.0, 1.0)
	var on: Vector3 = a + ab * s
	if s <= 0.0 or s >= 1.0:
		return no
	var flat_off := Vector3(feet.x - on.x, 0.0, feet.z - on.z)
	if flat_off.length() > t.grind_catch_radius:
		return no
	var rel_y: float = feet.y - on.y
	var next_rel_y: float = rel_y + vel.y * dt
	# Coming down onto it (or level with it): above or at the top now and
	# not climbing away, within the window.
	if rel_y > t.grind_catch_above or rel_y < -t.grind_catch_below or vel.y > 0.5:
		return no
	if next_rel_y > 0.05 and rel_y > 0.05:
		return no
	var flat_v := Vector3(vel.x, 0.0, vel.z)
	var flat_ab := Vector3(ab.x, 0.0, ab.z)
	if flat_v.length() < 0.5 or flat_ab.length() < 0.01:
		return no
	var ang: float = rad_to_deg(flat_v.angle_to(flat_ab))
	var dir: float = 1.0
	if ang > 90.0:
		ang = 180.0 - ang
		dir = -1.0
	if ang > t.grind_max_angle_deg:
		return no
	var travel: Vector3 = (flat_ab * dir).normalized()
	var right: Vector3 = travel.cross(Vector3.UP)
	return {"ok": true, "s": s, "dir": dir, "offset": flat_off.dot(right)}


## Speed along the rail after locking on: the part of the velocity along
## the rail is kept; the part across it is lost into the rail.
static func grind_entry_speed(vel: Vector3, rail_dir: Vector3) -> float:
	return maxf(vel.dot(rail_dir.normalized()), 0.0)


## One grind step: gravity along the rail (signed by its slope in the travel
## direction), rail friction and air drag. Returns the new speed (never below 0).
static func grind_speed_step(t: SkaterTuning, speed: float, travel: Vector3, dt: float) -> float:
	var d: Vector3 = travel.normalized()
	var a: float = -t.gravity * d.y - t.grind_friction * sqrt(maxf(1.0 - d.y * d.y, 0.0)) - t.drag * speed * speed
	return maxf(speed + a * dt, 0.0)


## Balance on the rail: 0 is centred, +/-1 is falling off (right/left).
## It grows away from centre on its own; steering against it brings it back.
static func grind_balance_step(t: SkaterTuning, balance: float, steer: float, dt: float) -> float:
	return balance + (t.grind_balance_instability * balance + t.grind_balance_control * steer) * dt


## Balance you start a grind with: the base wobble plus how far off-centre you
## caught the rail, leaning to that side.
static func grind_start_balance(t: SkaterTuning, offset: float) -> float:
	var side: float = 1.0 if offset >= 0.0 else -1.0
	return side * t.grind_balance_start + 0.5 * offset / maxf(t.grind_catch_radius, 0.01)
