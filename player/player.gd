class_name Player
extends CharacterBody2D
## Rycerz: cały czas biegnie w prawo, skacze, atakuje mieczem, dashuje we wrogów, spada na nich ground poundem i paruje tarczą.
## Od ścian, szkieletów i kolców się odbija, a inni wrogowie go spowalniają.
## Robiąc slide na zjazdach, nabiera prędkości. Punkt (0, 0) sceny to stopy postaci.

signal died
## Postać już leży, a wszystko poza kółkiem wokół niej jest czarne.
signal death_finished

## Od czego gracz zginął. Od SLIDE w dół to za mała prędkość i to, co ją ostatnio zabierało.
## Podpowiedzi do każdej przyczyny są w ui/death_screen.gd.
enum DeathCause { PIT, WALL, ENEMY, DEFLECTED, SPIKES, SLIDE, SHIELD, AIR, CLIMB }

## Co ile pikseli na trasie dasha sprawdzamy, czy gracz dotyka już wroga.
const DASH_CHECK_STEP := 16.0
## Tyle pikseli od stóp w górę musi dotknąć kolców, żeby liczyło się to jako spadnięcie na nie, a nie uderzenie z boku.
## Więcej, niż gracz przelatuje w jednej klatce ground pounda.
const SPIKE_FEET_HEIGHT := 40.0

## Prędkość biegu na starcie i po każdym odrodzeniu (px/s).
@export var base_speed := 600.0
## Najmniejsza dozwolona prędkość biegu (px/s). Spadek poniżej niej to śmierć.
@export var min_speed := 400.0
## Największa możliwa prędkość biegu (px/s).
@export var max_speed := 1000.0
## Prędkość, do której gracz sam się rozpędza na ziemi (px/s). Powyżej niej sam zwalnia.
@export var cruise_speed := 700.0
## O ile sama rośnie prędkość biegu poniżej cruise_speed w ciągu sekundy (px/s²). Działa tylko na ziemi, poza hamowaniem slide'em.
@export var speed_growth := 10.0
## O ile sama spada prędkość biegu powyżej cruise_speed w ciągu sekundy (px/s²). Działa tam, gdzie speed_growth.
@export var overspeed_loss := 30.0
## Ile prędkości biegu na sekundę traci gracz w powietrzu (px/s²).
@export var air_speed_loss := 30.0
@export var gravity := 2400.0
@export var max_fall_speed := 1400.0
## Jak szybko gracz wraca do swojej prędkości biegu, np. po odbiciu (px/s²).
@export var acceleration := 1600.0

@export_group("Zderzenia")
## Ile prędkości biegu zabiera uderzenie w ścianę, we wroga albo w kolce (px/s).
## Zabija, jeśli prędkość spadłaby przez to poniżej min_speed.
@export var wall_speed_loss := 100.0
## Prędkość odrzutu w lewo po uderzeniu w ścianę albo we wroga, który odbija ataki (px/s). Inni wrogowie nie odrzucają.
@export var wall_bounce_speed := 700.0
## Prędkość, z jaką kolce wybijają w górę gracza, który na nie spadł (px/s). Przy 650 to ok. 1,4 kafelka.
@export var spike_bounce_velocity := 650.0
@export_flags_2d_physics var spike_mask := 8

@export_group("Atak")
## Ile prędkości biegu daje zabicie wroga mieczem albo slide'em (px/s).
@export var kill_speed_gain := 100.0
## Jak daleko przed gracza sięga miecz (px).
@export var attack_reach := 80.0
## Przez ile sekund zamach zabija wrogów.
@export var attack_time := 0.15
## Ile sekund po rozpoczęciu zamachu można zacząć następny.
@export var attack_cooldown := 0.4
## Ile sekund przed zderzeniem zabicie mieczem liczy się jako „w ostatniej chwili” i daje gwiazdki.
@export var close_call_time := 0.06
@export_flags_2d_physics var enemy_mask := 4

@export_group("Parowanie")
## Ile prędkości biegu na sekundę zabiera trzymanie tarczy, na ziemi i w powietrzu (px/s²). Zastępuje zwykłe zmiany prędkości.
@export var shield_friction := 150.0

@export_group("Dash")
## Jak daleko przed graczem dash znajduje wroga (px).
@export var dash_range := 700.0
## Prędkość lotu podczas dasha (px/s).
@export var dash_speed := 2400.0
## Prędkość, z jaką gracza wyrzuca po trafieniu we wroga, w kierunku dasha (px/s).
## W poziomie wraca potem do prędkości biegu w tempie acceleration, a w górę nie przekracza jump_velocity.
@export var dash_launch_speed := 1600.0
## Ile sekund po rozpoczęciu dasha można znowu celować. Samo celowanie i jego anulowanie nic nie kosztuje.
@export var dash_cooldown := 2.0
## Tempo czasu podczas celowania (1 = normalne).
@export_range(0.05, 1.0) var aim_time_scale := 0.2

