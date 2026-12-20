class_name Hud
extends CanvasLayer
## Interfejs na ekranie. Poziom dodaje go sam (patrz level/level.gd).


var _fade: Tween


func setup(player: Player) -> void:
	$Speedometer.player = player
	$DashIcon.player = player


## Znika razem z resztą świata, gdy gracz ginie.
func fade_out(delay: float, time: float) -> void:
	_fade = create_tween().set_parallel()
	for child: Control in get_children():
		_fade.tween_property(child, "modulate:a", 0.0, time).set_delay(delay)


func restore() -> void:
	if _fade:
		_fade.kill()
	for child: Control in get_children():
		child.modulate.a = 1.0
