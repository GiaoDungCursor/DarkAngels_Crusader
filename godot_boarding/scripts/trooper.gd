extends Node2D
var friendly = true
var callsign = "VARRO"
var hp = 100.0
var cooldown = 0.0
var rounds = 18
var reload_left = 0.0
var selected = false
var facing = 0.0
var order = "FOLLOW"
var goal = Vector2.ZERO
var route = PackedVector2Array()
var repath = 0.0
var flash = 0.0
var stride = 0.0
var moving = false

func _process(_delta):
	queue_redraw()

func _draw():
	if hp <= 0:
		draw_circle(Vector2(4, 7), 26, Color(0.12, 0.02, 0.02, 0.7))
		draw_rect(Rect2(-19, -10, 38, 20), Color("28392e") if friendly else Color("4b2929"))
		if friendly:
			draw_line(Vector2(-8, 0), Vector2(8, 0), Color("d8af70"), 3)
			draw_line(Vector2(0, -8), Vector2(0, 8), Color("d8af70"), 3)
		return
	draw_circle(Vector2(5, 10), 26, Color(0, 0, 0, 0.48))
	if selected:
		draw_arc(Vector2.ZERO, 33, 0, TAU, 40, Color("d1b57c"), 2, true)
	elif friendly:
		draw_arc(Vector2.ZERO, 29, 0, TAU, 32, Color("628f7b"), 1, true)
	draw_set_transform(Vector2.ZERO, facing)
	var armor = Color("315d48") if friendly else Color("8b423a")
	var trim = Color("c2a773") if friendly else Color("ab8679")
	var step = sin(stride) * 4 if moving else 0.0
	draw_rect(Rect2(-16 + step, -15, 23, 12), Color("111b18"))
	draw_rect(Rect2(-16 - step, 3, 23, 12), Color("111b18"))
	draw_rect(Rect2(-22, -12, 13, 24), Color("27312e"))
	draw_rect(Rect2(-13, -18, 28, 36), armor.darkened(0.2))
	draw_rect(Rect2(-8, -27, 24, 17), trim)
	draw_rect(Rect2(-6, -25, 20, 13), armor)
	draw_rect(Rect2(-8, 10, 24, 17), trim)
	draw_rect(Rect2(-6, 12, 20, 13), armor)
	draw_rect(Rect2(3, -8, 18, 16), armor.lightened(0.18))
	draw_line(Vector2(18, -6), Vector2(18, 6), Color("f28563"), 3)
	draw_rect(Rect2(11, 10, 28, 9), Color("111819"))
	draw_rect(Rect2(20, 9, 10, 3), trim)
	draw_line(Vector2(-1, -20), Vector2(9, -20), Color("e0d8bd"), 2)
	draw_line(Vector2(4, -25), Vector2(4, -15), Color("e0d8bd"), 2)
	if flash > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(39, 7), Vector2(58, 14), Vector2(39, 22), Vector2(46, 14)]), Color("ffda8d"))
		draw_circle(Vector2(42, 14), 32, Color(1, 0.65, 0.2, 0.08))
	draw_set_transform(Vector2.ZERO)
	if friendly or hp < 100:
		draw_rect(Rect2(-23, -40, 46, 4), Color("101719"))
		draw_rect(Rect2(-23, -40, 46 * maxf(hp, 0) / 100, 4), Color("88b394") if friendly else Color("d17a63"))