@export_group("Ground pound")
## Prędkość spadania podczas ground pounda (px/s).
@export var slam_speed := 2200.0
## Jak daleko w każdą stronę od gracza zabija fala uderzenia (px). Przy 80 to 3 slime'y stojące kafelek przy kafelku.
@export var slam_radius := 80.0
## Jak wysoko nad ziemią zabija fala uderzenia (px).
@export var slam_height := 64.0

@export_group("Podjazd")
## Ile prędkości biegu zabiera każdy piksel wysokości na podjeździe, także w slide'ie. Przy 0,4 to ok. 25 px/s na kafelek.
@export var climb_speed_loss := 0.4

@export_group("Slide")
## Ile prędkości biegu daje każdy piksel slide'u w dół zbocza. Przy 0,4 to ok. 25 px/s na kafelek.
@export var slide_speed_gain := 0.4
## Ile prędkości biegu na sekundę zabiera slide poza zjazdem (px/s²).
@export var slide_friction := 150.0
## Wysokość gracza podczas slide'u i kucania w powietrzu (px). Wysokość na stojąco to rozmiar CollisionShape2D.
@export var slide_height := 56.0
## Ile razy szersza jest postać podczas slide'u (tylko wygląd).
@export var slide_stretch := 1.3

@export_group("Wygląd")
## Skala postaci przy najszybszym spadaniu: węższa i wyższa (tylko wygląd).
@export var fall_stretch := Vector2(0.7, 1.45)
## Jak szybko postać zmienia kształt i pochylenie.
@export var tilt_response := 25.0
## Pochylenie do przodu w biegu przy max_speed (stopnie).
@export var run_lean := 18.0
## Prędkość, od której postać zaczyna się pochylać (px/s). Dalej pochylenie rośnie płynnie aż do max_speed.
@export var lean_min_speed := 700.0
## Skala postaci spłaszczonej na ścianie: węższa i trochę wyższa (tylko wygląd).
@export var wall_squash := Vector2(0.45, 1.14)
## Przez ile sekund po uderzeniu w ścianę postać zostaje spłaszczona.
@export var wall_squash_time := 0.12
## Skala postaci spłaszczonej na ziemi po ground poundzie: szersza i niższa (tylko wygląd).
@export var slam_squash := Vector2(1.5, 0.6)

@export_group("Kamera")
## O ile pikseli przed graczem jest środek ekranu przy min_speed. Dalej rośnie równo z prędkością biegu.
## Przy mniej niż 130 cel dasha mógłby być poza ekranem.
@export var camera_lead_min := 150.0
## O ile pikseli przed graczem jest środek ekranu przy max_speed.
@export var camera_lead_max := 400.0
## Jak szybko kamera dopasowuje się do nowej prędkości.
@export var camera_response := 3.0

@export_group("Śmierć")
## Przez ile sekund postać przewraca się do przodu.
@export var topple_time := 0.45
## Przez ile sekund, gdy postać już leży, wszystko poza kółkiem robi się czarne.
@export var blackout_time := 0.4
## Promień kółka wokół postaci, które zostaje widoczne, żeby było wiadomo, od czego gracz zginął (px).
@export var death_circle_radius := 150.0

@export_group("Skok")
## Prędkość wybicia w górę (px/s). Przy 900 skok ma ok. 2,5 kafelka wysokości.
@export var jump_velocity := 900.0
## Ile prędkości w górę zostaje po wcześniejszym puszczeniu przycisku (niższy skok).
@export_range(0.0, 1.0) var jump_cut := 0.45
## Przez ile sekund po zejściu z krawędzi nadal można skoczyć.
@export var coyote_time := 0.12
## Ile prędkości biegu daje skok już po zejściu z krawędzi, czyli w czasie coyote_time (px/s).
@export var coyote_speed_gain := 40.0
## Ile prędkości biegu daje skok na samym końcu zjazdu (px/s). Zastępuje coyote_speed_gain, nie sumuje się z nim.
@export var slope_end_speed_gain := 80.0
## Ile sekund przed końcem zjazdu skok liczy się już jako skok na samym końcu.
@export var slope_end_time := 0.12
## Ile sekund przed lądowaniem można wcisnąć skok, żeby zadziałał przy lądowaniu.
@export var jump_buffer_time := 0.1

## Prędkość biegu, do której gracz dąży (px/s). Chwilowa, np. w odrzucie, to velocity.x.
var speed := 0.0
## Numer poziomu, od którego zależy, które umiejętności działają; w New Game+ najwyższy (patrz level/progress.gd).
## Ustawia go poziom; bez poziomu działa wszystko.
var unlocked_level := Progress.LEVEL_COUNT

var _coyote_left := 0.0
var _jump_buffer_left := 0.0
var _jump_rising := false
## Nachylenie podłogi, na której gracz ostatnio stał (jak w _floor_slope).
var _last_slope := 0.0
## Gracz jest obniżony: robi slide, kuca w powietrzu albo nie ma miejsca, żeby wstać.
var _is_low := false
var _squash_left := 0.0
var _attack_left := 0.0
var _attack_cooldown_left := 0.0
var _is_shielding := false
var _is_aiming := false
## Gdzie znajdą się stopy gracza, gdy dash dotknie wybranego wroga.
var _dash_end := Vector2.ZERO
var _dash_target: Enemy
var _is_dashing := false
var _dash_cooldown_left := 0.0
var _is_slamming := false
## Gracz nie dotyka już kolców, które go odbiły. Dopóki dotyka, odlatując, nie odbijają go drugi raz.
var _left_spikes := true
## Od śmierci do odrodzenia gracz tylko leży (albo spada) i na nic nie reaguje.
var is_dead := false
var death_cause := DeathCause.PIT
var _death_time := 0.0
## Przy ścianie albo wrogu nie ma miejsca, żeby upaść przed siebie, więc stopy odjeżdżają do tyłu.
var _topple_slip := 0.0

