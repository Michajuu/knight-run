class_name FinishScreen
extends CanvasLayer
## Ekran po dotarciu do mety: czas, zabici wrogowie, rekord (PR) i przycisk powtórki.
## Poziom dodaje go sam i pauzuje grę, gdy ekran jest widoczny (patrz level/level.gd).

signal retry_pressed

@onready var _time: Label = %Time
@onready var _kills: Label = %Kills
@onready var _best: Label = %Best
@onready var _new_record: Label = %NewRecord
@onready var _retry: Button = %Retry
## Przez chwilę przycisk nie działa, żeby atak myszą tuż przed metą go nie kliknął.
@onready var _unlock_timer: Timer = $UnlockTimer


func _ready() -> void:
	hide()
	_retry.pressed.connect(retry_pressed.emit)
	_unlock_timer.timeout.connect(_retry.set_disabled.bind(false))


## Czasy są w setnych sekundy.
func show_result(time: int, kills: int, enemies: int, best: int, is_record: bool) -> void:
	_time.text = format_time(time)
	_kills.text = "%d / %d" % [kills, enemies]
	_best.text = format_time(best)
	_new_record.modulate.a = 1.0 if is_record else 0.0 # Ukryty napis nadal zajmuje miejsce.
	_retry.disabled = true
	_unlock_timer.start()
	show()


## 7512 -> "1:15.12"
static func format_time(time: int) -> String:
	@warning_ignore("integer_division")
	return "%d:%02d.%02d" % [time / 6000, time / 100 % 60, time % 100]
