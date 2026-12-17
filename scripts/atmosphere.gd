extends Node2D

# Canvas-space effects share one cached light texture per location.
var clock := 0.0
var glow := GradientTexture2D.new()

func _ready() -> void:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0, 0.24, 0.56, 1])
	ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.54), Color(1, 1, 1, 0.14), Color.TRANSPARENT])
	glow.gradient = ramp
	glow.width = 128
	glow.height = 128
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1, 0.5)

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func light(center: Vector2, radius: Vector2, color: Color) -> void:
	draw_texture_rect(glow, Rect2(center - radius, radius * 2.0), false, color)

func glint(center: Vector2, tint: Color, radius := 7.0) -> void:
	var p := center.round()
	var length := roundf(radius * (0.72 + 0.28 * sin(clock * 3.0)))
	light(p, Vector2.ONE * radius * 3, Color(tint, 0.38))
	draw_line(p - Vector2.UP * length, p + Vector2.UP * length, tint, 2)
	draw_line(p - Vector2.RIGHT * length * 0.7, p + Vector2.RIGHT * length * 0.7, tint, 2)
	draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3, 3)), Color.WHITE)
