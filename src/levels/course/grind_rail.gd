class_name GrindRail
extends Node3D
## A grindable edge: a rail or the top edge of a ledge. The skater locks on
## when it comes down onto the line from [member a] to [member b] (world space,
## the top of the rail). Courses make these from "rail" and "ledge" features.

## Group every GrindRail joins, so the skater can find them.
const GROUP: StringName = &"grind_rail"

## One end of the rail's top line (world space).
var a: Vector3
## The other end of the rail's top line (world space).
var b: Vector3
## "rail" or "ledge"; shown in the grind HUD.
var kind: String = "rail"


## Makes a rail between [param from] and [param to] (world-space top line).
static func make(from: Vector3, to: Vector3, rail_kind: String = "rail") -> GrindRail:
	var r := GrindRail.new()
	r.a = from
	r.b = to
	r.kind = rail_kind
	r.add_to_group(GROUP)
	return r


## Distance (m) from [param p] to the rail's top line, for quick culling.
func distance_to(p: Vector3) -> float:
	var ab: Vector3 = b - a
	var s: float = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * s)
