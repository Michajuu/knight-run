class_name Player
extends CharacterBody2D
## Rycerz: cały czas biegnie w prawo i skacze, a od ścian się odbija.
## Na zjazdach nabiera prędkości. Punkt (0, 0) sceny to stopy postaci.

signal died

## Prędkość biegu na starcie i po każdym odrodzeniu (px/s).
@export var base_speed := 600.0
## Najmniejsza możliwa prędkość biegu (px/s). Uderzenie w ścianę przy niej zabija.
@export var min_speed := 400.0
## Największa możliwa prędkość biegu (px/s).
@export var max_speed := 1000.0
@export var gravity := 2400.0
@export var max_fall_speed := 1400.0
## Jak szybko gracz wraca do swojej prędkości biegu, np. po odbiciu (px/s²).
@export var acceleration := 1600.0

@export_group("Ściany")
## Ile prędkości biegu zabiera uderzenie w ścianę (px/s), ale nie poniżej min_speed.
@export var wall_speed_loss := 100.0
## Prędkość odrzutu w lewo po uderzeniu w ścianę (px/s).
@export var wall_bounce_speed := 700.0

@export_group("Slide")
## Ile prędkości biegu daje każdy piksel zjazdu w dół. Przy 0,4 to ok. 25 px/s na kafelek.
@export var slide_speed_gain := 0.4
## Ile prędkości biegu na sekundę zabiera slide poza zjazdem (px/s²), ale nie poniżej min_speed.
@export var slide_friction := 150.0
## Wysokość gracza podczas slide'u (px). Wysokość na stojąco to rozmiar CollisionShape2D.
@export var slide_height := 56.0
## Ile razy szersza jest postać podczas slide'u (tylko wygląd).
@export var slide_stretch := 1.3
## Jak szybko postać pochyla się do podłoża i spłaszcza (tylko wygląd).
@export var tilt_response := 25.0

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
## Gracz jest obniżony: robi slide albo nie ma miejsca, żeby wstać.
var _is_low := false

@onready var _visual: Node2D = $Visual
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _shape: RectangleShape2D = _collision.shape
@onready var _half_width := _shape.size.x / 2.0
@onready var _stand_height := _shape.size.y


func _ready() -> void:
	speed = base_speed


func _physics_process(delta: float) -> void:
	_set_low(_wants_slide() or (_is_low and not _can_stand_up()))
	if _is_low and is_on_floor() and velocity.x > 0.0 and _floor_slope() <= 0.0:
		speed = maxf(speed - slide_friction * delta, min_speed)
	velocity.x = move_toward(velocity.x, speed, acceleration * delta)
	var was_on_floor := is_on_floor()
	if was_on_floor:
		_coyote_left = coyote_time
		velocity.y = velocity.x * _floor_slope()
	else:
		_coyote_left -= delta
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	var jumped := _update_jump(delta)

	var run_velocity := velocity.x
	var previous_y := global_position.y
	move_and_slide()
	if was_on_floor and not jumped and not is_on_floor():
		# Na podjeździe Godot sam nie dociska do podłogi.
		velocity.y = maxf(velocity.y, 0.0)
		apply_floor_snap()

	if run_velocity > 0.0 and is_on_wall() and get_wall_normal().x < 0.0:
		_hit_wall()
	elif is_on_floor():
		if not is_on_wall():
			velocity.x = run_velocity # Nachylenie podłoża nie zmienia tempa biegu.
		if was_on_floor and run_velocity > 0.0:
			_gain_slide_speed(global_position.y - previous_y)


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-tilt_response * delta)
	var low_scale := Vector2(slide_stretch, slide_height / _stand_height)
	_visual.scale = _visual.scale.lerp(low_scale if _is_low else Vector2.ONE, weight)
	_visual.rotation = lerp_angle(_visual.rotation, atan(_floor_slope()), weight)
	# Kolizja stoi na zboczu rogiem, więc obrazek trzeba opuścić do podłoża.
	_visual.position.y = _half_width * absf(tan(_visual.rotation))


func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	speed = base_speed
	velocity = Vector2(speed, 0.0)
	_coyote_left = 0.0
	_jump_buffer_left = 0.0
	_jump_rising = false
	_set_low(false)


func die() -> void:
	died.emit()


## Nachylenie podłogi: 0 = płasko, 1 = zjazd w prawo pod 45°, -1 = podjazd pod 45°.
func _floor_slope() -> float:
	var normal := get_floor_normal()
	return -normal.x / normal.y if is_on_floor() else 0.0


## Na zjeździe slide włącza się sam, gdzie indziej na ziemi trzeba trzymać przycisk.
func _wants_slide() -> bool:
	if not is_on_floor() or velocity.x <= 0.0:
		return false
	return _floor_slope() > 0.0 or Input.is_action_pressed("slide")


## Zmienia wysokość kolizji tak, żeby stopy zostały w miejscu.
func _set_low(low: bool) -> void:
	if low == _is_low:
		return
	_is_low = low
	_shape.size.y = slide_height if low else _stand_height
	_collision.position.y = -_shape.size.y / 2.0


## Czy nad obniżonym graczem jest miejsce na głowę.
func _can_stand_up() -> bool:
	var head := RectangleShape2D.new()
	head.size = Vector2(_shape.size.x - 0.5, _stand_height - slide_height)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = head
	query.transform = Transform2D(0.0, global_position + Vector2(0.0, -(slide_height + _stand_height) / 2.0))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _gain_slide_speed(descent: float) -> void:
	if descent > 0.0:
		speed = minf(speed + descent * slide_speed_gain, max_speed)


func _hit_wall() -> void:
	if speed <= min_speed:
		die()
		return
	speed = maxf(speed - wall_speed_loss, min_speed)
	velocity.x = -wall_bounce_speed


## Zwraca true, jeśli gracz wybił się w tej klatce.
func _update_jump(delta: float) -> bool:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left -= delta

	var jumped := _jump_buffer_left > 0.0 and _coyote_left > 0.0
	if jumped:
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
	return jumped