@onready var _visual: Node2D = $Visual
## Trójkąt, który zastępuje postać podczas dasha (tylko wygląd).
@onready var _dash_shape: Polygon2D = $DashShape
@onready var _speed_lines: SpeedLines = $SpeedLines
@onready var _after_image: AfterImage = $AfterImage
@onready var _star_burst: StarBurst = $StarBurst
@onready var _sword: Sword = $Sword
@onready var _shield: Shield = $Shield
@onready var _dash_aim: DashAim = $DashAim
@onready var _shock_wave: ShockWave = $ShockWave
## Czerń nad całym poziomem, z okrągłą dziurą w środku.
@onready var _blackout: Polygon2D = $Blackout
@onready var _camera: Camera2D = $Camera2D
## Miejsce kamery w biegu: gracz jest na lewo od środka ekranu, tym dalej, im szybciej biegnie.
@onready var _camera_place := _camera.position
## Miejsce ręki na obrazku postaci.
@onready var _hand := _sword.position
## Miejsce tarczy na obrazku postaci.
@onready var _shield_place := _shield.position
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _shape: RectangleShape2D = _collision.shape
@onready var _half_width := _shape.size.x / 2.0
@onready var _stand_height := _shape.size.y


func _ready() -> void:
	speed = base_speed
	(_blackout.material as ShaderMaterial).set_shader_parameter("radius", death_circle_radius)
	_sword.length = _half_width + attack_reach - _hand.x


func _exit_tree() -> void:
	_stop_aiming() # Tempo czasu jest wspólne dla całej gry, więc nie może zostać zwolnione.


func can_dash() -> bool:
	return unlocked_level >= Progress.DASH_LEVEL


func can_slam() -> bool:
	return unlocked_level >= Progress.SLAM_LEVEL


func can_parry() -> bool:
	return unlocked_level >= Progress.PARRY_LEVEL


func _physics_process(delta: float) -> void:
	if is_dead:
		_fall_dead(delta)
		return
	_dash_cooldown_left = maxf(_dash_cooldown_left - delta, 0.0)
	if _is_aiming and Input.is_action_just_pressed("attack"):
		_start_dash()
	if _is_dashing:
		_dash(delta)
		return
	if Input.is_action_just_pressed("slam") and can_slam() and not is_on_floor() and velocity.x > 0.0:
		_start_slam()
	_set_low(Input.is_action_pressed("slide") or (_is_low and not _can_stand_up()))
	if velocity.x > 0.0 or _is_slamming: # W odrzucie od ściany prędkość biegu się nie zmienia.
		if _is_shielding:
			speed -= shield_friction * delta
		elif not is_on_floor():
			speed -= air_speed_loss * delta
		elif _is_low and _floor_slope() <= 0.0:
			speed -= slide_friction * delta
		else:
			var change := overspeed_loss if speed > cruise_speed else speed_growth
			speed = move_toward(speed, cruise_speed, change * delta)
		if speed < min_speed:
			die(_slowdown_cause())
			return
	if _is_slamming:
		_slam(delta)
		return
	velocity.x = move_toward(velocity.x, speed, acceleration * delta)
	var was_on_floor := is_on_floor()
	if was_on_floor:
		_coyote_left = coyote_time
		_last_slope = _floor_slope()
		velocity.y = velocity.x * _floor_slope()
	else:
		_coyote_left -= delta
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	var jumped := _update_jump(delta)

	var run_velocity := velocity.x
	var is_falling := not was_on_floor and velocity.y >= 0.0
	var previous_y := global_position.y
	move_and_slide()
	if was_on_floor and not jumped and not is_on_floor():
		# Na podjeździe Godot sam nie dociska do podłogi.
		velocity.y = maxf(velocity.y, 0.0)
		apply_floor_snap()

	if run_velocity > 0.0 and is_on_wall() and get_wall_normal().x < 0.0:
		_bounce_back(DeathCause.WALL)
		if is_dead:
			return
	elif is_on_floor():
		if not is_on_wall():
			velocity.x = run_velocity # Nachylenie podłoża nie zmienia tempa biegu.
		if was_on_floor and run_velocity > 0.0:
			var descent := global_position.y - previous_y
			if _is_low:
				_gain_slide_speed(descent)
			if descent < 0.0: # Za mała prędkość zabija w następnej klatce.
				speed += descent * climb_speed_loss

	if not _touch_spikes(is_falling):
		return
	_update_shield()
	if not _update_attack(delta):
		return
	# W odrzucie gracz przelatuje przez wrogów.
	if velocity.x > 0.0:
		var touched := _enemies_in(_body_rect())
		if _is_shielding:
			_block(touched)
		elif _is_sliding():
			if not _kill(touched):
				return
		elif not _ram(touched):
			return
	_update_aim()


