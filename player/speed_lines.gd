class_name SpeedLines
extends Node2D
## Białe paski za graczem. Zostają w miejscu i szybko znikają, więc im szybciej, tym lepiej je widać.
## Węzeł ma włączone top_level, dlatego rysuje we współrzędnych świata.

## Prędkość, od której pojawiają się paski (px/s). Liczy się bieg razem ze spadaniem.
@export var min_velocity := 650.0
## Prędkość, przy której pasków jest najwięcej i są najdłuższe (px/s).
@export var full_velocity := 1200.0
## Ile pasków na sekundę powstaje przy full_velocity.
@export var max_rate := 70.0
@export var min_length := 40.0
@export var max_length := 130.0
@export var line_width := 3.0
## Po ilu sekundach pasek znika.
@export var lifetime := 0.25
@export var color := Color(1.0, 1.0, 1.0, 0.7)

## Każdy pasek: początek, koniec i pozostały czas życia.
var _lines: Array[Dictionary] = []
var _pending := 0.0


func _process(delta: float) -> void:
	if _lines.is_empty():
		return
	for line in _lines:
		line.left -= delta
	_lines = _lines.filter(func(line: Dictionary) -> bool: return line.left > 0.0)
	queue_redraw()


## Dodaje paski za postacią zajmującą prostokąt body, która porusza się z prędkością motion.
func emit_behind(body: Rect2, motion: Vector2, delta: float) -> void:
	var strength := clampf(inverse_lerp(min_velocity, full_velocity, motion.length()), 0.0, 1.0)
	_pending += strength * max_rate * delta
	if _pending < 1.0:
		return

	var direction := motion.normalized()
	var inside := body.grow(-8.0) # Początek pod sylwetką, żeby nic nie wystawało przed gracza.
	while _pending >= 1.0:
		_pending -= 1.0
		var start := inside.position + inside.size * Vector2(randf(), randf())
		var length := lerpf(min_length, max_length, strength) * randf_range(0.7, 1.3)
		_lines.append({start = start, end = start - direction * length, left = lifetime})
	queue_redraw()


func _draw() -> void:
	for line in _lines:
		var faded := Color(color, color.a * line.left / lifetime)
		draw_line(line.start, line.end, faded, line_width, true)
