class_name DeathScreen
extends CanvasLayer
## Napis i przyciski po śmierci. Czerń pod nimi robi gracz (patrz player/player.gd), żeby samemu zostać widocznym.
## Poziom dodaje ten ekran sam i pokazuje go, gdy animacja śmierci się skończy (patrz level/level.gd).

signal restart_pressed
signal quit_pressed


func _ready() -> void:
	hide()
	%Restart.pressed.connect(restart_pressed.emit)
	%Quit.pressed.connect(quit_pressed.emit)
