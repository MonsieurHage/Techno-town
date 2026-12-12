class_name TitleBackdrop
extends Control
## Procedural menu backdrop: layered grid, orbits and scanning pulse.

var _time: float = 0.0
var _accent: Color = Color("#39e6ff")
var _accent_2: Color = Color("#ff4fd8")


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var size := get_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("#030a14"))
	var centre := size * 0.5
	for i in range(14):
		var t := float(i) / 13.0
		var y := t * size.y
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.12, 0.35, 0.5, 0.10 + t * 0.06), 1.0)
	for i in range(24):
		var x := float(i) / 23.0 * size.x
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.12, 0.35, 0.5, 0.06), 1.0)
	var base_radius := minf(size.x, size.y) * 0.26
	for i in range(4):
		var radius := base_radius + float(i) * 38.0 + sin(_time * 0.7 + float(i)) * 8.0
		draw_arc(centre, radius, 0, TAU, 96, Color(_accent.r, _accent.g, _accent.b, 0.16 - float(i) * 0.025), 2.0)
	var scan_angle := _time * 0.55
	var scan_point := centre + Vector2(cos(scan_angle), sin(scan_angle)) * base_radius * 1.8
	draw_line(centre, scan_point, Color(_accent_2.r, _accent_2.g, _accent_2.b, 0.35), 2.0)
	draw_circle(scan_point, 6.0, Color(_accent_2.r, _accent_2.g, _accent_2.b, 0.8))
	for i in range(18):
		var x := fmod(float(i) * 137.0 + _time * 18.0, size.x)
		var y := fmod(float(i) * 89.0 + _time * 7.0, size.y)
		draw_rect(Rect2(x, y, 2, 2), Color(_accent.r, _accent.g, _accent.b, 0.35))
