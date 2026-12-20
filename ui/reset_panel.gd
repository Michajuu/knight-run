class_name ResetPanel
extends Control
## Okno w menu głównym z pytaniem, czy na pewno wyczyścić zapis. Potwierdza tylko kliknięcie, żeby nie skasować go klawiszem.

signal confirmed
signal closed


func _ready() -> void:
	hide()
	%Confirm.pressed.connect(_on_confirm_pressed)
	%Cancel.pressed.connect(_close)


func _on_confirm_pressed() -> void:
	confirmed.emit()
	_close()


func _close() -> void:
	hide()
	closed.emit()
