class_name ControlsPanel
extends Control
## Okno „Sterowanie” w menu głównym. Umiejętność pojawia się na liście, gdy gracz dojdzie do jej poziomu,
## i działa od tego poziomu wzwyż, a w New Game+ wszędzie (patrz level/progress.gd).

signal closed

const LOCKED_COLOR := Color(0.5, 0.53, 0.62)
const KEYS_COLOR := Color(1.0, 0.8, 0.2)
const FONT_SIZE := 22
## Kolejno: poziom, od którego widać umiejętność, jej nazwa i przyciski.
const ABILITIES := [
	[1, "Skok", "Spacja, W, strzałka w górę"],
	[1, "Atak mieczem", "Lewy przycisk myszy, J, X"],
	[1, "Slide (w locie kucanie)", "Trzymaj S albo strzałkę w dół"],
	[Progress.DASH_LEVEL, "Dash", "Prawy przycisk myszy, K, C, a potem atak"],
	[Progress.SLAM_LEVEL, "Ground pound (w locie)", "E, L, V"],
	[Progress.PARRY_LEVEL, "Tarcza", "Trzymaj Q, I albo Z"],
]
## Widoczne zawsze.
const MAP_CONTROLS := [
	["Ruch po mapie", "Strzałki, A/D albo kliknięcie pola"],
	["Wejście do poziomu", "Enter, spacja albo kliknięcie"],
	["Powrót na mapę", "Esc"],
]

@onready var _rows: GridContainer = %Rows


func _ready() -> void:
	hide()
	%Close.pressed.connect(_close)


## Wpis umiejętności, która działa od podanego poziomu, albo pusta tablica.
static func ability_from_level(number: int) -> Array:
	for ability: Array in ABILITIES:
		if ability[0] == number:
			return ability
	return []


## unlocked_level: najwyższy poziom, do którego gracz może wejść.
func open(unlocked_level: int) -> void:
	for row in _rows.get_children():
		row.free()
	for ability: Array in ABILITIES:
		if ability[0] <= unlocked_level:
			_add_row(ability[1], ability[2], Color.WHITE, KEYS_COLOR)
		else:
			_add_row("???", "Ukończ poziom %d" % (ability[0] - 1), LOCKED_COLOR, LOCKED_COLOR)
	for control: Array in MAP_CONTROLS:
		_add_row(control[0], control[1], Color.WHITE, KEYS_COLOR)
	show()


func _close() -> void:
	hide()
	closed.emit()


func _add_row(title: String, keys: String, title_color: Color, keys_color: Color) -> void:
	_add_label(title, title_color)
	_add_label(keys, keys_color)


func _add_label(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	_rows.add_child(label)
