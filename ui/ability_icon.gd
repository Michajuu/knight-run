class_name AbilityIcon
extends Node2D
## Okrągła ikonka umiejętności, która wyskakuje ze skrzyni (patrz ui/chest_screen.gd).

const RADIUS := 32.0
const RING_WIDTH := 5.0
const BACK_COLOR := Color(0.08, 0.1, 0.16)
const DASH_COLOR := Color(0.35, 0.8, 1.0)
const SLAM_COLOR := Color(1.0, 0.6, 0.2)
const SHIELD_COLOR := Color(0.85, 0.2, 0.25)
const SHIELD_RIM_COLOR := Color(1.0, 0.8, 0.2)

## Poziom, od którego działa umiejętność (patrz level/progress.gd).
var ability_level := 0:
	set(value):
		ability_level = value
		queue_redraw()


func _draw() -> void:
	match ability_level:
		Progress.DASH_LEVEL:
			_draw_badge(DASH_COLOR)
			draw_dash(self, DASH_COLOR)
		Progress.SLAM_LEVEL:
			_draw_badge(SLAM_COLOR)
			_draw_slam()
		Progress.PARRY_LEVEL:
			_draw_badge(SHIELD_RIM_COLOR)
			draw_colored_polygon(Shield.outline(Vector2(13.0, 18.0)), SHIELD_RIM_COLOR)
			draw_colored_polygon(Shield.outline(Vector2(9.5, 14.0)), SHIELD_COLOR)


func _draw_badge(color: Color) -> void:
	draw_circle(Vector2.ZERO, RADIUS, BACK_COLOR, true, -1.0, true)
	draw_arc(Vector2.ZERO, RADIUS - RING_WIDTH / 2.0 - 2.0, 0.0, TAU, 48, color, RING_WIDTH, true)


## Strzałka w prawo, za którą ciągną się smugi. Rysuje ją też ikonka cooldownu (ui/dash_icon.gd).
static func draw_dash(canvas: CanvasItem, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(1.0, -13.0), Vector2(19.0, 0.0), Vector2(1.0, 13.0)]), color)
	canvas.draw_line(Vector2(-13.0, -7.0), Vector2(-2.0, -7.0), color, 4.0)
	canvas.draw_line(Vector2(-18.0, 0.0), Vector2(-2.0, 0.0), color, 4.0)
	canvas.draw_line(Vector2(-13.0, 7.0), Vector2(-2.0, 7.0), color, 4.0)


## Strzałka w dół, która uderza w ziemię, i odpryski po bokach.
func _draw_slam() -> void:
	draw_rect(Rect2(-4.0, -19.0, 8.0, 14.0), SLAM_COLOR)
	draw_colored_polygon(PackedVector2Array([Vector2(-12.0, -6.0), Vector2(12.0, -6.0), Vector2(0.0, 9.0)]), SLAM_COLOR)
	draw_line(Vector2(-15.0, 14.0), Vector2(15.0, 14.0), SLAM_COLOR, 4.0)
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(11.0 * side, 8.0), Vector2(18.0 * side, 1.0), SLAM_COLOR, 3.0)
