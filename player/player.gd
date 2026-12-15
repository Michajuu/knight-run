class_name Player
extends CharacterBody2D
## Rycerz: cały czas biegnie w prawo. Punkt (0, 0) sceny to stopy postaci.

## Prędkość biegu na starcie i po każdym odrodzeniu (px/s).
@export var base_speed := 400.0
@export var gravity := 2400.0
@export var max_fall_speed := 1400.0

## Aktualna prędkość biegu (px/s).
var speed := 0.0


func _ready() -> void:
	speed = base_speed


func _physics_process(delta: float) -> void:
	velocity.x = speed
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	move_and_slide()


func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	speed = base_speed
