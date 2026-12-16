class_name ShockWave
extends Node2D
## Fala uderzenia po ground poundzie: rozchodzi się po ziemi na boki i znika. Trafienia liczy player.gd.
## Węzeł ma włączone top_level, dlatego rysuje we współrzędnych świata.

## Po ilu sekundach fala znika.
@export var lifetime := 0.28
## Wysokość fali w stosunku do jej promienia.
@export var flatness := 0.55
@export var line_width := 9.0
@export var color := Color(1.0, 1.0, 1.0, 0.9)

var _radius := 0.0
var _left := 0.0


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	_left -= delta
	queue_redraw()


## Fala rusza z punktu origin na ziemi i dochodzi na odległość radius. angle to nachylenie ziemi.
func burst(origin: Vector2, radius: float, angle: float) -> void:
	position = origin
	rotation = angle
	_radius = radius
	_left = lifetime
	queue_redraw()


func _draw() -> void:
	if _left <= 0.0:
		return
	var life := _left / lifetime
	var reach := _radius * lerpf(1.0, 0.4, life ** 3) # Od razu szeroka, bo zabija natychmiast.
	var arc := PackedVector2Array()
	for i in 33:
		arc.append(Vector2.from_angle(PI + PI * i / 32.0) * Vector2(reach, reach * flatness))
	draw_colored_polygon(arc, Color(color, color.a * life * 0.25))
	draw_polyline(arc, Color(color, color.a * life), line_width * life + 1.0, true)
