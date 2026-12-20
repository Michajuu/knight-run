class_name StarBurst
extends Node2D
## Gwiazdki za popisowe zagrania: spod stóp po skoku w ostatniej chwili, z wroga po efektownym zabiciu.
## Węzeł ma włączone top_level, dlatego rysuje we współrzędnych świata.

const SHAPE_RADIUS := 100.0
## Pięcioramienna gwiazdka o promieniu SHAPE_RADIUS.
static var shape := _make_shape()

@export var count := 9
@export var min_radius := 7.0
@export var max_radius := 14.0
## Jak szybko gwiazdki się rozlatują (px/s).
@export var spread_speed := 260.0
## Jaką część prędkości gracza zachowują gwiazdki, żeby nie zostały od razu w tyle.
@export_range(0.0, 1.0) var follow := 0.6
@export var star_gravity := 500.0
## Po ilu sekundach gwiazdka znika.
@export var lifetime := 0.5
@export var color := Color(1.0, 0.85, 0.25)

## Każda gwiazdka: pozycja, prędkość, promień, kąt, obrót na sekundę i pozostały czas życia.
var _stars: Array[Dictionary] = []


func _process(delta: float) -> void:
	if _stars.is_empty():
		return
	for star in _stars:
		star.left -= delta
		star.motion.y += star_gravity * delta
		star.position += star.motion * delta
		star.angle += star.spin * delta
	_stars = _stars.filter(func(star: Dictionary) -> bool: return star.left > 0.0)
	queue_redraw()


## Wyrzuca gwiazdki z punktu origin, gdy gracz biegnie z prędkością run_velocity.
## Domyślnie lecą w dół, a z upward w górę (z wroga na ziemi, żeby nie wpadły w podłogę).
func burst(origin: Vector2, run_velocity: float, upward := false) -> void:
	for i in count:
		# Wachlarz w dół: od prawej (0) do lewej (PI).
		var direction := Vector2.from_angle(PI * (i + randf()) / count)
		if upward:
			direction.y = -direction.y
		_stars.append({
			position = origin + Vector2(direction.x * 24.0, 0.0),
			motion = direction * spread_speed * randf_range(0.5, 1.0) + Vector2(run_velocity * follow, 0.0),
			radius = randf_range(min_radius, max_radius),
			angle = randf() * TAU,
			spin = randf_range(-8.0, 8.0),
			left = lifetime * randf_range(0.7, 1.0),
		})
	queue_redraw()


func _draw() -> void:
	for star in _stars:
		var life: float = star.left / lifetime
		draw_set_transform(star.position, star.angle, Vector2.ONE * star.radius * sqrt(life) / SHAPE_RADIUS)
		draw_colored_polygon(shape, Color(color, minf(life * 2.0, 1.0)))


## Kształt ma stały rozmiar, a gwiazdki go skalują, bo bardzo małych wielokątów Godot nie umie narysować.
static func _make_shape() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 10:
		points.append(Vector2.from_angle(TAU * i / 10.0) * SHAPE_RADIUS * (1.0 if i % 2 == 0 else 0.45))
	return points
