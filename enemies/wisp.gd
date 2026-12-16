class_name Wisp
extends Enemy
## Duszek płomyczek: wisi w powietrzu w jednym miejscu. Punkt (0, 0) sceny to jego środek.
## Unosi się tylko obrazek, kolizja stoi w miejscu, żeby trafienia były przewidywalne.

## O ile pikseli obrazek unosi się w górę i w dół (tylko wygląd).
@export var bob := 5.0
## Ile razy na sekundę się unosi.
@export var bob_rate := 0.8
## Jak mocno migocze płomień (tylko wygląd).
@export var flicker := 0.1
## Ile razy na sekundę migocze.
@export var flicker_rate := 2.3

@onready var _flame: Node2D = $Visual/Flame


func _animate() -> void:
	_visual.position.y = sin(_time * bob_rate * TAU) * bob
	# Punkt (0, 0) płomienia to jego spód, więc rusza się głównie czubek.
	var phase := _time * flicker_rate * TAU
	_flame.scale = Vector2(1.0, 1.0 + sin(phase) * flicker)
	_flame.skew = sin(phase * 0.6) * flicker * 1.5
