extends Node2D

# Positions are continuous, including when the second crossing reverses gravity.
# Only a drop that actually hits a wet surface can produce a ring.
class Drop:
	var point: Vector2
	var ground: float
	var speed: float
	var slant: float
	var depth: float
	var opacity: float

class Ring:
	var point: Vector2
	var age := 0.0
	var life: float
	var radius: float
	var warmth: float

var extent := Vector2(1600, 720)
var on_title := false
var reverse := false
var elapsed := 0.0
var drops: Array[Drop] = []
var rings: Array[Ring] = []
var rng := RandomNumberGenerator.new()
var wind := -0.105
var bounds := Vector2.ZERO
var cached_still := false

func _ready() -> void:
	rng.seed = 317
	_populate()

func _populate() -> void:
	bounds = extent
	drops.clear()
	rings.clear()
	var count := clampi(roundi(extent.x * extent.y / 2750.0), 96, 422)
	for i in count:
		var drop := Drop.new()
		_reset(drop)
		drop.point.y = rng.randf_range(-18, drop.ground)
		drops.append(drop)

func _reset(drop: Drop) -> void:
	drop.depth = pow(rng.randf(), 1.6)
	drop.speed = lerpf(205, 615, drop.depth) * rng.randf_range(0.87, 1.12)
	drop.opacity = rng.randf_range(0.10, 0.20) + drop.depth * 0.13
	drop.slant = rng.randf_range(-0.026, 0.026)
	var floor_y := 0.79 if on_title else (0.71 if extent.x > 1000 else 0.74)
	drop.ground = lerpf(floor_y, 1.07, drop.depth) * extent.y + rng.randf_range(-9, 8)
	drop.point = Vector2(rng.randf() * extent.x, drop.ground if reverse else -18.0)

func _splash(point: Vector2) -> void:
	if point.y >= extent.y or (on_title and point.x < extent.x * 0.46):
		return
	if extent.x == 1600 and Rect2(375, 494, 386, 165).has_point(point):
		return
	if rings.size() >= 44 or rng.randf() > 0.39:
		return
	var ring := Ring.new()
	ring.point = point
	ring.life = rng.randf_range(0.32, 0.61)
	ring.radius = rng.randf_range(4.0, 11.5)
	ring.warmth = _lamp(point.x)
	rings.append(ring)

func _lamp(x: float) -> float:
	if on_title: return 0.0
	var light_x := 583.0 if GameManager.state.checkpoint_id == "park" else 144.0
	if extent.x == 1600:
		light_x = 230.0 if x < 488 else 766.0
	return 1.0 - smoothstep(12, 99, absf(x - light_x))

func _process(delta: float) -> void:
	if extent != bounds:
		_populate()
	if GameManager.still_mode:
		if not cached_still:
			cached_still = true
			queue_redraw()
		return
	cached_still = false
	elapsed += delta
	wind = -0.10 + 0.039 * sin(elapsed * 0.83) + 0.017 * sin(elapsed * 1.97)
	var step := -delta if reverse else delta
	for i in range(rings.size() - 1, -1, -1):
		rings[i].age += delta
		if rings[i].age >= rings[i].life or reverse:
			rings.remove_at(i)
	for d in drops:
		var dy := step * d.speed
		d.point += Vector2((wind + d.slant) * dy, dy)
		d.point.x = wrapf(d.point.x, 0, extent.x)
		if reverse and d.point.y < -18:
			_reset(d)
		elif not reverse and d.point.y >= d.ground:
			_splash(Vector2(d.point.x, d.ground))
			_reset(d)
	queue_redraw()

func _draw() -> void:
	var backwards := -1.0 if reverse else 1.0
	var cold := Color("#afd7e9") if not reverse else Color("#8ad5ff")
	var amber := Color("#ffe0b0")
	for d in drops:
		var alpha := d.opacity
		if on_title:
			alpha *= smoothstep(0.37, 0.74, d.point.x / extent.x) * 0.75
		if GameManager.still_mode:
			alpha *= 0.44
		if alpha < 0.01: continue
		var lamp := _lamp(d.point.x) * smoothstep(93, 340, d.point.y)
		var color := cold.lerp(amber, lamp * 0.75)
		var trail := Vector2(wind + d.slant, 1) * backwards * d.speed * 0.023
		var mid := d.point - trail * 0.52
		draw_line(d.point - trail, mid, Color(color, alpha * 0.42), 0.78, true)
		draw_line(mid, d.point, Color(color, alpha * (1.0 + lamp * 0.55)), 0.94, true)
	if reverse or GameManager.still_mode: return
	for ring in rings:
		var t := ring.age / ring.life
		var radius := 1.2 + ring.radius * (1.0 - (1.0 - t) * (1.0 - t))
		var tint := cold.lerp(amber, ring.warmth * 0.82)
		draw_set_transform(ring.point, 0, Vector2(1, 0.27))
		draw_arc(Vector2.ZERO, radius, 0, TAU, 18, Color(tint, 0.33 * (1.0 - t)), 1.3, true)
		if t < 0.38:
			draw_circle(Vector2(0, -9 * sin(t * 8)), 1.2, Color(tint, 0.35 * (1.0 - t / 0.38)))
	draw_set_transform(Vector2.ZERO)
