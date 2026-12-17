extends Node2D

# Hand-pixeled parts share an 18-column grid. The origin is between the feet.
# The three silhouettes face the viewer, away, and right. Left mirrors right.
const ROOM_SCALE := 1.75
const STREET_SCALE := 1.4
const COLORS := {
	"#": "080f1d", "n": "101e30", "b": "192e46", "c": "29425b", "d": "46607a",
	"l": "8195a1", "h": "111623", "w": "252a39", "t": "434051", "a": "9c604d",
	"s": "cb8962", "p": "eab481", "i": "f8d69a", "r": "672333", "o": "b73832",
	"f": "e45a39", "g": "f7ba67", "x": "372633", "k": "2c3447"
}
const HAIR := [
	".......#...##.....",
	"......#w###w#.....",
	"....##twttwww##...",
	"...#ttwwwtwhhh#...",
	"..#twwwtwwhhhhh##.",
	"..#wwhwwhhhhhh#...",
	".#wwhhhhwhhhhhh#..",
	"..#hhwhhhhhhwhh#..",
]
const FRONT := [
	"..#hhhhhswhhswh#..",
	"..#hwhsspashap#...",
	"..#hhsaapsssap#...",
	"..#ahp##pss##p#...",
	"...#as##pps##s#...",
	"....#sspssspps#...",
	".....#asspssa#....",
	"......#xaasa#.....",
]
const BACK := [
	"..#hhhhhhhhhhwh#..",
	"..#hhhhhhhhhwh#...",
	"..#hwhhhhhhhhh#...",
	"..#hhhhhwhhhhh#...",
	"...#hhhhhwhhh#....",
	"....#hh#hhhh##....",
	".....##hh#h#x#....",
	"......#x##xx#.....",
]
const PROFILE := [
	"..#hhhhhhwhhwhh#..",
	"..#hhhhhhwhspph#..",
	"..#hhhhhhspsap#...",
	"...#hhhahpps#p#...",
	"...#hhhaspss#pi#..",
	"....#hhhassppp#...",
	".....#hhxasssp#...",
	"......#xxaaas#....",
]
const COAT := [
	".....#ddbbccc#....",
	"...#dcbbbcbbcd#...",
	"..#lcbbbncnbbccl#.",
	"..#cdbbnnbgnbcdc#.",
	"..#bcbnbnbbnbcbc#.",
	"..#bcbnbnbbnbcbc#.",
	"..#bcnnbnbgnbccb#.",
	"..#bcnnbnbbnbccn#.",
	"...#bnnbnbbncbn#..",
	"...#bnnnnbgncbb#..",
	"...#bcbnnbbnbcc#..",
	"...#cnnnbbbnncb#..",
	"...#bnnnbbbnncb#..",
	"..#bnnnnnbgnnnb#..",
	"..#bnnnnnbbnnbbc#.",
	"..#cnnnb#nnnnnbc#.",
	".#dbnnn###nnnnnb#.",
	"..#####...######..",
]
const COAT_BACK := [
	".....#dcccbdd#....",
	"...#dcbbbbbbcd#...",
	"..#lcbbbbbbbbccl#.",
	"..#cdbbcbbcbbcdc#.",
	"..#bcbbccdccbbbc#.",
	"..#bcbbbbbbbbcbc#.",
	"..#bcbnnnbbnbccb#.",
	"..#bcbnnnbbnbccn#.",
	"...#bnnnnbbncbn#..",
	"...#cnnnbbbbccb#..",
	"...#bcccccccccb#..",
	"...#bnnnnbbnnbb#..",
	"...#bnnnnbbnnbb#..",
	"..#bnnnnnbbnnbbc#.",
	"..#bnnnnnnbnnnbc#.",
	"..#cnnnn#nnnnnnc#.",
	".#dbnnn###nnnnnb#.",
	"..#####...######..",
]
const COAT_SIDE := [
	".....#lccbbbc#....",
	"....#cccbnbcbd#...",
	"....#cbbnnnbcb#...",
	"....#bbnnnnncc#...",
	"....#bbnnnnbbb#...",
	"....#bbnnnnbbg#...",
	"....#bnnnnnbbb#...",
	"....#bnnnnnbbb#...",
	"....#bnnnnnbbg#...",
	"....#bnnnnnbbb#...",
	"....#bbccbbbbb#...",
	"....#bnnnnnncb#...",
	"...#cbnnnnnncb#...",
	"...#bbnnnnnnbb#...",
	"...#bnnnnnnbbb#...",
	"..#cbnnnnnnbbc#...",
	".#dbnnnnnnbbbc#...",
	"..############....",
]
const SCARF := [
	"....#roooooff#....",
	"...#ofrrroofff#...",
	"...#rroffffoor#...",
	"....#rooorrro#....",
	".....#######......",
]
const HOOD := [
	"......######......",
	".....#ccbbbc#.....",
	"....#dbbbbbbc#....",
	"...#dbnnnnbbbc#...",
	"...#cbbnnnnbbc#...",
	"..#dcbnnnnnnbbc#..",
	"..#bbnn####nnbc#..",
	"..#bn########nb#..",
	".#cb##########bc#.",
	".#bb##########bb#.",
	".#bn##########nb#.",
	".#bn##########nb#.",
	".#bn###xx#####nb#.",
	".#cb####xxxx#nnb#.",
	"..#cnn######nnb#..",
	"...#bbnnnnnnbb#...",
]
var stranger := false
var wet_street := false
var facing := Vector2.DOWN
var phase := 0.0
var moving := false
var gesture := false
var elapsed := 0.0
var heads: Array[Texture2D] = []
var coats: Array[Texture2D] = []
var scarf: Texture2D

