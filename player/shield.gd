class_name Shield
extends Node2D
## Wygląd tarczy podczas parowania: wysuwa się przed gracza, a po udanym parowaniu błyska. Parowanie liczy player.gd.

@export var color := Color(0.85, 0.2, 0.25)
@export var rim_color := Color(1.0, 0.8, 0.2)
@export var flash_color := Color(1.0, 1.0, 1.0, 0.8)
@export var flash_radius := 70.0
@export var flash_time := 0.2
## Przez ile sekund tarcza się wysuwa.
@export var raise_time := 0.05

var _is_up := false
var _raised := 0.0
var _flash_left := 0.0


func _process(delta: float) -> void:
	if not _is_up and _flash_left <= 0.0:
		return
	_raised = minf(_raised + delta / raise_time, 1.0)
	_flash_left = maxf(_flash_left - delta, 0.0)
	queue_redraw()


func raise_up() -> void:
	_is_up = true
	_raised = 0.0
	queue_redraw()


func lower() -> void:
	_is_up = false
	queue_redraw()


func flash() -> void:
	_flash_left = flash_time
	queue_redraw()


func reset() -> void:
	_flash_left = 0.0
	lower()


func _draw() -> void:
	if _is_up:
		var width := lerpf(0.3, 1.0, _raised)
		draw_colored_polygon(_outline(Vector2(22.0 * width, 34.0)), rim_color)
		draw_colored_polygon(_outline(Vector2(16.0 * width, 27.0)), color)
	if _flash_left > 0.0:
		var life := _flash_left / flash_time
		draw_arc(Vector2.ZERO, flash_radius * (1.0 - life * 0.6), -PI / 2.0, PI / 2.0, 24,
				Color(flash_color, flash_color.a * life), 8.0 * life + 1.0, true)


## Klasyczna tarcza: prosta góra i szpic na dole. half to połowa szerokości i wysokości.
func _outline(half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y * 0.2),
		Vector2(half.x * 0.6, half.y * 0.65), Vector2(0.0, half.y), Vector2(-half.x * 0.6, half.y * 0.65),
		Vector2(-half.x, half.y * 0.2),
	])
