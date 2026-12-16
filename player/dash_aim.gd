class_name DashAim
extends Node2D
## Celownik dasha: przerywana linia do miejsca trafienia i znacznik na wrogu. Trasę liczy player.gd.
## Węzeł ma włączone top_level, dlatego rysuje we współrzędnych świata.

@export var dash_length := 16.0
@export var gap_length := 12.0
@export var line_width := 4.0
@export var line_color := Color(1.0, 1.0, 1.0, 0.85)
@export var reticle_radius := 46.0
@export var reticle_color := Color(1.0, 0.35, 0.3)

var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _target := Vector2.ZERO


func _ready() -> void:
	hide()


## Linia biegnie od from do to, a znacznik jest w punkcie target.
func show_aim(from: Vector2, to: Vector2, target: Vector2) -> void:
	_from = from
	_to = to
	_target = target
	show()
	queue_redraw()


func _draw() -> void:
	# Kreski liczymy od wroga, żeby stały w miejscu, gdy gracz się zbliża.
	var forward := _from.direction_to(_to)
	var end := _from.distance_to(_to)
	while end > 0.0:
		var start := maxf(end - dash_length, 0.0)
		draw_line(_from + forward * start, _from + forward * end, line_color, line_width, true)
		end = start - gap_length

	draw_arc(_target, reticle_radius, 0.0, TAU, 48, reticle_color, 4.0, true)
	for i in 4:
		var direction := Vector2.from_angle(i * PI / 2.0)
		draw_line(_target + direction * (reticle_radius - 12.0), _target + direction * (reticle_radius + 12.0), reticle_color, 4.0, true)
