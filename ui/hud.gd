class_name Hud
extends CanvasLayer
## Interfejs na ekranie. Poziom dodaje go sam (patrz level/level.gd).


func setup(player: Player) -> void:
	$Speedometer.player = player
	$DashIcon.player = player
