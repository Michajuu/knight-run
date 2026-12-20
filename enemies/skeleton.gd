class_name Skeleton
extends Enemy
## Szkielet z uniesionym mieczem: stoi w miejscu i odbija każdy atak (patrz deflects_attacks). Pokonuje go tylko parowanie.
## Punkt (0, 0) sceny to jego stopy.

## Jak mocno kołysze się uniesiony miecz (stopnie, tylko wygląd).
@export var sway := 5.0
## Ile razy na sekundę się kołysze.
@export var sway_rate := 0.7
## O ile stopni miecz opada przy ciosie i ile sekund trwa cios (tylko wygląd).
@export var strike_angle := -75.0
@export var strike_time := 0.3

var _strike_left := 0.0

@onready var _arm: Node2D = $Visual/Arm


func _process(delta: float) -> void:
	_strike_left = maxf(_strike_left - delta, 0.0)
	super(delta)


func strike() -> void:
	_strike_left = strike_time


func revive() -> void:
	super()
	_strike_left = 0.0


func _animate() -> void:
	# Cios opada od razu, a potem miecz wraca do góry.
	var strike_part := _strike_left / strike_time
	_arm.rotation_degrees = sin(_time * sway_rate * TAU) * sway + strike_angle * strike_part