func _process(delta: float) -> void:
	if is_dead:
		_animate_death(delta)
		return
	_camera_place.x = lerpf(_camera_place.x, _camera_lead(), 1.0 - exp(-camera_response * delta))
	_camera.position = _camera_place
	_visual.visible = not _is_dashing
	_dash_shape.visible = _is_dashing
	if _is_dashing:
		_dash_shape.position = _collision.position
		_dash_shape.rotation = velocity.angle() # Czubkiem w kierunku lotu.
		_after_image.follow(_dash_shape)
	var weight := 1.0 - exp(-tilt_response * delta)
	_squash_left -= delta
	if _squash_left <= 0.0:
		_visual.scale = _visual.scale.lerp(_target_scale(), weight)
		_visual.position.x = lerpf(_visual.position.x, 0.0, weight)
	_visual.skew = lerp_angle(_visual.skew, _target_lean(), weight)
	_visual.rotation = lerp_angle(_visual.rotation, atan(_floor_slope()), weight)
	# Kolizja stoi na zboczu rogiem, więc obrazek trzeba opuścić do podłoża.
	_visual.position.y = _half_width * absf(tan(_visual.rotation))
	# Miecz idzie za ręką, ale nie jest częścią obrazka, żeby się z nim nie spłaszczał.
	_sword.position = _visual.transform * _hand
	_sword.rotation = _visual.rotation
	_shield.position = _visual.transform * _shield_place
	_shield.rotation = _visual.rotation

	# Wybicie w górę nie robi pasków, tylko bieg, spadanie i dash.
	var motion := velocity if _is_dashing else Vector2(velocity.x, maxf(velocity.y, 0.0))
	_speed_lines.emit_behind(_body_rect(), motion, delta)


func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	speed = base_speed
	velocity = Vector2(speed, 0.0)
	_coyote_left = 0.0
	_jump_buffer_left = 0.0
	_jump_rising = false
	_squash_left = 0.0
	_attack_left = 0.0
	_attack_cooldown_left = 0.0
	_sword.hide()
	_is_shielding = false
	_shield.reset()
	_stop_aiming()
	_is_dashing = false
	_dash_cooldown_left = 0.0
	_is_slamming = false
	_left_spikes = true
	is_dead = false
	_blackout.hide()
	_camera_place.x = _camera_lead()
	_camera.position = _camera_place
	_visual.transform = Transform2D.IDENTITY
	_set_low(false)


## Jaka część cooldownu dasha już minęła: 0 = dash dopiero ruszył, 1 = gotowy.
func dash_charge() -> float:
	return 1.0 - _dash_cooldown_left / dash_cooldown if _dash_cooldown_left > 0.0 else 1.0


## Co właśnie spowalnia gracza. Na ziemi bez slide'u i tarczy może to być tylko podjazd.
func _slowdown_cause() -> DeathCause:
	if _is_shielding:
		return DeathCause.SHIELD
	if not is_on_floor():
		return DeathCause.AIR
	if _is_low and _floor_slope() >= 0.0:
		return DeathCause.SLIDE
	return DeathCause.CLIMB


func die(cause: DeathCause) -> void:
	if is_dead:
		return
	is_dead = true
	death_cause = cause
	_death_time = 0.0
	_stop_aiming()
	_stop_attack()
	_is_shielding = false
	_shield.reset()
	_is_dashing = false
	_is_slamming = false
	velocity = Vector2(0.0, maxf(velocity.y, 0.0))
	var forward := Vector2(_stand_height, 0.0).rotated(atan(_floor_slope()))
	var blocked := test_move(global_transform.translated(Vector2(0.0, -4.0)), forward)
	if not blocked: # Nie zasłania też wroga albo kolców, które go zabiły.
		var ahead := _rect_ahead(_stand_height)
		blocked = not _enemies_in(ahead).is_empty() or _are_spikes_in(ahead)
	_topple_slip = _stand_height if blocked else 0.0
	_visual.show()
	_dash_shape.hide()
	_blackout.modulate.a = 0.0
	_blackout.show()
	died.emit()


## Martwy gracz spada na ziemię. W przepaści przestaje, gdy i tak widać już tylko czerń.
func _fall_dead(delta: float) -> void:
	if _death_time >= topple_time + blackout_time:
		return
	velocity = Vector2(0.0, minf(velocity.y + gravity * delta, max_fall_speed))
	move_and_slide()


