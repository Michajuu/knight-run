class_name LevelMap
extends Control
## Mapa poziomów jak w Super Mario Bros. 3: rycerz chodzi po ścieżce między polami i wchodzi na nich do poziomów.
## Za nieukończony poziom nie da się przejść. Ukończony = ma zapisany rekord (patrz level/records.gd).

## Rycerz stanął na polu albo z niego zszedł (wtedy is_standing = false).
signal knight_moved
signal level_chosen(number: int)

const LEVEL_PATH := "res://levels/level_%02d.tscn"
const CELL := 64.0
## Pola w komórkach mapy. Pierwsze to start, kolejne to poziomy 1, 2, 3..., ostatnie rysuje się jako zamek.
## Sąsiednie pola muszą leżeć w jednej linii, w pionie albo w poziomie.
const PLACES: Array[Vector2i] = [
	Vector2i(1, 4), Vector2i(4, 4), Vector2i(4, 1), Vector2i(8, 1), Vector2i(12, 1), Vector2i(12, 4),
]
const DIRECTIONS := {
	KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT,
	KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT,
	KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP,
	KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN,
}

const FRAME_COLOR := Color(0.08, 0.1, 0.16)
const GRASS_COLOR := Color(0.42, 0.68, 0.36)
const HILL_COLOR := Color(0.34, 0.58, 0.31)
const TREE_COLOR := Color(0.2, 0.44, 0.27)
const WATER_COLOR := Color(0.35, 0.65, 0.9)
const PATH_COLOR := Color(0.95, 0.83, 0.56)
const LOCKED_PATH_COLOR := Color(0.62, 0.68, 0.44)
const OPEN_COLOR := Color(1.0, 0.8, 0.2)
const DONE_COLOR := Color(0.2, 0.45, 0.75)
const LOCKED_COLOR := Color(0.5, 0.53, 0.62)
const STONE_COLOR := Color(0.8, 0.82, 0.88)
const KNIGHT_COLOR := Color(0.3, 0.65, 1.0)

## Pole, z którego gracz ostatnio wszedł do poziomu; tam rycerz stoi po powrocie. -1 = jeszcze nie wchodził.
static var last_place := -1

## Prędkość rycerza na mapie (px/s).
@export var walk_speed := 520.0

## Numer pola, na którym stoi rycerz (w drodze: ostatnie minięte). Pole 0 to start, dalej numery poziomów.
var place := 0
var is_standing := true

var _target := 0
var _knight := Vector2.ZERO
var _time := 0.0
## Ile poziomów z rzędu jest ukończonych i najwyższe pole, do którego można dojść.
var _completed := 0
var _reachable := 0


func _ready() -> void:
	while _completed < PLACES.size() - 1 and best_time(_completed + 1) >= 0:
		_completed += 1
	_reachable = mini(_completed + 1, PLACES.size() - 1)
	place = last_place if last_place >= 0 else _completed
	_target = place
	_knight = center(place)


func _process(delta: float) -> void:
	_time += delta
	if not is_standing:
		var next := place + signi(_target - place)
		_knight = _knight.move_toward(center(next), walk_speed * delta)
		if _knight == center(next):
			place = next
			is_standing = place == _target
			if is_standing:
				knight_moved.emit()
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.physical_keycode in DIRECTIONS:
		_walk(DIRECTIONS[key.physical_keycode])
	elif key.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_choose()


## Kliknięcie w pole wysyła tam rycerza, a kliknięcie w pole, na którym stoi, zaczyna poziom.
func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or not is_standing:
		return
	for i in _reachable + 1:
		if Rect2(center(i), Vector2.ZERO).grow(CELL / 2.0).has_point(click.position):
			if i == place:
				_choose()
			else:
				_go_to(i)


## Rekord poziomu o podanym numerze albo -1.
static func best_time(number: int) -> int:
	return Records.best_time(level_path(number).get_file().get_basename())


static func level_path(number: int) -> String:
	return LEVEL_PATH % number


## Czy poziom jest już zrobiony. Wystarczy dodać jego plik, żeby mapa go wpuściła.
static func level_exists(number: int) -> bool:
	return number > 0 and ResourceLoader.exists(level_path(number))


## Środek pola (px).
static func center(number: int) -> Vector2:
	return (Vector2(PLACES[number]) + Vector2(0.5, 0.5)) * CELL


func _walk(direction: Vector2i) -> void:
	if not is_standing:
		return
	for next: int in [place + 1, place - 1]:
		if next >= 0 and next <= _reachable and (PLACES[next] - PLACES[place]).sign() == direction:
			_go_to(next)
			return


func _go_to(number: int) -> void:
	_target = number
	is_standing = false
	knight_moved.emit()


func _choose() -> void:
	if is_standing and level_exists(place):
		level_chosen.emit(place)


# --- Rysowanie ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size).grow(10.0), FRAME_COLOR)
	draw_rect(Rect2(Vector2.ZERO, size), GRASS_COLOR)
	_draw_scenery()
	for i in range(1, PLACES.size()):
		_draw_path(center(i - 1), center(i), PATH_COLOR if i <= _reachable else LOCKED_PATH_COLOR)
	_draw_start()
	for i in range(1, PLACES.size()):
		if i == PLACES.size() - 1:
			_draw_castle(center(i), _place_color(i))
		_draw_place(i)
	_draw_knight()


