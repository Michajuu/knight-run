class_name Level
extends Node2D
## Wspólna logika każdego poziomu: start na SpawnPoint, powrót po dotarciu do mety.

@onready var _player: Player = $Player
@onready var _spawn_point: Marker2D = $SpawnPoint
@onready var _finish: Finish = $Finish


func _ready() -> void:
	_finish.reached.connect(respawn_player)
	respawn_player()


func respawn_player() -> void:
	_player.respawn(_spawn_point.global_position)