## Postać przewraca się wokół przedniego dolnego rogu, coraz szybciej, a potem wszystko poza kółkiem wokół niej czernieje,
## a kamera najeżdża tak, że postać leży na środku ekranu.
func _animate_death(delta: float) -> void:
	var end := topple_time + blackout_time
	if _death_time >= end:
		return
	_death_time += delta
	var fall := pow(minf(_death_time / topple_time, 1.0), 2.0)
	var slope := atan(_floor_slope())
	var angle := slope + fall * PI / 2.0
	var corner := Vector2(_half_width, 0.0)
	_visual.skew = 0.0
	_visual.scale = _visual.scale.lerp(Vector2.ONE, fall)
	_visual.rotation = angle
	_visual.position = (Vector2(0.0, _half_width * absf(tan(slope)))
			+ (corner + Vector2(-_topple_slip * fall, 0.0)).rotated(slope) - corner.rotated(angle))
	var dark := clampf((_death_time - topple_time) / blackout_time, 0.0, 1.0)
	_blackout.modulate.a = dark
	var body_center := _visual.transform * Vector2(0.0, -_stand_height / 2.0)
	_blackout.position = body_center
	_camera.position = _camera_place.lerp(body_center, smoothstep(0.0, 1.0, dark))
	if _death_time >= end:
		death_finished.emit()


## Liczy się prędkość biegu, a nie chwilowa, żeby odrzut i dash nie szarpały kamerą.
func _camera_lead() -> float:
	return remap(clampf(speed, min_speed, max_speed), min_speed, max_speed, camera_lead_min, camera_lead_max)


func _target_scale() -> Vector2:
	if _is_low:
		return Vector2(slide_stretch, slide_height / _stand_height)
	if is_on_floor():
		return Vector2.ONE
	return Vector2.ONE.lerp(fall_stretch, clampf(velocity.y / max_fall_speed, 0.0, 1.0))


## Pochylenie w biegu. Skew przesuwa tylko górę postaci, więc stopy zostają na ziemi.
func _target_lean() -> float:
	if _is_low or not is_on_floor():
		return 0.0
	return deg_to_rad(run_lean) * clampf(inverse_lerp(lean_min_speed, max_speed, velocity.x), 0.0, 1.0)


## Nachylenie podłogi: 0 = płasko, 1 = zjazd w prawo pod 45°, -1 = podjazd pod 45°.
func _floor_slope() -> float:
	var normal := get_floor_normal()
	return -normal.x / normal.y if is_on_floor() else 0.0


## Zmienia wysokość kolizji tak, żeby stopy zostały w miejscu.
func _set_low(low: bool) -> void:
	if low == _is_low:
		return
	_is_low = low
	_shape.size.y = slide_height if low else _stand_height
	_collision.position.y = -_shape.size.y / 2.0


## Czy nad obniżonym graczem jest miejsce na głowę.
func _can_stand_up() -> bool:
	var head := RectangleShape2D.new()
	head.size = Vector2(_shape.size.x - 0.5, _stand_height - slide_height)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = head
	query.transform = Transform2D(0.0, global_position + Vector2(0.0, -(slide_height + _stand_height) / 2.0))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _gain_slide_speed(descent: float) -> void:
	if descent > 0.0:
		speed = minf(speed + descent * slide_speed_gain, max_speed)


func would_wall_kill() -> bool:
	return speed - wall_speed_loss < min_speed


## Zabiera prędkość za uderzenie. Zwraca false, jeśli gracz od tego zginął.
func _lose_hit_speed(cause: DeathCause) -> bool:
	if would_wall_kill():
		die(cause)
		return false
	speed -= wall_speed_loss
	_squash_on_wall()
	return true


## Odrzut po uderzeniu w ścianę albo we wroga, który odbija ataki.
func _bounce_back(cause: DeathCause) -> void:
	if _lose_hit_speed(cause):
		velocity.x = -wall_bounce_speed


## Kolce wybijają w górę gracza, który na nie spada (także ground poundem), a bieg trwa dalej.
## Z boku odrzucają jak ściana. Jedno i drugie zabiera prędkość. Zwraca false, jeśli gracz od tego zginął.
func _touch_spikes(is_falling: bool) -> bool:
	var body := _body_rect()
	if not _are_spikes_in(body):
		_left_spikes = true
		return true
	# Odbity gracz dopiero odlatuje od kolców. Jeśli coś go zatrzymało, np. niski sufit, kolce działają znowu.
	if not _left_spikes and (velocity.x < 0.0 or velocity.y < 0.0):
		return true
	var feet := Rect2(body.position.x, body.end.y - SPIKE_FEET_HEIGHT, body.size.x, SPIKE_FEET_HEIGHT)
	if is_falling and _are_spikes_in(feet):
		_left_spikes = false
		_bounce_up()
	elif velocity.x > 0.0: # W odrzucie gracz przelatuje przez bok kolców tak jak przez wrogów.
		_left_spikes = false
		_bounce_back(DeathCause.SPIKES)
	return not is_dead


func _bounce_up() -> void:
	if not _lose_hit_speed(DeathCause.SPIKES):
		return
	if _is_slamming:
		_is_slamming = false
		velocity.x = speed
	velocity = Vector2(minf(velocity.x, speed), -spike_bounce_velocity) # Spowolnienie czuć od razu.
	_coyote_left = 0.0
	_jump_rising = false
	_squash_on_ground()


func _are_spikes_in(area: Rect2) -> bool:
	var rectangle := RectangleShape2D.new()
	rectangle.size = area.size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = rectangle
	query.transform = Transform2D(0.0, area.get_center())
	query.collision_mask = spike_mask
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