func _place_color(number: int) -> Color:
	if number > _reachable:
		return LOCKED_COLOR
	return DONE_COLOR if number <= _completed else OPEN_COLOR


func _draw_scenery() -> void:
	for hill: Vector3 in [Vector3(130, 130, 60), Vector3(205, 130, 40), Vector3(930, 250, 50), Vector3(400, 350, 46), Vector3(985, 80, 34)]:
		_draw_hill(Vector2(hill.x, hill.y), hill.z)
	draw_set_transform(Vector2(544, 235), 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2.ZERO, 112.0, WATER_COLOR, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	for wave: Vector2 in [Vector2(490, 225), Vector2(560, 245), Vector2(590, 215)]:
		var shift := sin(_time * 1.5 + wave.x) * 5.0
		draw_line(wave + Vector2(shift, 0.0), wave + Vector2(shift + 26.0, 0.0), Color.WHITE, 3.0)
	for tree: Vector2 in [Vector2(60, 220), Vector2(100, 235), Vector2(175, 215), Vector2(360, 190), Vector2(400, 205),
			Vector2(650, 345), Vector2(690, 355), Vector2(730, 340), Vector2(920, 355), Vector2(965, 345), Vector2(700, 180)]:
		draw_rect(Rect2(tree + Vector2(-4.0, -6.0), Vector2(8.0, 14.0)), Color(0.45, 0.3, 0.2))
		draw_colored_polygon(PackedVector2Array([tree + Vector2(-18.0, -4.0), tree + Vector2(0.0, -44.0), tree + Vector2(18.0, -4.0)]), TREE_COLOR)


func _draw_hill(bottom: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for i in 25:
		points.append(bottom + Vector2.from_angle(PI + PI * i / 24.0) * radius)
	draw_colored_polygon(points, HILL_COLOR)


func _draw_path(from: Vector2, to: Vector2, color: Color) -> void:
	var half := Vector2(11.0, 11.0)
	draw_rect(Rect2(from.min(to) - half, (to - from).abs() + half * 2.0), color)


func _draw_start() -> void:
	draw_circle(center(0), 26.0, FRAME_COLOR, true, -1.0, true)
	draw_circle(center(0), 22.0, PATH_COLOR, true, -1.0, true)
	_draw_text("START", center(0) + Vector2(0.0, 48.0), 18, FRAME_COLOR)


## Kwadratowe pole z numerem, a na ukończonym poziomie także chorągiewka.
func _draw_place(number: int) -> void:
	var middle := center(number)
	var color := _place_color(number)
	draw_rect(Rect2(middle, Vector2.ZERO).grow(28.0), FRAME_COLOR)
	draw_rect(Rect2(middle, Vector2.ZERO).grow(24.0), color)
	_draw_text(str(number), middle + Vector2(0.0, 12.0), 34, FRAME_COLOR if color == OPEN_COLOR else Color.WHITE)
	if number <= _completed:
		var pole := middle + Vector2(28.0, -20.0)
		draw_line(pole, pole + Vector2(0.0, -34.0), FRAME_COLOR, 4.0)
		draw_colored_polygon(PackedVector2Array([pole + Vector2(2.0, -34.0), pole + Vector2(26.0, -25.0), pole + Vector2(2.0, -16.0)]), Color(0.9, 0.25, 0.25))


## Zamek księżniczki stoi za ostatnim polem.
func _draw_castle(middle: Vector2, flag_color: Color) -> void:
	var left := middle + Vector2(-60.0, 28.0)
	draw_rect(Rect2(left + Vector2(14.0, -82.0), Vector2(92.0, 82.0)), STONE_COLOR.darkened(0.15))
	for x: float in [0.0, 92.0]:
		draw_rect(Rect2(left + Vector2(x, -104.0), Vector2(28.0, 104.0)), STONE_COLOR)
		draw_colored_polygon(PackedVector2Array([
			left + Vector2(x - 5.0, -104.0), left + Vector2(x + 14.0, -136.0), left + Vector2(x + 33.0, -104.0),
		]), flag_color)
	for x: float in [34.0, 54.0, 74.0]:
		draw_rect(Rect2(left + Vector2(x, -92.0), Vector2(12.0, 10.0)), STONE_COLOR.darkened(0.15))


## Pomniejszona postać gracza. Stojąc lekko podskakuje.
func _draw_knight() -> void:
	var bounce := absf(sin(_time * (5.0 if is_standing else 14.0))) * 6.0
	var feet := _knight + Vector2(0.0, 2.0 - bounce)
	draw_rect(Rect2(feet + Vector2(-17.0, -59.0), Vector2(34.0, 62.0)), FRAME_COLOR)
	draw_rect(Rect2(feet + Vector2(-14.0, -56.0), Vector2(28.0, 56.0)), KNIGHT_COLOR)
	draw_rect(Rect2(feet + Vector2(2.0, -48.0), Vector2(12.0, 8.0)), FRAME_COLOR)


## Napis wyśrodkowany w poziomie na podanym punkcie.
func _draw_text(text: String, at: Vector2, font_size: int, color: Color) -> void:
	draw_string(get_theme_default_font(), at - Vector2(100.0, 0.0), text, HORIZONTAL_ALIGNMENT_CENTER, 200.0, font_size, color)
