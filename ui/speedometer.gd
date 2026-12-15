class_name Speedometer
extends Control
## Prędkościomierz: pokazuje prędkość biegu gracza (Player.speed), od minimalnej w górę.
## Wskazówka na czerwonym początku skali: następne uderzenie w ścianę zabija.

const START_ANGLE := deg_to_rad(135.0)
const SWEEP := deg_to_rad(270.0)
const DANGER_SWEEP := deg_to_rad(14.0)
const ARC_WIDTH := 8.0

const BACK_COLOR := Color(0.08, 0.1, 0.16, 0.85)
const DIAL_COLOR := Color(0.85, 0.85, 0.9)
const DANGER_COLOR := Color(1.0, 0.3, 0.3)
const NEEDLE_COLOR := Color(1.0, 0.8, 0.2)

## Prędkość na końcu skali (px/s). Przy większej wskazówka stoi na końcu.
@export var max_speed := 1000.0
## Co ile px/s rysować kreskę na skali.
@export var tick_step := 100.0
## Jak szybko wskazówka dogania prawdziwą prędkość.
@export var needle_response := 12.0

var player: Player

var _shown_speed := 0.0


func _process(delta: float) -> void:
	if player == null:
		return
	_shown_speed = lerpf(_shown_speed, player.speed, 1.0 - exp(-needle_response * delta))
	queue_redraw()


func _draw() -> void:
	if player == null:
		return
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0
	var arc_radius := radius - 12.0
	var in_danger := player.speed <= player.min_speed

	draw_circle(center, radius, BACK_COLOR, true, -1.0, true)
	draw_arc(center, arc_radius, START_ANGLE + DANGER_SWEEP, START_ANGLE + SWEEP, 48, DIAL_COLOR, ARC_WIDTH, true)
	draw_arc(center, arc_radius, START_ANGLE, START_ANGLE + DANGER_SWEEP, 16, DANGER_COLOR, ARC_WIDTH, true)

	for i in int((max_speed - player.min_speed) / tick_step) + 1:
		var tick := Vector2.from_angle(_angle(player.min_speed + i * tick_step))
		draw_line(center + tick * (arc_radius - 16.0), center + tick * (arc_radius - 6.0), DIAL_COLOR, 2.0, true)

	var needle := Vector2.from_angle(_angle(_shown_speed))
	draw_line(center, center + needle * (arc_radius - 18.0), NEEDLE_COLOR, 4.0, true)
	draw_circle(center, 7.0, NEEDLE_COLOR, true, -1.0, true)

	draw_string(get_theme_default_font(), Vector2(0.0, center.y + radius * 0.68), str(roundi(player.speed)),
			HORIZONTAL_ALIGNMENT_CENTER, size.x, 26, DANGER_COLOR if in_danger else DIAL_COLOR)


func _angle(speed: float) -> float:
	return START_ANGLE + SWEEP * clampf(inverse_lerp(player.min_speed, max_speed, speed), 0.0, 1.0)
