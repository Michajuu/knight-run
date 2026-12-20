class_name AfterImage
extends Node2D
## Powidoki: kopie trójkąta zostawiane za graczem podczas dasha. Stoją w miejscu i szybko bledną.
## Węzeł ma włączone top_level, dlatego rysuje we współrzędnych świata.

## Co ile pikseli lotu powstaje kopia.
@export var spacing := 60.0
## Po ilu sekundach kopia znika.
@export var lifetime := 0.3
@export var color := Color(0.45, 0.8, 1.0, 0.5)

## Każda kopia: wielokąt we współrzędnych świata i pozostały czas życia.
var _images: Array[Dictionary] = []
var _last_position := Vector2.ZERO


func _process(delta: float) -> void:
	if _images.is_empty():
		return
	for image in _images:
		image.left -= delta
	_images = _images.filter(func(image: Dictionary) -> bool: return image.left > 0.0)
	queue_redraw()


## Zaczyna nowy ślad w punkcie at, żeby nie łączył się z poprzednim dashem.
func start(at: Vector2) -> void:
	_last_position = at


## Dokłada kopie kształtu na drodze, którą przebył od ostatniej z nich.
func follow(shape: Polygon2D) -> void:
	var place := shape.global_transform
	while _last_position.distance_to(place.origin) >= spacing:
		_images.append({points = Transform2D(place.x, place.y, _last_position) * shape.polygon, left = lifetime})
		_last_position = _last_position.move_toward(place.origin, spacing)
	queue_redraw()


func _draw() -> void:
	for image in _images:
		draw_colored_polygon(image.points, Color(color, color.a * image.left / lifetime))
