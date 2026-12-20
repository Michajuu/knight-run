class_name Level
extends Node2D
## Wspólna logika każdego poziomu: start na SpawnPoint i ekran śmierci, z którego się tam wraca (wrogowie wtedy ożywają).
## Meta pauzuje grę i pokazuje wynik, a powtórka zaczyna poziom od nowa.
## Przepaść to po prostu dziura w kafelkach: gracz ginie poniżej najniższego z nich.

const HUD_SCENE := preload("res://ui/hud.tscn")
const FINISH_SCREEN_SCENE := preload("res://ui/finish_screen.tscn")
const DEATH_SCREEN_SCENE := preload("res://ui/death_screen.tscn")

## Jak daleko pod najniższym kafelkiem gracz ginie (px).
@export var death_margin := 64.0

var _death_y := 0.0
## Czas rzeczywisty od ostatniego odrodzenia (s), bez pauzy. Celowanie dashem go nie zwalnia.
var _time := 0.0
var _hud: Hud
var _finish_screen: FinishScreen
var _death_screen: DeathScreen
## Kopia kafelków pod leżącym graczem, widoczna na czarnym ekranie śmierci.
var _death_ground: TileMapLayer

@onready var _ground: TileMapLayer = $Ground
@onready var _player: Player = $Player
@onready var _spawn_point: Marker2D = $SpawnPoint
@onready var _finish: Finish = $Finish


func _ready() -> void:
	var bottom := _ground.get_used_rect().end.y * _ground.tile_set.tile_size.y
	_death_y = _ground.to_global(Vector2(0.0, bottom)).y + death_margin
	_finish.reached.connect(_on_finish_reached)
	_player.died.connect(_on_player_died)

	_death_ground = TileMapLayer.new()
	_death_ground.tile_set = _ground.tile_set
	_death_ground.collision_enabled = false
	_death_ground.z_index = Player.DEATH_Z_INDEX # Nad czernią.
	add_child(_death_ground)
	move_child(_death_ground, 0) # Ale pod graczem.
	_death_ground.global_transform = _ground.global_transform

	_hud = HUD_SCENE.instantiate()
	add_child(_hud)
	_hud.setup(_player)

	_finish_screen = FINISH_SCREEN_SCENE.instantiate()
	add_child(_finish_screen)
	_finish_screen.retry_pressed.connect(_on_retry_pressed)

	_death_screen = DEATH_SCREEN_SCENE.instantiate()
	add_child(_death_screen)
	_player.death_finished.connect(_death_screen.show)
	_death_screen.restart_pressed.connect(respawn_player)
	_death_screen.quit_pressed.connect(get_tree().quit)

	respawn_player()


func _exit_tree() -> void:
	get_tree().paused = false # Pauza jest wspólna dla całej gry, więc nie może zostać po poziomie.


func _physics_process(_delta: float) -> void:
	# Delta jest mniejsza, gdy gra zwalnia, a klatek fizyki na sekundę jest zawsze tyle samo.
	_time += 1.0 / Engine.physics_ticks_per_second
	if _player.global_position.y > _death_y:
		_player.die()
	# Gracz zabity w locie najpierw musi spaść. W przepaści ziemi nie ma.
	if _player.is_dead and _player.is_on_floor() and not _death_screen.visible:
		_keep_ground_under_player()


func respawn_player() -> void:
	_time = 0.0
	_death_screen.hide()
	_death_ground.clear()
	_hud.restore()
	get_tree().call_group(Enemy.GROUP, "revive")
	_player.respawn(_spawn_point.global_position)


func _keep_ground_under_player() -> void:
	_death_ground.clear()
	for point in _player.fallen_ground_points(16.0, 32.0):
		var cell := _ground.local_to_map(_ground.to_local(point + Vector2(0.0, 8.0)))
		_copy_to_death_ground(cell)
		if _ground.get_cell_atlas_coords(cell).x > 0:
			_copy_to_death_ground(cell + Vector2i.DOWN) # Same trójkąty zbocza stykałyby się tylko rogami.


func _copy_to_death_ground(cell: Vector2i) -> void:
	_death_ground.set_cell(cell, _ground.get_cell_source_id(cell),
			_ground.get_cell_atlas_coords(cell), _ground.get_cell_alternative_tile(cell))


func _on_player_died() -> void:
	_hud.fade_out(_player.topple_time, _player.blackout_time)


func _on_finish_reached() -> void:
	if _player.is_dead: # Martwy gracz może jeszcze spaść na metę.
		return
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
