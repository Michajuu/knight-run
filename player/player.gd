class_name Player
extends CharacterBody2D
## Rycerz: cały czas biegnie w prawo i skacze. Punkt (0, 0) sceny to stopy postaci.

## Prędkość biegu na starcie i po każdym odrodzeniu (px/s).
@export var base_speed := 400.0
@export var gravity := 2400.0
@export var max_fall_speed := 1400.0

@export_group("Skok")
## Prędkość wybicia w górę (px/s). Przy 900 skok ma ok. 2,5 kafelka wysokości.
@export var jump_velocity := 900.0
## Ile prędkości w górę zostaje po wcześniejszym puszczeniu przycisku (niższy skok).
@export_range(0.0, 1.0) var jump_cut := 0.45
## Przez ile sekund po zejściu z krawędzi nadal można skoczyć.
@export var coyote_time := 0.08
## Ile sekund przed lądowaniem można wcisnąć skok, żeby zadziałał przy lądowaniu.
@export var jump_buffer_time := 0.1

## Aktualna prędkość biegu (px/s).
var speed := 0.0

var _coyote_left := 0.0
var _jump_buffer_left := 0.0
var _jump_rising := false


func _ready() -> void:
	speed = base_speed


func _physics_process(delta: float) -> void:
	velocity.x = speed
	if is_on_floor():
		_coyote_left = coyote_time
	else:
		_coyote_left -= delta
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	_update_jump(delta)
	move_and_slide()


func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	speed = base_speed
	_coyote_left = 0.0
	_jump_buffer_left = 0.0
	_jump_rising = false


func _update_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left -= delta

	if _jump_buffer_left > 0.0 and _coyote_left > 0.0:
		velocity.y = -jump_velocity
		_jump_buffer_left = 0.0
		_coyote_left = 0.0
		_jump_rising = true

	if _jump_rising:
		if velocity.y >= 0.0:
			_jump_rising = false
		elif not Input.is_action_pressed("jump"):
			velocity.y *= jump_cut
			_jump_rising = false
