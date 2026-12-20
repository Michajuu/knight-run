class_name MainMenu
extends Control
## Menu główne: tytuł, mapa poziomów (patrz ui/level_map.gd) i opis pola, na którym stoi rycerz. Sterowanie i czyszczenie zapisu są w osobnych oknach.

## Ściemnienie przed wejściem do poziomu (s). Dzięki niemu spacja albo kliknięcie nie liczy się już jako skok czy atak.
@export var fade_time := 0.3

@onready var _map: LevelMap = %LevelMap
@onready var _level_name: Label = %LevelName
@onready var _controls: ControlsPanel = %ControlsPanel
@onready var _reset: ResetPanel = %ResetPanel
@onready var _fade: ColorRect = %Fade


func _ready() -> void:
	_map.knight_moved.connect(_update_info)
	_map.level_chosen.connect(_on_level_chosen)
	%Controls.pressed.connect(_on_controls_pressed)
	_controls.closed.connect(_map.set_process_unhandled_key_input.bind(true))
	%Reset.pressed.connect(_on_reset_pressed)
	_reset.confirmed.connect(_on_reset_confirmed)
	_reset.closed.connect(_map.set_process_unhandled_key_input.bind(true))
	%Quit.pressed.connect(get_tree().quit)
	_update_info()


func _update_info() -> void:
	if not _map.is_standing:
		_level_name.text = ""
	elif not LevelMap.level_exists(_map.place):
		_level_name.text = "Poziom %d: w budowie" % _map.place
	else:
		var best := Progress.best_time(_map.place)
		_level_name.text = "Poziom %d   PR: %s" % [_map.place, FinishScreen.format_time(best) if best >= 0 else "brak"]


func _on_controls_pressed() -> void:
	_map.set_process_unhandled_key_input(false)
	_controls.open(_map.reachable)


func _on_reset_pressed() -> void:
	_map.set_process_unhandled_key_input(false)
	_reset.show()


func _on_reset_confirmed() -> void:
	Records.clear()
	LevelMap.last_place = 0
	_map.reload()


func _on_level_chosen(number: int) -> void:
	_map.set_process_unhandled_key_input(false)
	LevelMap.last_place = number
	_fade.modulate.a = 0.0
	_fade.show() # Zasłania też mapę i przycisk przed kliknięciami.
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 1.0, fade_time)
	tween.tween_callback(get_tree().change_scene_to_file.bind(LevelMap.level_path(number)))
