class_name Finish
extends Area2D
## Meta poziomu.

signal reached

## Widać ją tylko wtedy, gdy ukończenie poziomu da nową umiejętność (ustawia to level/level.gd).
@onready var chest: Chest = $Chest


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		reached.emit()
