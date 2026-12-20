class_name Slime
extends Enemy
## Slime: stoi w miejscu na ziemi. Punkt (0, 0) sceny to jego spód.

## Kolor slime'a, który odnawia dash (patrz refills_dash). Zwykły kolor jest w scenie.
@export var refill_color := Color(0.2, 0.5, 1.0)
## Jak mocno slime się kołysze (tylko wygląd).
@export var wobble := 0.07
## Ile razy na sekundę się kołysze.
@export var wobble_rate := 1.2


func _ready() -> void:
	super()
	if refills_dash:
		$Visual/Body.color = refill_color


func _animate() -> void:
	var stretch := sin(_time * wobble_rate * TAU) * wobble
	_visual.scale = Vector2(1.0 - stretch, 1.0 + stretch)
