class_name Progress
## Postęp gracza: ukończony poziom = ma zapisany rekord (patrz level/records.gd).
## Dojście do poziomu odblokowuje jego umiejętność. Skok, miecz i slide działają od początku.

const LEVEL_COUNT := 5
const LEVEL_NAME := "level_%02d"
## Od którego poziomu działa umiejętność.
const DASH_LEVEL := 2
const SLAM_LEVEL := 3
const PARRY_LEVEL := 4


## Rekord poziomu o podanym numerze albo -1.
static func best_time(number: int) -> int:
	return Records.best_time(LEVEL_NAME % number)


## Ile poziomów z rzędu, licząc od pierwszego, jest ukończonych.
static func completed_levels() -> int:
	var completed := 0
	while completed < LEVEL_COUNT and best_time(completed + 1) >= 0:
		completed += 1
	return completed


## Najwyższy poziom, do którego gracz może wejść.
static func reachable_level() -> int:
	return mini(completed_levels() + 1, LEVEL_COUNT)
