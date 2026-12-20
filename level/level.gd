class_name Level
extends Node2D
## Wspólna logika każdego poziomu: start na SpawnPoint, powrót po śmierci (wrogowie wtedy ożywają).
## Meta pauzuje grę i pokazuje wynik, a powtórka zaczyna poziom od nowa.
## Przepaść to po prostu dziura w kafelkach: gracz ginie poniżej najniższego z nich.

const HUD_SCENE := preload("res://ui/hud.tscn")
const FINISH_SCREEN_SCENE := preload("res://ui/finish_screen.tscn")

## Jak daleko pod najniższym kafelkiem gracz ginie (px).
@export var death_margin := 64.0

var _death_y := 0.0
## Czas rzeczywisty od ostatniego odrodzenia (s), bez pauzy. Celowanie dashem go nie zwalnia.
var _time := 0.0
var _finish_screen: FinishScreen

@onready var _ground: TileMapLayer = $Ground
@onready var _player: Player = $Player
@onready var _spawn_point: Marker2D = $SpawnPoint
@onready var _finish: Finish = $Finish


func _ready() -> void:
	var bottom := _ground.get_used_rect().end.y * _ground.tile_set.tile_size.y
	_death_y = _ground.to_global(Vector2(0.0, bottom)).y + death_margin
	_finish.reached.connect(_on_finish_reached)
	_player.died.connect(respawn_player)

	var hud: Hud = HUD_SCENE.instantiate()
	add_child(hud)
	hud.setup(_player)

	_finish_screen = FINISH_SCREEN_SCENE.instantiate()
	add_child(_finish_screen)
	_finish_screen.retry_pressed.connect(_on_retry_pressed)

	respawn_player()


func _exit_tree() -> void:
	get_tree().paused = false # Pauza jest wspólna dla całej gry, więc nie może zostać po poziomie.


func _physics_process(_delta: float) -> void:
	# Delta jest mniejsza, gdy gra zwalnia, a klatek fizyki na sekundę jest zawsze tyle samo.
	_time += 1.0 / Engine.physics_ticks_per_second
	if _player.global_position.y > _death_y:
		_player.die()


func respawn_player() -> void:
	_time = 0.0
	get_tree().call_group(Enemy.GROUP, "revive")
	_player.respawn(_spawn_point.global_position)


func _on_finish_reached() -> void:
	get_tree().paused = true
	var enemies := get_tree().get_nodes_in_group(Enemy.GROUP)
	var kills := enemies.filter(func(enemy: Enemy) -> bool: return enemy.is_dead).size()
	var level_name := scene_file_path.get_file().get_basename()
	var time := roundi(_time * 100.0)
	var is_record := Records.submit(level_name, time)
	_finish_screen.show_result(time, kills, enemies.size(), Records.best_time(level_name), is_record)


func _on_retry_pressed() -> void:
	_finish_screen.hide()
	get_tree().paused = false
	respawn_player()
