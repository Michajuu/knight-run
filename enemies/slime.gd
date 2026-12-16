class_name Slime
extends Enemy
## Slime: stoi w miejscu na ziemi. Punkt (0, 0) sceny to jego spód.

## Jak mocno slime się kołysze (tylko wygląd).
@export var wobble := 0.07
## Ile razy na sekundę się kołysze.
@export var wobble_rate := 1.2


func _animate() -> void:
	var stretch := sin(_time * wobble_rate * TAU) * wobble
	_visual.scale = Vector2(1.0 - stretch, 1.0 + stretch)
