class_name Speedometer
extends Control
## Prędkościomierz: strzałki ">>>>" wypełniające się od lewej wraz z prędkością biegu (Player.speed).
## Pusto = prędkość minimalna, wszystkie pełne = maksymalna. Kolory idą od zielonego do czerwonego.
## Czerwona liczba pod spodem: następne uderzenie w ścianę albo wroga zabija.

const EMPTY_COLOR := Color(0.08, 0.1, 0.16, 0.7)
const TEXT_COLOR := Color(0.85, 0.85, 0.9)
const DANGER_COLOR := Color(1.0, 0.3, 0.3)

## Kolory kolejnych strzałek. Ile kolorów, tyle strzałek.
@export var colors: Array[Color] = [
	Color(0.3, 0.85, 0.35),
	Color(1.0, 0.85, 0.2),
	Color(1.0, 0.55, 0.15),
	Color(0.95, 0.2, 0.2),
]
## Wymiary strzałki: grubość ramienia (w poziomie), wysunięcie czubka i wysokość (px).
@export var thickness := 26.0
@export var tip := 24.0
@export var height := 48.0
## Odstęp między strzałkami (px).
@export var gap := 8.0
## Jak szybko wypełnienie dogania prawdziwą prędkość.
@export var response := 12.0

var player: Player

var _shown_speed := 0.0


func _process(delta: float) -> void:
	if player == null:
		return
	_shown_speed = lerpf(_shown_speed, player.speed, 1.0 - exp(-response * delta))
	queue_redraw()


func _draw() -> void:
	if player == null:
		return
	var filled := inverse_lerp(player.min_speed, player.max_speed, _shown_speed) * colors.size()
	for i in colors.size():
		var x := i * (thickness + gap)
		_draw_chevron(x, thickness, EMPTY_COLOR)
		_draw_chevron(x, thickness * clampf(filled - i, 0.0, 1.0), colors[i])

	draw_string(get_theme_default_font(), Vector2(0.0, height + 28.0), str(roundi(player.speed)),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 26, DANGER_COLOR if player.would_wall_kill() else TEXT_COLOR)


## Rysuje ">" o podanej grubości, z lewą krawędzią w x.
func _draw_chevron(x: float, width: float, color: Color) -> void:
	# Wielokąta o zerowej grubości nie da się narysować.
	if width < 0.5:
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(x, 0.0),
		Vector2(x + width, 0.0),
		Vector2(x + width + tip, height / 2.0),
		Vector2(x + width, height),
		Vector2(x, height),
		Vector2(x + tip, height / 2.0),
	]), color)
