class_name Level
extends Node2D
## Wspólna logika każdego poziomu: start na SpawnPoint i ekran śmierci, z którego się tam wraca (wrogowie wtedy ożywają).
## Meta pauzuje grę i pokazuje wynik, a powtórka zaczyna poziom od nowa. Pierwsze przejście poziomu, który daje
## nową umiejętność, kończy się przed wynikiem skrzynią.
## Przepaść to po prostu dziura w kafelkach: gracz ginie poniżej najniższego z nich.

const MENU_PATH := "res://ui/main_menu.tscn"
const HUD_SCENE := preload("res://ui/hud.tscn")
const FINISH_SCREEN_SCENE := preload("res://ui/finish_screen.tscn")
const CHEST_SCREEN_SCENE := preload("res://ui/chest_screen.tscn")
const DEATH_SCREEN_SCENE := preload("res://ui/death_screen.tscn")

## Jak daleko pod najniższym kafelkiem gracz ginie (px).
@export var death_margin := 64.0

var _death_y := 0.0
## Czas rzeczywisty od ostatniego odrodzenia (s), bez pauzy. Celowanie dashem go nie zwalnia.
var _time := 0.0
var _hud: Hud
var _finish_screen: FinishScreen
var _chest_screen: ChestScreen
var _death_screen: DeathScreen

@onready var _ground: TileMapLayer = $Ground
@onready var _player: Player = $Player
@onready var _spawn_point: Marker2D = $SpawnPoint
@onready var _finish: Finish = $Finish


func _ready() -> void:
	var bottom := _ground.get_used_rect().end.y * _ground.tile_set.tile_size.y
	_death_y = _ground.to_global(Vector2(0.0, bottom)).y + death_margin
	_finish.reached.connect(_on_finish_reached)
	_player.died.connect(_on_player_died)

	Progress.load_mode() # Poziom uruchomiony z edytora omija menu.
	_player.unlocked_level = Progress.ability_level(_number())
	if Progress.new_game_plus:
		RenderingServer.set_default_clear_color(Progress.PLUS_BACKGROUND)

	_hud = HUD_SCENE.instantiate()
	add_child(_hud)
	_hud.setup(_player)

	_finish_screen = FINISH_SCREEN_SCENE.instantiate()
	add_child(_finish_screen)
	_finish_screen.retry_pressed.connect(_on_retry_pressed)
	_finish_screen.map_pressed.connect(go_to_map)

	_finish.chest.visible = not _chest_ability().is_empty()
	_chest_screen = CHEST_SCREEN_SCENE.instantiate()
	add_child(_chest_screen)

	_death_screen = DEATH_SCREEN_SCENE.instantiate()
	add_child(_death_screen)
	_player.death_finished.connect(_on_death_finished)
	_death_screen.restart_pressed.connect(respawn_player)
	_death_screen.map_pressed.connect(go_to_map)
	_death_screen.quit_pressed.connect(get_tree().quit)

	respawn_player()


func _exit_tree() -> void:
	get_tree().paused = false # Pauza jest wspólna dla całej gry, więc nie może zostać po poziomie.
	RenderingServer.set_default_clear_color(ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color"))


func _physics_process(_delta: float) -> void:
	# Delta jest mniejsza, gdy gra zwalnia, a klatek fizyki na sekundę jest zawsze tyle samo.
	_time += 1.0 / Engine.physics_ticks_per_second
	if _player.global_position.y > _death_y:
		_player.die(Player.DeathCause.PIT)


## Esc wraca na mapę w każdej chwili. Na ekranie wyniku gra jest zapauzowana i Esc obsługuje tam przycisk.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and key.physical_keycode == KEY_ESCAPE:
		go_to_map()


func go_to_map() -> void:
	get_tree().change_scene_to_file(MENU_PATH)


func respawn_player() -> void:
	_time = 0.0
	_death_screen.hide()
	_hud.restore()
	get_tree().call_group(Enemy.GROUP, "revive")
	_player.respawn(_spawn_point.global_position)


func _on_player_died() -> void:
	_hud.fade_out(_player.topple_time, _player.blackout_time)


func _on_death_finished() -> void:
	_death_screen.show_death(_player.death_cause, _player.can_parry())


func _on_finish_reached() -> void:
	if _player.is_dead: # Martwy gracz może jeszcze spaść na metę.
		return
	get_tree().paused = true
	var enemies := get_tree().get_nodes_in_group(Enemy.GROUP)
	var kills := enemies.filter(func(enemy: Enemy) -> bool: return enemy.is_dead).size()
	var level_name := scene_file_path.get_file().get_basename()
	var time := roundi(_time * 100.0)
	var ability := _chest_ability() # Przed zapisem, bo potem to już nie jest pierwsze przejście.
	var is_record := Records.submit(level_name, time, Progress.new_game_plus)
	if not ability.is_empty():
		_finish.chest.hide()
		_chest_screen.open(_finish.chest.get_global_transform_with_canvas(), ability)
		await _chest_screen.closed
	_finish_screen.show_result(time, kills, enemies.size(), Records.best_time(level_name, Progress.new_game_plus), is_record)


## Umiejętność, którą da ukończenie tego poziomu. Pusta, jeśli poziom już był ukończony albo nic nie odblokowuje.
## W New Game+ gracz ma już wszystko, więc skrzyń nie ma.
func _chest_ability() -> Array:
	if Progress.new_game_plus or Progress.best_time(_number()) >= 0:
		return []
	return ControlsPanel.ability_from_level(_number() + 1)


## Numer z nazwy pliku: level_03 -> 3. Dla innych nazw 0.
func _number() -> int:
	return scene_file_path.get_file().get_basename().trim_prefix("level_").to_int()


func _on_retry_pressed() -> void:
	_finish_screen.hide()
	get_tree().paused = false
	respawn_player()