## Wróg odbija atak albo zderzenie: przeżywa, a gracz leci do tyłu i traci prędkość jak od ściany.
func _get_deflected(enemy: Enemy) -> void:
	enemy.strike()
	_stop_aiming()
	_stop_attack()
	_is_slamming = false
	if _is_dashing:
		_is_dashing = false
		_refresh_floor(false)
	velocity.y = minf(velocity.y, 0.0)
	_coyote_left = 0.0
	_jump_rising = false
	_bounce_back(DeathCause.DEFLECTED)


## Zderzenie z wrogami bez ataku: giną, ale każdy zabiera prędkość. Wróg, który odbija ataki, przeżywa i odrzuca.
## Zwraca false, jeśli gracz zginął albo został odrzucony.
func _ram(enemies: Array[Enemy]) -> bool:
	for enemy in enemies:
		if enemy.deflects_attacks:
			_get_deflected(enemy)
			return false
		if not _lose_hit_speed(DeathCause.ENEMY):
			return false
		_defeat(enemy, velocity.x)
		velocity.x = minf(velocity.x, speed) # Spowolnienie czuć od razu.
	return true


## Spłaszcza postać na ścianie albo wrogu. Od razu, bez wygładzania, bo uderzenie trwa krótko.
func _squash_on_wall() -> void:
	_squash_left = wall_squash_time
	var height := slide_height / _stand_height if _is_low else 1.0
	_visual.scale = Vector2(wall_squash.x, height * wall_squash.y)
	_visual.skew = 0.0
	# Prawy bok zostaje przy ścianie.
	_visual.position.x = _half_width * (1.0 - wall_squash.x)


## Slide to obniżona postać na ziemi. W powietrzu to tylko kucanie.
func _is_sliding() -> bool:
	return _is_low and is_on_floor()


func _body_rect() -> Rect2:
	return Rect2(_collision.global_position - _shape.size / 2.0, _shape.size)


## Prostokąt gracza przedłużony w prawo o distance, a na zjeździe także w dół, wzdłuż zbocza.
func _rect_ahead(distance: float) -> Rect2:
	var body := _body_rect()
	var ahead := Vector2(distance, distance * maxf(_floor_slope(), 0.0))
	return body.merge(Rect2(body.position + ahead, body.size))


## Tarcza jest w górze tak długo, jak gracz trzyma przycisk. Slide ją blokuje tak samo jak miecz.
func _update_shield() -> void:
	var up := Input.is_action_pressed("parry") and can_parry() and not _is_sliding()
	if up == _is_shielding:
		return
	_is_shielding = up
	if up:
		_stop_attack()
		_shield.raise_up()
	else:
		_shield.lower()


func _stop_shield() -> void:
	_is_shielding = false
	_shield.lower()


## Tarcza zabija wrogów, którzy sami atakują (deflects_attacks), i daje za to prędkość jak slide.
## Od innych gracz się odbija bez straty prędkości, a oni przeżywają.
func _block(enemies: Array[Enemy]) -> void:
	var blocked := false
	for enemy in enemies:
		if enemy.deflects_attacks:
			_defeat(enemy, velocity.x)
			speed = minf(speed + kill_speed_gain, max_speed)
			_shield.flash()
		else:
			blocked = true
	if blocked:
		_squash_on_wall()
		velocity.x = -wall_bounce_speed


func _stop_attack() -> void:
	_attack_left = 0.0
	_sword.hide()


## Zwraca false, jeśli wróg odbił atak.
func _update_attack(delta: float) -> bool:
	_attack_left -= delta
	_attack_cooldown_left -= delta
	if _is_sliding():
		_attack_left = 0.0 # Slide blokuje miecz i przerywa zaczęty zamach.
	elif Input.is_action_just_pressed("attack") and _attack_cooldown_left <= 0.0 and not _is_shielding:
		_attack_left = attack_time
		_attack_cooldown_left = attack_cooldown
	if _attack_left <= 0.0:
		_sword.hide()
		return true

	_sword.show_swing(1.0 - _attack_left / attack_time)
	# Miecz obejmuje też samego gracza, żeby nie ominął wroga tuż przy nim.
	return _kill(_enemies_in(_rect_ahead(attack_reach)))


## Wspólne dla każdej śmierci wroga od gracza, także od zderzenia.
func _defeat(enemy: Enemy, run_velocity: float) -> void:
	enemy.die(run_velocity)
	if enemy.refills_dash:
		_dash_cooldown_left = 0.0


