class_name Enemy
extends Area2D
## Wspólna baza wrogów: ginie od każdego kontaktu z graczem. Miecz, slide, dash i ground pound dają za to prędkość,
## a zwykłe zderzenie ją zabiera.
## Trafienia i zderzenia sprawdza gracz (patrz player/player.gd).
## Scena wroga potrzebuje węzłów Visual (obrazek) i CollisionShape2D. Wygląd żywego wroga: _animate().

## Grupa, którą poziom ożywia przy każdym odrodzeniu gracza.
const GROUP := "enemies"
## Ile pikseli pod sobą wróg szuka gruntu.
const GROUND_GAP := 4.0

## Warstwy, na których wróg może stać.
@export_flags_2d_physics var ground_mask := 1
## Zabicie tego wroga od razu odnawia dash. Tacy wrogowie są niebiescy, żeby gracz poznał ich po kolorze.
@export var refills_dash := false

@export_group("Śmierć")
## O ile szybciej od gracza zabity wróg leci w prawo (px/s).
@export var knock_speed := 350.0
## Prędkość, z jaką zabity wróg wyskakuje w górę (px/s).
@export var knock_up := 800.0
@export var knock_gravity := 2400.0
## Obrót zabitego wroga (radiany na sekundę).
@export var knock_spin := 9.0

var is_dead := false

var _time := randf()
## Lot po śmierci: przesunięcie obrazka i jego prędkość. Sam wróg zostaje na miejscu, żeby mógł ożyć.
var _offset := Vector2.ZERO
var _motion := Vector2.ZERO

@onready var _visual: Node2D = $Visual
@onready var _collision: CollisionShape2D = $CollisionShape2D
## Środek wroga, wokół którego obraca się zabity.
@onready var _center: Vector2 = _collision.position
@onready var _layer := collision_layer


func _ready() -> void:
	add_to_group(GROUP)


func _process(delta: float) -> void:
	if is_dead:
		_fly_away(delta)
		return
	_time += delta
	_animate()


## Ruch żywego wroga w miejscu, tylko na obrazku. Czas podaje _time.
func _animate() -> void:
	pass


## Środek wroga we współrzędnych świata.
func center() -> Vector2:
	return to_global(_center)


## Czy wróg nie dotyka teraz spodem gruntu: lata, skacze albo spada. Tylko w takiego można zdashować.
func is_in_air() -> bool:
	var body := _collision.shape.get_rect()
	var strip := RectangleShape2D.new()
	strip.size = Vector2(body.size.x * 0.8, GROUND_GAP) # Węższy od wroga, żeby ściana obok nie była gruntem.
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = strip
	query.transform = _collision.global_transform.translated_local(Vector2(body.get_center().x, body.end.y + GROUND_GAP / 2.0))
	query.collision_mask = ground_mask
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


## run_velocity to prędkość gracza: wróg musi być od niego szybszy, żeby na ekranie odskoczył w prawo.
func die(run_velocity: float) -> void:
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	_offset = _visual.position.rotated(global_rotation)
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
	# Wróg na zboczu jest obrócony, a lot liczymy w kierunkach świata.
	_visual.position = _offset.rotated(-global_rotation) + _center - _center.rotated(_visual.rotation)
	var screen_y := _visual.get_global_transform_with_canvas().origin.y
	if _motion.y > 0.0 and screen_y > get_viewport_rect().size.y + 100.0:
		_visual.hide()
