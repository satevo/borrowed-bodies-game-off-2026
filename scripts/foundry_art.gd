extends RefCounted

const INK = Color("0d1118")
const TEXT = Color("eee9dc")
const MUTED = Color("aeb9b6")
const GOLD = Color("e4bd7b")
const MINT = Color("91efd7")
const ALERT = Color("ffaf83")
const PALETTES = [
	[Color("1d3134"), Color("76ab9b")],
	[Color("272938"), Color("ad9cbb")],
	[Color("322928"), Color("c39372")],
	[Color("1d2f3b"), Color("89b8d7")],
	[Color("2f2331"), Color("d98fa8")],
]
const BODY_COLORS = {
	"brute": Color("df9b67"), "skitter": Color("87d3c4"),
	"shade": Color("c0a9e9"), "spirit": MINT,
}
const BODY_NAMES = {"brute": "BRUTE", "skitter": "SKITTER", "shade": "SHADE"}


static func tint(color: Color, alpha: float) -> Color:
	return Color(color, alpha)


static func polygon(d: CanvasItem, points: Array, color: Color):
	d.draw_colored_polygon(PackedVector2Array(points), color)


static func field(d: CanvasItem, area: Rect2, floor_color: Color, accent: Color):
	d.draw_rect(area, floor_color)
	var start_x = roundi(area.position.x)
	var start_y = roundi(area.position.y)
	for y in range(start_y, roundi(area.end.y), 48):
		var height = minf(47, area.end.y - y)
		var offset = 28 if ((y - start_y) % 96) != 0 else 0
		for x in range(start_x - offset, roundi(area.end.x), 56):
			var left = maxf(x, area.position.x)
			var right = minf(x + 55, area.end.x)
			if left >= right:
				continue
			var cell = Rect2(left, y, right - left, height)
			var bias = float(posmod(x * 7 + y * 11, 13)) / 12.0
			d.draw_rect(cell.grow(-0.5), tint(INK, 0.08 + 0.17 * bias))
			if cell.size.x > 9 and height > 9:
				d.draw_circle(cell.position + Vector2(5, 5), 1.0, tint(accent, 0.35))
				d.draw_line(cell.position + Vector2(8, height - 4), cell.position + Vector2(cell.size.x - 4, height - 4), tint(accent, 0.10))
	d.draw_rect(area, tint(accent, 0.6), false, 2)


static func panel(d: CanvasItem, rect: Rect2, accent: Color = GOLD):
	d.draw_rect(rect, Color("141c24"))
	d.draw_rect(rect, tint(accent, 0.53), false, 1)
	d.draw_rect(Rect2(rect.position, Vector2(3, rect.size.y)), tint(accent, 0.79))


static func room(d: CanvasItem, w):
	var colors: Array = PALETTES[w.level_index]
	var area: Rect2 = w.ARENA
	var accent: Color = colors[1]
	field(d, area, colors[0], accent)
	for x in range(56, 916, 156):
		var light = Vector2(x, area.position.y + 12)
		polygon(d, [light + Vector2(-12, 0), light + Vector2(12, 0),
			Vector2(minf(area.end.x, light.x + 44), light.y + 76),
			Vector2(maxf(area.position.x, light.x - 44), light.y + 76)], tint(accent, 0.055))
		d.draw_rect(Rect2(light + Vector2(-12, -5), Vector2(24, 3)), tint(accent, 0.65))
	for wall in w.room.walls:
		d.draw_rect(wall, Color("11161e"))
		d.draw_rect(wall.grow(-3.0), Color("252c37"))
		d.draw_rect(wall, tint(accent, 0.68), false, 1.5)
		d.draw_line(wall.position + Vector2(4, 4), Vector2(wall.end.x - 4, wall.position.y + 4), tint(accent, 0.35), 2)
		for x in range(roundi(wall.position.x) + 10, roundi(wall.end.x) - 5, 35):
			d.draw_line(Vector2(x, wall.position.y + 10), Vector2(x, wall.end.y - 7), tint(INK, 0.42), 2)
	for gate in w.closed_gates:
		d.draw_rect(gate, Color("251b18"))
		d.draw_rect(gate.grow(-3.0), Color("5b3f2e"))
		d.draw_rect(gate, GOLD, false, 2)
		for y in range(roundi(gate.position.y) + 10, roundi(gate.end.y) - 10, 22):
			var left = Vector2(gate.position.x + 5, y)
			var right = Vector2(gate.end.x - 5, y)
			d.draw_polyline(PackedVector2Array([left, Vector2(gate.get_center().x, y + 7), right]), tint(GOLD, 0.78), 2, true)
	for trench in w.room.trenches:
		d.draw_rect(trench, Color("080c17"))
		for offset in [2.0, 6.0, 10.0]:
			d.draw_rect(trench.grow(-offset), tint(Color("536da9"), 0.40 - offset / 30), false, 1)
		for y in range(roundi(trench.position.y) + 12, roundi(trench.end.y) - 7, 26):
			var center = Vector2(trench.get_center().x, y)
			d.draw_line(center + Vector2(-12, 7), center + Vector2(10, -5), Color("242b46"), 2)
		d.draw_rect(trench, Color("849cce"), false, 2)
	var exit_zone: Rect2 = w.EXIT
	d.draw_rect(exit_zone.grow(5), tint(MINT, 0.16))
	d.draw_rect(exit_zone, Color("214441"))
	d.draw_rect(exit_zone, MINT, false, 2)
	for y in range(roundi(exit_zone.position.y) + 12, roundi(exit_zone.end.y) - 6, 20):
		var p = Vector2(exit_zone.position.x + 14, y)
		d.draw_polyline(PackedVector2Array([p, p + Vector2(9, 5), p + Vector2(0, 10)]), tint(MINT, 0.65), 2, true)