## Zabija wrogów i daje za każdego prędkość. Gwiazdki są tylko za zabicie mieczem
## w ostatniej chwili przed zderzeniem albo slide'em na zboczu. Dash i ground pound ich nie dają.
## Zwraca false, jeśli któryś wróg odbił atak, czyli gracz leci do tyłu albo od tego zginął. Pozostali trafieni i tak giną.
func _kill(enemies: Array[Enemy]) -> bool:
	if enemies.is_empty():
		return true
	var deflector: Enemy
	var run_velocity := speed if _is_slamming else velocity.x # Ground pound na chwilę zatrzymuje bieg.
	var about_to_hit := _enemies_in(_rect_ahead(maxf(velocity.x, 0.0) * close_call_time))
	for enemy in enemies:
		if enemy.deflects_attacks:
			deflector = enemy
			continue
		var stylish := not _is_dashing and not _is_slamming and (_is_on_slope(enemy) if _is_sliding() else enemy in about_to_hit)
		_defeat(enemy, run_velocity)
		speed = minf(speed + kill_speed_gain, max_speed)
		if stylish:
			_star_burst.burst(enemy.global_position, velocity.x, true)
	if deflector and velocity.x >= 0.0: # W odrzucie gracz nie może zostać odbity drugi raz.
		_get_deflected(deflector)
		return false
	return true


func _is_on_slope(enemy: Enemy) -> bool:
	var feet := enemy.global_position
	var margin := Vector2(0.0, 16.0)
	var query := PhysicsRayQueryParameters2D.create(feet - margin, feet + margin, collision_mask, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and absf(hit.normal.x) > 0.1


## Żywi wrogowie, którzy dotykają prostokąta area (we współrzędnych świata), obróconego o angle wokół jego środka.
func _enemies_in(area: Rect2, angle := 0.0) -> Array[Enemy]:
	var rectangle := RectangleShape2D.new()
	rectangle.size = area.size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = rectangle
	query.transform = Transform2D(angle, area.get_center())
	query.collision_mask = enemy_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var enemies: Array[Enemy] = []
	for hit in get_world_2d().direct_space_state.intersect_shape(query):
		var enemy := hit.collider as Enemy
		if enemy and not enemy.is_dead:
			enemies.append(enemy)
	return enemies


## Przycisk dasha włącza i wyłącza celowanie. Celowanie kończy się też samo, gdy nie ma w kogo
## celować albo gracz się odbije. W czasie cooldownu się nie włącza.
func _update_aim() -> void:
	if Input.is_action_just_pressed("dash") and can_dash():
		_is_aiming = not _is_aiming and _dash_cooldown_left <= 0.0
	if not _is_aiming:
		_stop_aiming()
		return
	var target := _find_dash_target() if velocity.x > 0.0 else null
	if not target:
		_stop_aiming()
		return
	Engine.time_scale = aim_time_scale
	_dash_target = target
	_dash_aim.show_aim(_collision.global_position, _dash_end + _collision.position, target.center())


func _stop_aiming() -> void:
	_is_aiming = false
	Engine.time_scale = 1.0
	_dash_aim.hide()


## Najbliższy żywy wróg przed graczem, na ziemi albo w powietrzu, do którego da się dolecieć w prostej linii.
func _find_dash_target() -> Enemy:
	var from := _collision.global_position
	var enemies: Array[Enemy] = []
	for enemy: Enemy in get_tree().get_nodes_in_group(Enemy.GROUP):
		var center := enemy.center()
		if not enemy.is_dead and center.x > from.x and center.distance_to(from) <= dash_range:
			enemies.append(enemy)
	enemies.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return a.center().distance_squared_to(from) < b.center().distance_squared_to(from))
	for enemy in enemies:
		if _aim_at(enemy):
			return enemy
	return null


## Sprawdza, czy ciało gracza doleci do wroga w prostej linii, nie zahaczając o teren.
## Jeśli tak, zapisuje koniec trasy w _dash_end.
func _aim_at(enemy: Enemy) -> bool:
	var body := _body_rect()
	var way := _dash_feet_at(enemy) - global_position
	var steps := ceili(way.length() / DASH_CHECK_STEP)
	for i in range(1, steps + 1):
		var motion := way * i / steps
		if enemy in _enemies_in(Rect2(body.position + motion, body.size)):
			if not _is_way_clear(motion):
				return false
			_dash_end = global_position + motion
			return true
	return false


## Gdzie celują stopy: środkiem ciała w środek wroga, ale nie niżej niż podłoże pod wrogiem.
func _dash_feet_at(enemy: Enemy) -> Vector2:
	var center := enemy.center()
	var feet := center - _collision.position
	for side: float in [-_half_width, 0.0, _half_width]: # Na zboczu gracz stoi rogiem, a nie środkiem.
		var top := center + Vector2(side, 0.0)
		var query := PhysicsRayQueryParameters2D.create(top, Vector2(top.x, feet.y), collision_mask, [get_rid()])
		var hit := get_world_2d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			feet.y = minf(feet.y, hit.position.y)
	return feet


## Czy ciało przesunie się o motion bez dotknięcia terenu.
func _is_way_clear(motion: Vector2) -> bool:
	var body := RectangleShape2D.new()
	body.size = _shape.size - Vector2(2.0, 2.0) # Bez brzegów, żeby nie przeszkadzała podłoga pod stopami.
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body
	query.transform = Transform2D(0.0, _collision.global_position)
	query.motion = motion
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.cast_motion(query)[0] >= 1.0


func _start_dash() -> void:
	_stop_aiming()
	_is_dashing = true
	_dash_cooldown_left = dash_cooldown
	_after_image.start(_collision.global_position)
	_stop_attack()
	_stop_shield()
	_jump_buffer_left = 0.0
	_jump_rising = false


