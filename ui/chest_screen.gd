class_name ChestScreen
extends CanvasLayer
## Skrzynia po pierwszym przejściu poziomu, który odblokowuje umiejętność: leci z mety na środek ekranu,
## gracz otwiera ją, mashując atak, i widzi, co dostał. Gra jest wtedy zapauzowana (patrz level/level.gd).

## Gracz obejrzał nagrodę.
signal closed

enum Stage { FLYING, MASHING, OPENING, OPENED }

## Ile razy trzeba wcisnąć atak.
@export var hits_needed := 10
@export var fly_time := 0.6
@export var chest_scale := 3.0
## Rozmiar ikonki umiejętności i miejsce nad skrzynią (względem środka ekranu), do którego wyskakuje.
@export var icon_scale := 1.9
@export var icon_position := Vector2(0.0, -54.0)
## Obrót gwiazdek (rad/s). Każda kręci się w inną stronę.
@export var star_spin := 0.8
## Przez tyle sekund od otwarcia atak nie zamyka ekranu, żeby mashowanie nie pominęło nagrody.
@export var reward_time := 1.0

var _stage := Stage.FLYING
var _hits := 0
var _ability: Array = []
var _hit_tween: Tween

@onready var _dim: ColorRect = $Dim
@onready var _center: Control = $Center
@onready var _stars: Node2D = %Stars
@onready var _big_star: Polygon2D = %BigStar
@onready var _small_star: Polygon2D = %SmallStar
@onready var _chest: Chest = %Chest
@onready var _icon: AbilityIcon = %Icon
@onready var _title: Label = %Title
@onready var _hint: Label = %Hint


func _ready() -> void:
	hide()
	_big_star.polygon = StarBurst.shape
	_small_star.polygon = StarBurst.shape


func _process(delta: float) -> void:
	if not visible:
		return
	var turn := star_spin * delta / Engine.time_scale # Meta w trakcie celowania dashem zostawia zwolniony czas.
	_big_star.rotation += turn
	_small_star.rotation -= turn


## from: gdzie na ekranie stoi skrzynia z mety. ability: wpis z ControlsPanel.ABILITIES.
func open(from: Transform2D, ability: Array) -> void:
	_stage = Stage.FLYING
	_hits = 0
	_ability = ability
	_title.text = ""
	_hint.text = ""
	_chest.opening = 0.0
	_chest.rotation = 0.0
	_chest.position = from.origin - _center.global_position
	_chest.scale = from.get_scale()
	_icon.ability_level = ability[0]
	_icon.hide()
	_dim.modulate.a = 0.0
	_stars.scale = Vector2.ZERO
	show()

	var tween := _new_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_dim, "modulate:a", 1.0, fly_time)
	tween.tween_property(_chest, "position", Vector2(0.0, Chest.SIZE.y * chest_scale / 2.0), fly_time)
	tween.tween_property(_chest, "scale", Vector2.ONE * chest_scale, fly_time)
	tween.tween_property(_stars, "scale", Vector2.ONE, 0.3).set_delay(fly_time)
	tween.tween_callback(_start_mashing).set_delay(fly_time)


func _input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("attack"):
		return
	get_viewport().set_input_as_handled()
	if _stage == Stage.MASHING:
		_hit()
	elif _stage == Stage.OPENED:
		hide()
		closed.emit()


func _start_mashing() -> void:
	_stage = Stage.MASHING
	_title.text = "Mashuj atak!"
	_hint.text = "Lewy przycisk myszy, J, X"


## Każde uderzenie trzęsie skrzynią i trochę mocniej uchyla wieko.
func _hit() -> void:
	_hits += 1
	if _hit_tween:
		_hit_tween.kill()
	_hit_tween = _new_tween().set_parallel()
	_chest.scale = Vector2(1.12, 0.88) * chest_scale
	_chest.rotation = 0.09 if _hits % 2 == 0 else -0.09
	_hit_tween.tween_property(_chest, "scale", Vector2.ONE * chest_scale, 0.15)
	_hit_tween.tween_property(_chest, "rotation", 0.0, 0.15)
	if _hits < hits_needed:
		_chest.opening = 0.4 * _hits / hits_needed
		return

	_stage = Stage.OPENING
	_title.text = "Nowa umiejętność: %s" % _ability[1]
	_hint.text = _ability[2]
	_hit_tween.tween_property(_chest, "opening", 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hit_tween.tween_property(_stars, "scale", Vector2.ONE * 1.25, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_icon.position = Vector2(0.0, 20.0)
	_icon.scale = Vector2.ONE * 0.1
	_icon.show()
	_hit_tween.tween_property(_icon, "position", icon_position, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hit_tween.tween_property(_icon, "scale", Vector2.ONE * icon_scale, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hit_tween.tween_callback(_finish_opening).set_delay(reward_time)


func _finish_opening() -> void:
	_stage = Stage.OPENED
	_hint.text += "\nAtak: dalej"


func _new_tween() -> Tween:
	return create_tween().set_ignore_time_scale()
