class_name Slime
extends Area2D
## Slime: stoi w miejscu, ginie od miecza i slide'u. Inne zderzenie z nim działa na gracza jak ściana.
## Trafienia i zderzenia sprawdza gracz (patrz player/player.gd). Punkt (0, 0) sceny to spód slime'a.

## Grupa, którą poziom ożywia przy każdym odrodzeniu gracza.
const GROUP := "enemies"
## Środek obrazka, wokół którego slime się obraca.
const CENTER := Vector2(0.0, -22.0)

## Jak mocno slime się kołysze (tylko wygląd).
@export var wobble := 0.07
## Ile razy na sekundę się kołysze.
@export var wobble_rate := 1.2

@export_group("Śmierć")
## O ile szybciej od gracza zabity slime leci w prawo (px/s).
@export var knock_speed := 350.0
## Prędkość, z jaką zabity slime wyskakuje w górę (px/s).
@export var knock_up := 800.0
@export var knock_gravity := 2400.0
## Obrót zabitego slime'a (radiany na sekundę).
@export var knock_spin := 9.0

var is_dead := false

var _time := randf()
## Lot po śmierci: przesunięcie obrazka i jego prędkość. Sam slime zostaje na miejscu, żeby mógł ożyć.
var _offset := Vector2.ZERO
var _motion := Vector2.ZERO

@onready var _visual: Node2D = $Visual
@onready var _layer := collision_layer


func _ready() -> void:
	add_to_group(GROUP)


func _process(delta: float) -> void:
	if is_dead:
		_fly_away(delta)
		return
	_time += delta
	var stretch := sin(_time * wobble_rate * TAU) * wobble
	_visual.scale = Vector2(1.0 - stretch, 1.0 + stretch)


## run_velocity to prędkość gracza: slime musi być od niego szybszy, żeby na ekranie odskoczył w prawo.
func die(run_velocity: float) -> void:
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	_offset = Vector2.ZERO
	_motion = Vector2(maxf(run_velocity, 0.0) + knock_speed, -knock_up)
	_visual.z_index = 1 # Spada przed kafelkami, a nie za nimi.


func revive() -> void:
	is_dead = false
	collision_layer = _layer
	_visual.position = Vector2.ZERO
	_visual.rotation = 0.0
	_visual.z_index = 0
	_visual.show()


func _fly_away(delta: float) -> void:
	if not _visual.visible:
		return
	_motion.y += knock_gravity * delta
	_offset += _motion * delta
	_visual.rotation += knock_spin * delta
	# Slime na zboczu jest obrócony, a lot liczymy w kierunkach świata.
	_visual.position = _offset.rotated(-global_rotation) + CENTER - CENTER.rotated(_visual.rotation)
	var screen_y := _visual.get_global_transform_with_canvas().origin.y
	if _motion.y > 0.0 and screen_y > get_viewport_rect().size.y + 100.0:
		_visual.hide()
