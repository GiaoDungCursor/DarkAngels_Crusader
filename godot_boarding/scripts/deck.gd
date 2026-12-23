extends Node2D
## Shared occupancy data for rendering, collision, navigation and visibility.
const TILE = 64
const DIM = Vector2i(44, 25)
var cells: Dictionary = {}
var nav = AStarGrid2D.new()
var powered = false
var rooms = [Rect2i(2, 9, 8, 8), Rect2i(12, 8, 10, 10), Rect2i(15, 2, 7, 5), Rect2i(27, 7, 13, 12)]
var font = ThemeDB.fallback_font

func _init():
	for room in rooms:
		carve(room)
	carve(Rect2i(9, 12, 20, 3))
	carve(Rect2i(17, 5, 3, 6))
	for cell in [Vector2i(15, 11), Vector2i(15, 15), Vector2i(30, 10), Vector2i(30, 15), Vector2i(36, 10), Vector2i(36, 15)]:
		cells.erase(cell)
	nav.region = Rect2i(Vector2i.ZERO, DIM)
	nav.cell_size = Vector2(TILE, TILE)
	nav.offset = Vector2.ONE * TILE / 2
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	for x in DIM.x:
		for y in DIM.y:
			nav.set_point_solid(Vector2i(x, y), not cells.has(Vector2i(x, y)))

func carve(rect: Rect2i):
	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			cells[Vector2i(x, y)] = true

func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))

func walkable(p: Vector2, radius: float = 0) -> bool:
	for corner in [Vector2(-radius, -radius), Vector2(radius, -radius), Vector2(radius, radius), Vector2(-radius, radius)]:
		if not cells.has(cell_of(p + corner)):
			return false
	return true

func travel(p: Vector2, delta: Vector2) -> Vector2:
	var result = p
	if walkable(result + Vector2(delta.x, 0), 19):
		result.x += delta.x
	if walkable(result + Vector2(0, delta.y), 19):
		result.y += delta.y
	return result

func sight(a: Vector2, b: Vector2) -> bool:
	var steps = maxi(1, ceili(a.distance_to(b) / 12))
	for i in range(steps + 1):
		if not walkable(a.lerp(b, float(i) / steps)):
			return false
	return true

func path(a: Vector2, b: Vector2) -> PackedVector2Array:
	if not walkable(a) or not walkable(b):
		return PackedVector2Array()
	return nav.get_point_path(cell_of(a), cell_of(b))

func _draw():
	for cell in cells:
		var p = Vector2(cell) * TILE
		var floor_color = Color("263035") if (cell.x + cell.y) % 2 == 0 else Color("222b30")
		draw_rect(Rect2(p, Vector2.ONE * TILE), floor_color)
		draw_rect(Rect2(p + Vector2.ONE * 3, Vector2.ONE * 58), Color("364047"), false, 1)
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if cells.has(cell + d):
				continue
			var center = p + Vector2.ONE * TILE / 2 + Vector2(d) * 31
			var side = Vector2(-d.y, d.x) * 32
			draw_line(center - side + Vector2(4, 6), center + side + Vector2(4, 6), Color(0, 0, 0, 0.6), 14)
			draw_line(center - side, center + side, Color("536067"), 8)
			draw_line(center - side, center + side, Color("82908f"), 2)
			if (cell.x + cell.y) % 3 == 0:
				var light = Color("97d3bd") if powered else Color("ba6744")
				draw_circle(center, 30, Color(light, 0.05))
				draw_line(center - side * 0.3, center + side * 0.3, light, 4)
	for x in range(10, 28):
		var p = Vector2(x * TILE, 13 * TILE + 30)
		draw_line(p, p + Vector2(30, 0), Color("9a8355"), 3)
	for cell in [Vector2i(15, 11), Vector2i(15, 15), Vector2i(30, 10), Vector2i(30, 15), Vector2i(36, 10), Vector2i(36, 15)]:
		var rect = Rect2(Vector2(cell) * TILE, Vector2.ONE * TILE)
		draw_rect(rect.grow(-2), Color("111c1c"))
		draw_rect(rect.grow(-8), Color("586259"))
		draw_rect(rect.grow(-13), Color("36423c"))
		draw_line(rect.position + Vector2(14, 14), rect.end - Vector2(14, 14), Color("a69163"), 3)
	deck_label(Vector2(190, 1130), "01 / BREACH CHAMBER")
	deck_label(Vector2(820, 1210), "02 / TRANSIT NAVE")
	deck_label(Vector2(1000, 100), "03 / AUXILIARY REACTOR")
	deck_label(Vector2(1770, 1250), "04 / COMMAND SANCTUM")

func deck_label(p: Vector2, text: String):
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("647475"))