## Leci prosto do wroga i zabija go przy dotknięciu. Cel może się ruszać, np. spadać,
## więc kurs poprawia co klatkę, a gdy teren zasłoni wroga, leci do ostatniego dobrego miejsca.
func _dash(delta: float) -> void:
	_aim_at(_dash_target)
	var from := global_position
	global_position = from.move_toward(_dash_end, dash_speed * delta)
	velocity = (global_position - from) / delta
	if not _kill(_enemies_in(_body_rect())):
		return
	if _dash_target.is_dead or global_position.is_equal_approx(_dash_end):
		_end_dash()


## Po trafieniu wyrzuca gracza dalej w kierunku lotu. Bez trafienia gracz po prostu biegnie dalej.
func _end_dash() -> void:
	_is_dashing = false
	_sword.hide()
	var launch := Vector2(speed, 0.0)
	if _dash_target.is_dead:
		launch = velocity.normalized() * dash_launch_speed
		launch = Vector2(maxf(launch.x, speed), maxf(launch.y, -jump_velocity))
	_refresh_floor(launch.y < 0.0)
	velocity = launch
	_coyote_left = 0.0


## Prawie pusty ruch odświeża is_on_floor(), które pamięta jeszcze miejsce sprzed dasha.
## Przy wyrzucie w górę musi iść w górę, żeby Godot nie przyciągnął gracza do pobliskiej podłogi.
func _refresh_floor(launched_up: bool) -> void:
	velocity = Vector2.UP if launched_up else Vector2.ZERO
	move_and_slide()


func _start_slam() -> void:
	_stop_aiming()
	_is_slamming = true
	_stop_attack()
	_stop_shield()
	_coyote_left = 0.0
	_jump_rising = false


## Spada pionowo, zabijając wrogów po drodze. Po lądowaniu od razu biegnie dalej ze swoją prędkością.
func _slam(delta: float) -> void:
	_attack_cooldown_left -= delta
	_update_jump(delta) # Zapamiętuje skok wciśnięty tuż przed lądowaniem.
	velocity = Vector2(0.0, slam_speed)
	move_and_slide()
	if not _kill(_enemies_in(_body_rect())):
		return
	if not _touch_spikes(true) or not _is_slamming: # Kolce przerywają ground pound.
		return
	if is_on_floor():
		_land_slam()


## Fala uderzenia zabija wrogów po obu stronach gracza, a na zboczu idzie wzdłuż niego.
func _land_slam() -> void:
	var angle := atan(_floor_slope())
	# Na zboczu gracz stoi rogiem, więc ziemia pod jego środkiem jest niżej.
	var ground := global_position + Vector2(0.0, _half_width * absf(_floor_slope()))
	var size := Vector2(slam_radius * 2.0, slam_height)
	var center := ground + Vector2(0.0, -slam_height / 2.0).rotated(angle)
	_shock_wave.burst(ground, slam_radius, angle)
	if not _kill(_enemies_in(Rect2(center - size / 2.0, size), angle)):
		return
	_is_slamming = false
	velocity = Vector2(speed, 0.0)
	_squash_on_ground()


func _squash_on_ground() -> void:
	_squash_left = wall_squash_time
	var height := slide_height / _stand_height if _is_low else 1.0
	_visual.scale = Vector2(slam_squash.x, height * slam_squash.y)
	_visual.skew = 0.0
	_visual.position.x = 0.0


## Skok w ostatniej chwili, z końca zjazdu albo już za krawędzią, daje prędkość i gwiazdki.
func _reward_jump() -> void:
	var gain := 0.0
	if _is_at_slope_end():
		gain = slope_end_speed_gain
	elif not is_on_floor():
		gain = coyote_speed_gain
	if gain > 0.0:
		speed = minf(speed + gain, max_speed)
		_star_burst.burst(global_position, velocity.x)


## Czy gracz zaraz zbiegnie ze zjazdu albo właśnie wypadł z niego w powietrze.
func _is_at_slope_end() -> bool:
	if velocity.x <= 0.0 or _last_slope < 0.1:
		return false
	if not is_on_floor():
		return true
	# Na zjeździe gracz stoi na lewym rogu. Szukamy zbocza tam, gdzie róg byłby za slope_end_time.
	var distance := velocity.x * slope_end_time
	var ahead := global_position + Vector2(distance - _half_width, distance * _last_slope)
	var margin := Vector2(0.0, 16.0)
	var query := PhysicsRayQueryParameters2D.create(ahead - margin, ahead + margin, collision_mask, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.normal.x < 0.1


## Zwraca true, jeśli gracz wybił się w tej klatce.
func _update_jump(delta: float) -> bool:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left -= delta

	var jumped := _jump_buffer_left > 0.0 and _coyote_left > 0.0
	if jumped:
		_reward_jump()
		velocity.y = -jump_velocity
		_jump_buffer_left = 0.0
		_coyote_left = 0.0
		_jump_rising = true

	if _jump_rising:
		if velocity.y >= 0.0:
			_jump_rising = false
		elif not Input.is_action_pressed("jump"):
			velocity.y *= jump_cut
			_jump_rising = false
	return jumped
