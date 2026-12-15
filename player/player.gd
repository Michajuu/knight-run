class_name Player
extends CharacterBody2D
## Rycerz: cały czas biegnie w prawo i skacze, a od ścian się odbija. Punkt (0, 0) sceny to stopy postaci.

signal died

## Prędkość biegu na starcie i po każdym odrodzeniu (px/s).
@export var base_speed := 600.0
## Najmniejsza możliwa prędkość biegu (px/s). Uderzenie w ścianę przy niej zabija.
@export var min_speed := 400.0
@export var gravity := 2400.0
@export var max_fall_speed := 1400.0
## Jak szybko gracz wraca do swojej prędkości biegu, np. po odbiciu (px/s²).
@export var acceleration := 1600.0

@export_group("Ściany")
## Ile prędkości biegu zabiera uderzenie w ścianę (px/s), ale nie poniżej min_speed.
@export var wall_speed_loss := 100.0
## Prędkość odrzutu w lewo po uderzeniu w ścianę (px/s).
@export var wall_bounce_speed := 700.0

@export_group("Skok")
## Prędkość wybicia w górę (px/s). Przy 900 skok ma ok. 2,5 kafelka wysokości.
@export var jump_velocity := 900.0
## Ile prędkości w górę zostaje po wcześniejszym puszczeniu przycisku (niższy skok).
@export_range(0.0, 1.0) var jump_cut := 0.45
## Przez ile sekund po zejściu z krawędzi nadal można skoczyć.
@export var coyote_time := 0.08
## Ile sekund przed lądowaniem można wcisnąć skok, żeby zadziałał przy lądowaniu.
@export var jump_buffer_time := 0.1

## Prędkość biegu, do której gracz dąży (px/s). Chwilowa, np. w odrzucie, to velocity.x.
var speed := 0.0

var _coyote_left := 0.0
var _jump_buffer_left := 0.0
var _jump_rising := false


func _ready() -> void:
	speed = base_speed


func _physics_process(delta: float) -> void:
	velocity.x = move_toward(velocity.x, speed, acceleration * delta)
	if is_on_floor():
		_coyote_left = coyote_time
	else:
		_coyote_left -= delta
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	_update_jump(delta)

	var was_moving_right := velocity.x > 0.0
	move_and_slide()
	if was_moving_right and is_on_wall() and get_wall_normal().x < 0.0:
		_hit_wall()


func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	speed = base_speed
	velocity = Vector2(speed, 0.0)
	_coyote_left = 0.0
	_jump_buffer_left = 0.0
	_jump_rising = false


func die() -> void:
	died.emit()


func _hit_wall() -> void:
	if speed <= min_speed:
		die()
		return
	speed = maxf(speed - wall_speed_loss, min_speed)
	velocity.x = -wall_bounce_speed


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
