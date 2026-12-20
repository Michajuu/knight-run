class_name DeathScreen
extends CanvasLayer
## Napis, podpowiedź zależna od przyczyny śmierci i przyciski. Czerń pod nimi robi gracz (patrz player/player.gd), żeby samemu zostać widocznym.
## Poziom dodaje ten ekran sam i pokazuje go, gdy animacja śmierci się skończy (patrz level/level.gd).

signal restart_pressed
signal map_pressed
signal quit_pressed

## Każda podpowiedź musi zmieścić się w jednym wierszu. Kolejne śmierci od tego samego pokazują je po kolei.
const HINTS := {
	Player.DeathCause.PIT: [
		"Przeskocz przepaść (Spacja). Im szybciej biegniesz, tym dalej skaczesz.",
		"Tuż za krawędzią możesz jeszcze skoczyć, a taki skok daje prędkość.",
	],
	Player.DeathCause.WALL: [
		"Uderzenie w ścianę zabija, gdy liczba prędkości jest czerwona.",
		"Ścianę przeskocz (Spacja), a pod niskim sufitem zrób slide (S).",
	],
	Player.DeathCause.ENEMY: [
		"Zabij wroga mieczem (lewy przycisk myszy), zanim go dotkniesz.",
		"Zderzenie z wrogiem zabija, gdy liczba prędkości jest czerwona.",
		"Wroga możesz też przeskoczyć (Spacja) albo zabić slide'em (S).",
	],
	Player.DeathCause.DEFLECTED: [
		"Szkielet odbija ataki. Pokonasz go, trzymając tarczę (Q).",
		"Szkieleta możesz też przeskoczyć (Spacja).",
	],
	Player.DeathCause.SPIKES: [
		"Kolce zabijają, gdy liczba prędkości jest czerwona. Przeskocz je (Spacja).",
		"Kolców nie da się zniszczyć. Odbijają nawet ground pound.",
	],
	Player.DeathCause.SLIDE: [
		"Za wolno! Slide przyspiesza na zjazdach, a wszędzie indziej hamuje.",
	],
	Player.DeathCause.SHIELD: [
		"Za wolno! Tarcza zabiera prędkość, więc podnoś ją tuż przed szkieletem.",
	],
	Player.DeathCause.AIR: [
		"Za wolno! W powietrzu tracisz prędkość. Odzyskasz ją, zabijając wrogów.",
	],
	Player.DeathCause.CLIMB: [
		"Za wolno! Podjazd zabiera prędkość. Rozpędź się przed nim, zabijając wrogów.",
	],
}

## Dopóki tarcza jest zablokowana, nie ma co jej podpowiadać.
const DEFLECTED_HINTS_WITHOUT_SHIELD := ["Szkielet odbija ataki. Przeskocz go (Spacja)."]

## Ile razy gracz zginął już od danej przyczyny.
var _times_shown := {}


func _ready() -> void:
	hide()
	%Restart.pressed.connect(restart_pressed.emit)
	%Map.pressed.connect(map_pressed.emit)
	%Quit.pressed.connect(quit_pressed.emit)


func show_death(cause: Player.DeathCause, can_parry: bool) -> void:
	var hints: Array = HINTS[cause]
	if cause == Player.DeathCause.DEFLECTED and not can_parry:
		hints = DEFLECTED_HINTS_WITHOUT_SHIELD
	var times: int = _times_shown.get(cause, 0)
	_times_shown[cause] = times + 1
	%Hint.text = hints[times % hints.size()]
	show()
