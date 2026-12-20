class_name FinishScreen
extends CanvasLayer
## Ekran po dotarciu do mety: czas, zabici wrogowie, rekord (PR), powtórka i powrót na mapę.
## Poziom dodaje go sam i pauzuje grę, gdy ekran jest widoczny (patrz level/level.gd).

signal retry_pressed
signal map_pressed

@onready var _time: Label = %Time
@onready var _kills: Label = %Kills
@onready var _best: Label = %Best
@onready var _new_record: Label = %NewRecord
@onready var _retry: Button = %Retry
@onready var _map: Button = %Map
## Przez chwilę przyciski nie działają, żeby atak myszą tuż przed metą ich nie kliknął.
@onready var _unlock_timer: Timer = $UnlockTimer


func _ready() -> void:
	hide()
	_retry.pressed.connect(retry_pressed.emit)
	_map.pressed.connect(map_pressed.emit)
	_unlock_timer.timeout.connect(_set_locked.bind(false))


## Czasy są w setnych sekundy.
func show_result(time: int, kills: int, enemies: int, best: int, is_record: bool) -> void:
	_time.text = format_time(time)
	_kills.text = "%d / %d" % [kills, enemies]
	_best.text = format_time(best)
	_new_record.modulate.a = 1.0 if is_record else 0.0 # Ukryty napis nadal zajmuje miejsce.
	_set_locked(true)
	_unlock_timer.start()
	show()


func _set_locked(locked: bool) -> void:
	_retry.disabled = locked
	_map.disabled = locked


## 7512 -> "1:15.12"
static func format_time(time: int) -> String:
	@warning_ignore("integer_division")
	return "%d:%02d.%02d" % [time / 6000, time / 100 % 60, time % 100]
