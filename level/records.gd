class_name Records
## Rekordy (PR): najlepszy czas każdego poziomu, w setnych sekundy. Zapisane na dysku gracza, poza projektem.

const SECTION := "best_time"
## New Game+ ma osobne rekordy.
const PLUS_SECTION := "best_time_plus"

## Testy podmieniają ten plik, żeby nie nadpisać prawdziwych rekordów.
static var path := "user://records.cfg"


## Zapisuje czas, jeśli jest lepszy od dotychczasowego (albo pierwszy). Zwraca true przy nowym rekordzie.
static func submit(level_name: String, time: int, plus := false) -> bool:
	var best := best_time(level_name, plus)
	if best >= 0 and time >= best:
		return false
	var file := ConfigFile.new()
	file.load(path) # Przy pierwszym rekordzie pliku jeszcze nie ma.
	file.set_value(_section(plus), level_name, time)
	var error := file.save(path)
	if error != OK:
		push_warning("Nie udało się zapisać rekordu: %s" % error_string(error))
	return true


## Kasuje wszystkie rekordy, a z nimi cały postęp (patrz level/progress.gd).
static func clear() -> void:
	if not FileAccess.file_exists(path):
		return
	var error := DirAccess.remove_absolute(path)
	if error != OK:
		push_warning("Nie udało się wyczyścić zapisu: %s" % error_string(error))


## Najlepszy czas poziomu albo -1, jeśli nikt go jeszcze nie przeszedł.
static func best_time(level_name: String, plus := false) -> int:
	var file := ConfigFile.new()
	file.load(path)
	return file.get_value(_section(plus), level_name, -1)


static func _section(plus: bool) -> String:
	return PLUS_SECTION if plus else SECTION
