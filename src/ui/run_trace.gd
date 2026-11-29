class_name RunTrace
extends Control
## Top-down trace of this run's line against the best run's, on the finish
## screen (design/quick-specs/finish-line-trace-2026-11-29.md). Downhill runs
## left to right: start on the left, finish on the right. Paths are (x, z)
## world points; nothing about the course itself is drawn, so the trace shows
## only where you went, never where a line is.

const RUN_COLOR := Color(0.98, 0.62, 0.22)
const BEST_COLOR := Color(0.55, 0.8, 1.0, 0.85)
const MARGIN: float = 10.0

## This run, (x, z) per point.
var run_path := PackedVector2Array()
## The best run before this one, (x, z) per point; empty when there is none.
var best_path := PackedVector2Array()


## Maps world (x, z) paths into a box of [param size] with [param margin],
## one scale for both axes, downhill (-z) to the right and +x (right looking
## downhill) down the screen. Returns the paths in screen space, same order.
static func fit(paths: Array[PackedVector2Array], size: Vector2, margin: float) -> Array[PackedVector2Array]:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p: PackedVector2Array in paths:
		for w: Vector2 in p:
			var s := Vector2(-w.y, w.x)
			lo = lo.min(s)
			hi = hi.max(s)
	var out: Array[PackedVector2Array] = []
	if lo.x == INF:
		for p: PackedVector2Array in paths:
			out.append(PackedVector2Array())
		return out
	var span: Vector2 = (hi - lo).max(Vector2(1.0, 1.0))
	var avail: Vector2 = (size - Vector2(margin, margin) * 2.0).max(Vector2(1.0, 1.0))
	var k: float = minf(avail.x / span.x, avail.y / span.y)
	var offset: Vector2 = Vector2(margin, margin) + (avail - span * k) * 0.5
	for p: PackedVector2Array in paths:
		var q := PackedVector2Array()
		for w: Vector2 in p:
			q.append(offset + (Vector2(-w.y, w.x) - lo) * k)
		out.append(q)
	return out


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35))
	var both: Array[PackedVector2Array] = fit([best_path, run_path], size, MARGIN)
	if both[0].size() >= 2:
		draw_polyline(both[0], BEST_COLOR, 2.0, true)
	if both[1].size() >= 2:
		draw_polyline(both[1], RUN_COLOR, 3.0, true)
		draw_circle(both[1][0], 4.0, Color.WHITE)
		draw_circle(both[1][both[1].size() - 1], 4.0, RUN_COLOR)
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(8, size.y - 8), "Your line", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, RUN_COLOR)
	if both[0].size() >= 2:
		draw_string(font, Vector2(90, size.y - 8), "Best line", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, BEST_COLOR)
