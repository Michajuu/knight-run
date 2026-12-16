class_name Slime
extends Area2D
## Slime: stoi w miejscu, ginie od miecza i slide'u. Inne zderzenie z nim działa na gracza jak ściana.
## Trafienia i zderzenia sprawdza gracz (patrz player/player.gd). Punkt (0, 0) sceny to spód slime'a.

## Grupa, którą poziom ożywia przy każdym odrodzeniu gracza.
const GROUP := "enemies"

## Jak mocno slime się kołysze (tylko wygląd).
@export var wobble := 0.07
## Ile razy na sekundę się kołysze.
@export var wobble_rate := 1.2
## Przez ile sekund rozpłaszcza się i znika po trafieniu.
@export var splat_time := 0.18

var is_dead := false

var _time := randf()
var _splat: Tween

@onready var _visual: Node2D = $Visual
@onready var _layer := collision_layer


func _ready() -> void:
	add_to_group(GROUP)


func _process(delta: float) -> void:
	if is_dead:
		return
	_time += delta
	var stretch := sin(_time * wobble_rate * TAU) * wobble
	_visual.scale = Vector2(1.0 - stretch, 1.0 + stretch)


func die() -> void:
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	_splat = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_splat.tween_property(_visual, "scale", Vector2(1.9, 0.1), splat_time)
	_splat.tween_property(_visual, "modulate:a", 0.0, splat_time)


func revive() -> void:
	if _splat:
		_splat.kill()
	is_dead = false
	collision_layer = _layer
	_visual.modulate.a = 1.0
