class_name Progress
## Postęp gracza: ukończony poziom = ma zapisany rekord (patrz level/records.gd).
## Umiejętność działa od swojego poziomu wzwyż. Skok, miecz i slide działają wszędzie.
## W New Game+ wszystkie umiejętności działają na każdym poziomie, mapa jest otwarta, a rekordy są osobne.

const LEVEL_COUNT := 5
const LEVEL_NAME := "level_%02d"
## Od którego poziomu działa umiejętność.
const DASH_LEVEL := 2
const SLAM_LEVEL := 3
const PARRY_LEVEL := 4
## Tło menu i poziomów w New Game+.
const PLUS_BACKGROUND := Color(0.27, 0.15, 0.4)

## Przełącza się w menu głównym przez set_new_game_plus, a load_mode wczytuje go z zapisu.
static var new_game_plus := false


## Rekord poziomu o podanym numerze w obecnym trybie albo -1.
static func best_time(number: int) -> int:
	return Records.best_time(LEVEL_NAME % number, new_game_plus)


## Ile poziomów z rzędu, licząc od pierwszego, jest ukończonych.
static func completed_levels() -> int:
	var completed := 0
	while completed < LEVEL_COUNT and best_time(completed + 1) >= 0:
		completed += 1
	return completed


## Najwyższy poziom, do którego gracz może wejść.
static func reachable_level() -> int:
	return LEVEL_COUNT if new_game_plus else mini(completed_levels() + 1, LEVEL_COUNT)


## Poziom, według którego działają umiejętności na poziomie o podanym numerze.
static func ability_level(number: int) -> int:
	return LEVEL_COUNT if new_game_plus else number


static func set_new_game_plus(enabled: bool) -> void:
	new_game_plus = enabled
	Records.save_mode(enabled)


## Wczytuje tryb z zapisu. Jeśli doszedł nowy, nieukończony poziom, wraca zwykły tryb.
static func load_mode() -> void:
	set_new_game_plus(Records.saved_mode() and is_new_game_plus_unlocked())


## New Game+ otwiera się po ukończeniu (w zwykłym trybie) wszystkich poziomów, które już istnieją.
static func is_new_game_plus_unlocked() -> bool:
	for number in range(1, LEVEL_COUNT + 1):
		if LevelMap.level_exists(number) and Records.best_time(LEVEL_NAME % number) < 0:
			return false
	return true
