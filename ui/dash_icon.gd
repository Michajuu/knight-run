class_name DashIcon
extends Control
## Ikonka dasha: pierścień wypełnia się w czasie cooldownu (Player.dash_charge()).
## Nie ma jej, dopóki dash jest zablokowany. Pełny, jasny i ze świecącą strzałką = dash gotowy. W tej chwili ikonka na moment rośnie.

const BACK_COLOR := Color(0.08, 0.1, 0.16, 0.7)
const WAIT_COLOR := Color(0.5, 0.53, 0.62)

@export var ready_color := Color(0.35, 0.8, 1.0)
@export var ring_width := 6.0
## O ile rośnie ikonka, gdy dash znowu jest gotowy, i przez ile sekund wraca do zwykłego rozmiaru.
@export var pop_scale := 0.3
@export var pop_time := 0.25

var player: Player

var _charge := 1.0
var _pop_left := 0.0


func _process(delta: float) -> void:
	if player == null:
		return
	visible = player.can_dash()
	var charge := player.dash_charge()
	if charge >= 1.0 and _charge < 1.0:
		_pop_left = pop_time
	_pop_left = maxf(_pop_left - delta, 0.0)
	_charge = charge
	queue_redraw()


func _draw() -> void:
	var radius := size.x / 2.0
	draw_set_transform(size / 2.0, 0.0, Vector2.ONE * (1.0 + pop_scale * _pop_left / pop_time))
	draw_circle(Vector2.ZERO, radius, BACK_COLOR, true, -1.0, true)
	var color := ready_color if _charge >= 1.0 else WAIT_COLOR
	if _charge > 0.0:
		# Od góry, zgodnie z ruchem wskazówek zegara.
		draw_arc(Vector2.ZERO, radius - ring_width / 2.0, -PI / 2.0, -PI / 2.0 + TAU * _charge, 48, color, ring_width, true)
	_draw_symbol(color)


## Strzałka w prawo, za którą ciągną się smugi.
func _draw_symbol(color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(1.0, -13.0), Vector2(19.0, 0.0), Vector2(1.0, 13.0)]), color)
	draw_line(Vector2(-13.0, -7.0), Vector2(-2.0, -7.0), color, 4.0)
	draw_line(Vector2(-18.0, 0.0), Vector2(-2.0, 0.0), color, 4.0)
	draw_line(Vector2(-13.0, 7.0), Vector2(-2.0, 7.0), color, 4.0)