func _ready() -> void:
	scale = Vector2.ONE * (STREET_SCALE if wet_street or stranger else ROOM_SCALE)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for face in [FRONT, BACK, PROFILE]:
		heads.append(_pixels(HOOD if stranger else HAIR + face))
	for coat in [COAT, COAT_BACK, COAT_SIDE]:
		coats.append(_pixels(coat))
	scarf = _pixels(SCARF)

func _pixels(rows: Array) -> Texture2D:
	var image := Image.create(18, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			var code: String = rows[y][x]
			if code != ".":
				image.set_pixel(x, y, Color(COLORS[code]))
	return ImageTexture.create_from_image(image)

func _process(delta: float) -> void:
	elapsed += delta
	if moving:
		phase += delta * 12.5
	else:
		phase = 0
	queue_redraw()

func _draw() -> void:
	var view := 2 if absf(facing.x) > absf(facing.y) else (1 if facing.y < 0 else 0)
	var flip := -1.0 if facing.x < 0 and view == 2 else 1.0
	var stride := roundf(sin(phase) * 3.0)
	var bob := roundf(absf(sin(phase))) if moving else roundf(0.5 + sin(elapsed * 2.5) * 0.5)
	if wet_street and not stranger:
		# The rain breaks the reflected silhouette into dark bands at the feet.
		draw_set_transform(Vector2(0, 4), 0, Vector2(flip * 2.0, -1.26))
		draw_texture(coats[view], Vector2(-9, -27), Color(0.45, 0.58, 0.78, 0.32))
		draw_texture(heads[view], Vector2(-9, -43), Color(0.46, 0.60, 0.75, 0.25))
		draw_texture(scarf, Vector2(-9, -29), Color(0.8, 0.6, 0.6, 0.36))
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.29))
	draw_circle(Vector2.ZERO, 22, Color("#030912", 0.57))
	draw_set_transform(Vector2.ZERO, 0, Vector2(2 * flip, 2))
	for side in [-1, 1]:
		var foot_x := float(side) * (1.5 if view == 2 else 3.0)
		var foot_y := -2.0
		var knee_x := roundf(foot_x * 0.6) + (1 if view == 2 else 0)
		var knee_y := -7.0
		if moving:
			var leg_phase := sin(phase + (PI if side == 1 else 0.0))
			var advance := roundf(leg_phase * 2.0)
			var lift := roundf(maxf(0.0, leg_phase) * 2.0)
			if view == 2:
				foot_x += advance
				knee_x = roundf(foot_x * 0.6) + 1
				knee_y -= lift * 0.45
			else:
				var forward_y := -1.0 if view == 1 else 1.0
				foot_y += forward_y * advance * 0.75 - lift
				knee_y += forward_y * advance * 0.4 - lift * 0.45
		var hip := Vector2(side * 2, -13)
		var knee := Vector2(knee_x, knee_y)
		var foot := Vector2(roundf(foot_x), roundf(foot_y))
		var leg := PackedVector2Array([hip, knee, foot])
		draw_polyline(leg, Color("#060e19"), 5)
		draw_polyline(leg, Color("#293850") if side == 1 else Color("#1c293d"), 3)
		draw_rect(Rect2(foot + Vector2(-2, -1), Vector2(6 if view == 2 else 5, 3)), Color("#080c16"))
		draw_rect(Rect2(foot, Vector2(3, 1)), Color("#685458"))
	var collar := Vector2(-9, -28 - bob)
	draw_texture(coats[view], collar)
	if view == 2 and not stranger:
		var arm := PackedVector2Array([Vector2(0, -25 - bob), Vector2(-stride * 0.5, -20), Vector2(-stride, -15)])
		draw_polyline(arm, Color("#091423"), 6)
		draw_polyline(arm, Color("#294157"), 4)
		draw_rect(Rect2(-stride - 1, -15, 3, 2), Color("#b7775c"))
	elif not stranger:
		for side in [-1, 1]:
			var hand := Vector2(side * 7, -15 + roundf(stride * side * 0.45))
			draw_line(Vector2(side * 6, -24 - bob), hand, Color("#101f33"), 4)
			draw_line(Vector2(side * 7, -24 - bob), hand, Color("#354f67"), 2)
			draw_rect(Rect2(hand - Vector2(1, 0), Vector2(2, 2)), Color("#d2946b"))
	if gesture:
		draw_line(Vector2(5, -23), Vector2(11, -20), Color("#314459"), 4)
		draw_rect(Rect2(10, -21, 3, 3), Color("#df9e74"))
	var head := Vector2(-9, -45 - bob)
	draw_texture(heads[view], head)
	if stranger:
		return
	if view == 0 and fmod(elapsed, 4.7) < 0.12:
		for eye in [-3, 2]:
			draw_rect(Rect2(eye, head.y + 11, 2, 2), Color("#cb8962"))
			draw_rect(Rect2(eye, head.y + 12, 2, 1), Color("#372633"))
	var tail := PackedVector2Array([Vector2(-4, -28 - bob), Vector2(-8, -27 - bob), Vector2(-11, -26 + roundf(sin(elapsed * 4))), Vector2(-14 if moving or wet_street else -11, -25 + roundf(sin(elapsed * 4 - 1.0) * 2))])
	draw_polyline(tail, Color("#671f2a"), 3)
	draw_polyline(tail, Color("#e55332"), 1)
	draw_texture(scarf, collar + Vector2(0, -3))
