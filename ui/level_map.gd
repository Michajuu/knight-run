class_name LevelMap
extends Control
## Mapa poziomów jak w Super Mario Bros. 3: rycerz chodzi po prostej ścieżce między polami i wchodzi na nich do poziomów.
## Za nieukończony poziom nie da się przejść, chyba że w New Game+. Ukończony = ma zapisany rekord (patrz level/progress.gd).

## Rycerz stanął na polu albo z niego zszedł (wtedy is_standing = false).
signal knight_moved
signal level_chosen(number: int)

const LEVEL_PATH := "res://levels/" + Progress.LEVEL_NAME + ".tscn"
const FIELD_SIZE := 64.0
## Przyciski ruchu: 1 = w prawo, -1 = w lewo.
const DIRECTIONS := {KEY_RIGHT: 1, KEY_D: 1, KEY_LEFT: -1, KEY_A: -1}

const FRAME_COLOR := Color(0.08, 0.1, 0.16)
const PATH_COLOR := Color(0.95, 0.83, 0.56)
const LOCKED_PATH_COLOR := Color(0.3, 0.34, 0.45)
const OPEN_COLOR := Color(1.0, 0.8, 0.2)
const DONE_COLOR := Color(0.2, 0.45, 0.75)
const LOCKED_COLOR := Color(0.5, 0.53, 0.62)
const TEXT_COLOR := Color(0.85, 0.85, 0.9)
const KNIGHT_COLOR := Color(0.3, 0.65, 1.0)

## Pole, z którego gracz ostatnio wszedł do poziomu; tam rycerz stoi po powrocie. 0 = jeszcze nie wchodził.
static var last_place := 0

## Prędkość rycerza na mapie (px/s).
@export var walk_speed := 520.0

## Numer poziomu, na którego polu stoi rycerz (w drodze: ostatnie minięte).
var place := 1
var is_standing := true
## Najwyższy poziom, do którego można dojść.
var reachable := 1

var _target := 1
var _knight := Vector2.ZERO
var _time := 0.0
## Numery ukończonych poziomów, do których można dojść.
var _completed: Array[int] = []


func _ready() -> void:
	Progress.load_mode()
	reload()


## Wczytuje postęp i stawia rycerza na jego polu.
func reload() -> void:
	reachable = Progress.reachable_level()
	_completed.assign(range(1, reachable + 1).filter(func(number: int) -> bool: return Progress.best_time(number) >= 0))
	place = last_place if last_place > 0 else maxi(Progress.completed_levels(), 1)
	place = mini(place, reachable) # Po wyjściu z New Game+ dalsze pola mogą być znowu zamknięte.
	_target = place
	_knight = center(place)
	is_standing = true
	knight_moved.emit()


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
	for i in range(1, reachable + 1):
		if Rect2(center(i), Vector2.ZERO).grow(FIELD_SIZE / 2.0).has_point(click.position):
			if i == place:
				_choose()
			else:
				_go_to(i)


static func level_path(number: int) -> String:
	return LEVEL_PATH % number


## Czy poziom jest już zrobiony. Wystarczy dodać jego plik, żeby mapa go wpuściła.
static func level_exists(number: int) -> bool:
	return ResourceLoader.exists(level_path(number))


## Środek pola (px). Pola leżą w poziomej linii, w równych odstępach na całą szerokość mapy.
func center(number: int) -> Vector2:
	var margin := FIELD_SIZE / 2.0
	return Vector2(lerpf(margin, size.x - margin, (number - 1.0) / (Progress.LEVEL_COUNT - 1.0)), size.y / 2.0)


func _walk(direction: int) -> void:
	var next := place + direction
	if is_standing and next >= 1 and next <= reachable:
		_go_to(next)


func _go_to(number: int) -> void:
	_target = number
	is_standing = false
	knight_moved.emit()


func _choose() -> void:
	if is_standing and level_exists(place):
		level_chosen.emit(place)


# --- Rysowanie ---

func _draw() -> void:
	for i in range(2, Progress.LEVEL_COUNT + 1):
		_draw_path(center(i - 1), center(i), PATH_COLOR if i <= reachable else LOCKED_PATH_COLOR)
	for i in range(1, Progress.LEVEL_COUNT + 1):
		_draw_place(i)
	_draw_knight()


func _place_color(number: int) -> Color:
	if number > reachable:
		return LOCKED_COLOR
	return DONE_COLOR if number in _completed else OPEN_COLOR


func _draw_path(from: Vector2, to: Vector2, color: Color) -> void:
	var half := Vector2(11.0, 11.0)
	draw_rect(Rect2(from.min(to) - half, (to - from).abs() + half * 2.0), color)


## Kwadratowe pole z numerem, a na ukończonym poziomie także chorągiewka.
func _draw_place(number: int) -> void:
	var middle := center(number)
	var color := _place_color(number)
	draw_rect(Rect2(middle, Vector2.ZERO).grow(28.0), FRAME_COLOR)
	draw_rect(Rect2(middle, Vector2.ZERO).grow(24.0), color)
	_draw_text(str(number), middle + Vector2(0.0, 12.0), 34, FRAME_COLOR if color == OPEN_COLOR else Color.WHITE)
	if number in _completed:
		var pole := middle + Vector2(28.0, -20.0)
		draw_line(pole, pole + Vector2(0.0, -34.0), TEXT_COLOR, 4.0)
		draw_colored_polygon(PackedVector2Array([pole + Vector2(2.0, -34.0), pole + Vector2(26.0, -25.0), pole + Vector2(2.0, -16.0)]), Color(0.9, 0.25, 0.25))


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
