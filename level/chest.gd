class_name Chest
extends Node2D
## Skrzynia z nową umiejętnością, tylko rysunek. Stoi na mecie, a potem rośnie na środku ekranu (patrz ui/chest_screen.gd).
## Punkt (0, 0) to środek jej spodu.

const SIZE := Vector2(96.0, 72.0)
const LID_HEIGHT := 28.0

const FRAME_COLOR := Color(0.08, 0.1, 0.16)
const WOOD_COLOR := Color(0.62, 0.36, 0.16)
const LID_COLOR := Color(0.72, 0.44, 0.2)
const METAL_COLOR := Color(1.0, 0.8, 0.2)
const GLOW_COLOR := Color(1.0, 0.95, 0.7)

## 0 = zamknięta, 1 = wieko całkiem odskoczyło.
var opening := 0.0:
	set(value):
		opening = value
		queue_redraw()


func _draw() -> void:
	var half := SIZE.x / 2.0
	var rim := LID_HEIGHT - SIZE.y # Górna krawędź skrzyni, na której leży wieko.
	if opening > 0.0:
		var top := rim - 46.0 * opening
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half + 6.0, rim), Vector2(-half - 12.0 * opening, top), Vector2(half + 12.0 * opening, top), Vector2(half - 6.0, rim),
		]), Color(GLOW_COLOR, 0.85))

	_draw_box(Rect2(-half, rim, SIZE.x, -rim), WOOD_COLOR)

	draw_set_transform(Vector2(0.0, rim - 38.0 * opening), -0.2 * opening)
	_draw_box(Rect2(-half, -LID_HEIGHT, SIZE.x, LID_HEIGHT), LID_COLOR)
	draw_rect(Rect2(-11.0, -10.0, 22.0, 22.0), FRAME_COLOR)
	draw_rect(Rect2(-8.0, -7.0, 16.0, 16.0), METAL_COLOR)
	draw_rect(Rect2(-2.0, -2.0, 4.0, 8.0), FRAME_COLOR)


## Deski w ciemnej ramce, z dwoma okuciami.
func _draw_box(box: Rect2, color: Color) -> void:
	draw_rect(box, FRAME_COLOR)
	draw_rect(box.grow(-4.0), color)
	for x: float in [box.position.x + 14.0, box.end.x - 24.0]:
		draw_rect(Rect2(x, box.position.y + 4.0, 10.0, box.size.y - 8.0), METAL_COLOR)
