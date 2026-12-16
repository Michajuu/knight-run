class_name Level
extends Node2D
## Wspólna logika każdego poziomu: start na SpawnPoint, powrót po mecie lub śmierci (wrogowie wtedy ożywają).
## Przepaść to po prostu dziura w kafelkach: gracz ginie poniżej najniższego z nich.

const HUD_SCENE := preload("res://ui/hud.tscn")

## Jak daleko pod najniższym kafelkiem gracz ginie (px).
@export var death_margin := 64.0

var _death_y := 0.0

@onready var _ground: TileMapLayer = $Ground
@onready var _player: Player = $Player
@onready var _spawn_point: Marker2D = $SpawnPoint
@onready var _finish: Finish = $Finish


func _ready() -> void:
	var bottom := _ground.get_used_rect().end.y * _ground.tile_set.tile_size.y
	_death_y = _ground.to_global(Vector2(0.0, bottom)).y + death_margin
	_finish.reached.connect(respawn_player)
	_player.died.connect(respawn_player)

	var hud: Hud = HUD_SCENE.instantiate()
	add_child(hud)
	hud.setup(_player)

	respawn_player()


func _physics_process(_delta: float) -> void:
	if _player.global_position.y > _death_y:
		_player.die()


func respawn_player() -> void:
	get_tree().call_group(Slime.GROUP, "revive")
	_player.respawn(_spawn_point.global_position)
