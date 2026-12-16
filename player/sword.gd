class_name Sword
extends Node2D
## Wygląd zamachu mieczem: ostrze i ślad za nim. Trafienia liczy player.gd.

## Kąt ostrza na początku i na końcu zamachu (stopnie, 0 = prosto przed siebie, minus = w górę).
@export var start_angle := -100.0
@export var end_angle := 50.0
## Jak głęboko ostrze może wejść w podłogę (px). Nisko, np. przy kucaniu w locie, zamach kończy się przez to wcześniej.
@export var floor_depth := 20.0
@export var blade_width := 9.0
@export var blade_color := Color(0.92, 0.95, 1.0)
@export var hilt_color := Color(1.0, 0.8, 0.2)
@export var trail_color := Color(1.0, 1.0, 1.0, 0.35)

## Odległość końca ostrza od ręki (px).
var length := 90.0

var _progress := 0.0


func _ready() -> void:
	hide()


## progress: 0 = początek zamachu, 1 = koniec.
func show_swing(progress: float) -> void:
	_progress = progress
	show()
	queue_redraw()


func _draw() -> void:
	var from := deg_to_rad(start_angle)
	# Podłoga jest na wysokości 0 gracza, a miecz na wysokości ręki.
	var floor_angle := asin(clampf((floor_depth - position.y) / length, 0.0, 1.0))
	var to := lerpf(from, minf(deg_to_rad(end_angle), floor_angle), _progress)
	if to - from > 0.05:
		var trail := PackedVector2Array()
		for i in 13:
			trail.append(Vector2.from_angle(lerpf(from, to, i / 12.0)) * length)
		for i in 13:
			# Ślad zwęża się do zera tam, gdzie zamach się zaczął.
			var t := 1.0 - i / 12.0
			trail.append(Vector2.from_angle(lerpf(from, to, t)) * length * (1.0 - 0.5 * t - 0.01))
		draw_colored_polygon(trail, trail_color)

	var blade := Vector2.from_angle(to)
	var side := blade.orthogonal() * blade_width / 2.0
	draw_colored_polygon(PackedVector2Array([
		blade * 14.0 - side, blade * (length - 12.0) - side, blade * length,
		blade * (length - 12.0) + side, blade * 14.0 + side,
	]), blade_color)
	draw_line(blade * 14.0 - side * 2.6, blade * 14.0 + side * 2.6, hilt_color, 6.0)
	draw_line(Vector2.ZERO, blade * 14.0, hilt_color, 6.0)