static func actor(d: CanvasItem, position: Vector2, kind: String, zoom = 1.0, opacity = 1.0):
	var primary: Color = BODY_COLORS[kind]
	var glow = tint(primary, 0.16 * opacity)
	var deep = tint(INK, opacity)
	var base = tint(primary.darkened(0.22), opacity)
	var rim = tint(primary, opacity)
	var bright = tint(primary.lightened(0.42), opacity)
	d.draw_set_transform(position, 0.0, Vector2(zoom, zoom))
	d.draw_circle(Vector2(0, 3), 21.0, glow)
	match kind:
		"brute":
			polygon(d, [Vector2(-18, -14), Vector2(18, -14), Vector2(20, 10),
				Vector2(13, 17), Vector2(-13, 17), Vector2(-20, 10)], deep)
			d.draw_rect(Rect2(-14, -15, 28, 30), base)
			for side in [-1, 1]:
				d.draw_rect(Rect2(side * 13 - 4, -11, 8, 18), rim)
				d.draw_line(Vector2(side * 11, 12), Vector2(side * 11, -11), deep, 3)
			d.draw_rect(Rect2(-8, -13, 16, 13), deep)
			d.draw_line(Vector2(-5, -7), Vector2(5, -7), bright, 2)
			d.draw_line(Vector2(-5, 5), Vector2(5, 5), rim, 2)
		"skitter":
			polygon(d, [Vector2(0, -21), Vector2(20, 11), Vector2(13, 15), Vector2(-13, 15), Vector2(-20, 11)], deep)
			for side in [-1, 1]:
				d.draw_polyline(PackedVector2Array([Vector2(side * 4, 1), Vector2(side * 15, -3),
					Vector2(side * 19, 12)]), rim, 2, true)
			polygon(d, [Vector2(0, -18), Vector2(12, 10), Vector2(0, 15), Vector2(-12, 10)], base)
			d.draw_polyline(PackedVector2Array([Vector2(-5, 6), Vector2(0, -10), Vector2(5, 6)]), bright, 2, true)
		"shade":
			polygon(d, [Vector2(0, -21), Vector2(17, 0), Vector2(0, 21), Vector2(-17, 0)], deep)
			polygon(d, [Vector2(0, -18), Vector2(14, 0), Vector2(0, 17), Vector2(-14, 0)], base)
			polygon(d, [Vector2(0, -13), Vector2(7, 0), Vector2(0, 10), Vector2(-7, 0)], deep)
			d.draw_line(Vector2(-5, 0), Vector2(5, 0), bright, 2)
		"spirit":
			d.draw_arc(Vector2.ZERO, 15, -2.7, 2.7, 33, rim, 2.5, true)
			d.draw_arc(Vector2.ZERO, 9, 0.7, 5.9, 28, base, 2, true)
			d.draw_circle(Vector2.ZERO, 4, bright, true, -1, true)
	d.draw_set_transform(Vector2.ZERO)
