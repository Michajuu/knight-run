class_name Player
extends CharacterBody2D
## Rycerz: cały czas biegnie w prawo, skacze, atakuje mieczem i dashuje we wrogów, a od ścian i wrogów się odbija.
## Robiąc slide na zjazdach, nabiera prędkości. Punkt (0, 0) sceny to stopy postaci.

signal died

## Co ile pikseli liczone są punkty trasy dasha.
const DASH_PATH_STEP := 16.0

## Prędkość biegu na starcie i po każdym odrodzeniu (px/s).
@export var base_speed := 600.0
## Najmniejsza dozwolona prędkość biegu (px/s). Spadek poniżej niej to śmierć.
@export var min_speed := 400.0
## Największa możliwa prędkość biegu (px/s).
@export var max_speed := 1000.0
## O ile sama rośnie prędkość biegu w ciągu sekundy (px/s²). Działa tylko na ziemi, poza hamowaniem slide'em.
@export var speed_growth := 10.0
## Ile prędkości biegu na sekundę traci gracz w powietrzu (px/s²).
@export var air_speed_loss := 30.0
@export var gravity := 2400.0
@export var max_fall_speed := 1400.0
## Jak szybko gracz wraca do swojej prędkości biegu, np. po odbiciu (px/s²).
@export var acceleration := 1600.0

@export_group("Ściany")
## Ile prędkości biegu zabiera uderzenie w ścianę albo we wroga (px/s).
## Zabija, jeśli prędkość spadłaby przez to poniżej min_speed.
@export var wall_speed_loss := 100.0
## Prędkość odrzutu w lewo po uderzeniu w ścianę albo we wroga (px/s).
@export var wall_bounce_speed := 700.0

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

@export_group("Dash")
## Jak daleko przed graczem dash znajduje wroga (px).
@export var dash_range := 700.0
## Prędkość lotu podczas dasha (px/s).
@export var dash_speed := 2400.0
## Tempo czasu podczas celowania (1 = normalne).
@export_range(0.05, 1.0) var aim_time_scale := 0.2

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
var _is_aiming := false
## Kolejne położenia stóp na trasie do wybranego wroga. W trakcie dasha: to, co zostało do przelecenia.
var _dash_path := PackedVector2Array()
var _is_dashing := false

@onready var _visual: Node2D = $Visual
@onready var _speed_lines: SpeedLines = $SpeedLines
@onready var _star_burst: StarBurst = $StarBurst
@onready var _sword: Sword = $Sword
@onready var _dash_aim: DashAim = $DashAim
## Miejsce ręki na obrazku postaci.
@onready var _hand := _sword.position
@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _shape: RectangleShape2D = _collision.shape
@onready var _half_width := _shape.size.x / 2.0
@onready var _stand_height := _shape.size.y


func _ready() -> void:
	speed = base_speed
	_sword.length = _half_width + attack_reach - _hand.x


func _exit_tree() -> void:
	_stop_aiming() # Tempo czasu jest wspólne dla całej gry, więc nie może zostać zwolnione.


func _physics_process(delta: float) -> void:
	if _is_aiming and Input.is_action_just_pressed("attack"):
		_start_dash()
	if _is_dashing:
		_dash(delta)
		return
	_set_low(Input.is_action_pressed("slide") or (_is_low and not _can_stand_up()))
	if velocity.x > 0.0: # W odrzucie od ściany prędkość biegu się nie zmienia.
		if not is_on_floor():
			speed -= air_speed_loss * delta
		elif _is_low and _floor_slope() <= 0.0:
			speed -= slide_friction * delta
		else:
			speed = minf(speed + speed_growth * delta, max_speed)
		if speed < min_speed:
			die()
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
	var previous_y := global_position.y
	move_and_slide()
	if was_on_floor and not jumped and not is_on_floor():
		# Na podjeździe Godot sam nie dociska do podłogi.
		velocity.y = maxf(velocity.y, 0.0)
		apply_floor_snap()

	if run_velocity > 0.0 and is_on_wall() and get_wall_normal().x < 0.0:
		_bounce_back()
	elif is_on_floor():
		if not is_on_wall():
			velocity.x = run_velocity # Nachylenie podłoża nie zmienia tempa biegu.
		if _is_low and was_on_floor and run_velocity > 0.0:
			_gain_slide_speed(global_position.y - previous_y)

	_update_attack(delta)
	# W odrzucie gracz przelatuje przez wrogów, inaczej ten sam wróg uderzałby go co klatkę.
	if velocity.x > 0.0:
		var touched := _enemies_in(_body_rect())
		if _is_sliding():
			_kill(touched)
		elif not touched.is_empty():
			_bounce_back()
	_update_aim()


func _process(delta: float) -> void:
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
	_stop_aiming()
	_is_dashing = false
	_set_low(false)


func die() -> void:
	died.emit()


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


## Odrzut po uderzeniu w ścianę albo we wroga.
func _bounce_back() -> void:
	if would_wall_kill():
		die()
		return
	speed -= wall_speed_loss
	velocity.x = -wall_bounce_speed
	_squash_on_wall()


## Spłaszcza postać od razu, bez wygładzania, bo odrzut zaraz zabiera ją od ściany.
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


func _update_attack(delta: float) -> void:
	_attack_left -= delta
	_attack_cooldown_left -= delta
	if _is_sliding():
		_attack_left = 0.0 # Slide blokuje miecz i przerywa zaczęty zamach.
	elif Input.is_action_just_pressed("attack") and _attack_cooldown_left <= 0.0:
		_attack_left = attack_time
		_attack_cooldown_left = attack_cooldown
	if _attack_left <= 0.0:
		_sword.hide()
		return

	_sword.show_swing(1.0 - _attack_left / attack_time)
	# Miecz obejmuje też samego gracza, żeby nie ominął wroga tuż przy nim.
	_kill(_enemies_in(_rect_ahead(attack_reach)))


## Zabija wrogów i daje za każdego prędkość. Gwiazdki są tylko za zabicie mieczem
## w ostatniej chwili przed zderzeniem albo slide'em na zboczu. Dash ich nie daje.
func _kill(enemies: Array[Enemy]) -> void:
	if enemies.is_empty():
		return
	var about_to_hit := _enemies_in(_rect_ahead(maxf(velocity.x, 0.0) * close_call_time))
	for enemy in enemies:
		var stylish := not _is_dashing and (_is_on_slope(enemy) if _is_sliding() else enemy in about_to_hit)
		enemy.die(velocity.x)
		speed = minf(speed + kill_speed_gain, max_speed)
		if stylish:
			_star_burst.burst(enemy.global_position, velocity.x, true)


func _is_on_slope(enemy: Enemy) -> bool:
	var feet := enemy.global_position
	var margin := Vector2(0.0, 16.0)
	var query := PhysicsRayQueryParameters2D.create(feet - margin, feet + margin, collision_mask, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and absf(hit.normal.x) > 0.1


## Żywi wrogowie, którzy dotykają prostokąta area (we współrzędnych świata).
func _enemies_in(area: Rect2) -> Array[Enemy]:
	var rectangle := RectangleShape2D.new()
	rectangle.size = area.size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = rectangle
	query.transform = Transform2D(0.0, area.get_center())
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
## celować albo gracz się odbije.
func _update_aim() -> void:
	if Input.is_action_just_pressed("dash"):
		_is_aiming = not _is_aiming
	if not _is_aiming:
		_stop_aiming()
		return
	var target := _find_dash_target() if velocity.x > 0.0 else null
	if not target:
		_stop_aiming()
		return
	Engine.time_scale = aim_time_scale
	var body_path := PackedVector2Array()
	for feet in _dash_path:
		body_path.append(feet + _collision.position)
	_dash_aim.show_aim(body_path, target.center())


func _stop_aiming() -> void:
	_is_aiming = false
	Engine.time_scale = 1.0
	_dash_aim.hide()


## Najbliższy żywy wróg przed graczem, do którego da się dolecieć. Zapisuje trasę w _dash_path.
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
		_dash_path = _dash_path_to(enemy)
		if not _dash_path.is_empty():
			return enemy
	return null


## Trasa stóp gracza do miejsca, w którym dotyka wroga. Pusta, jeśli teren zasłania wroga albo blokuje lot.
func _dash_path_to(enemy: Enemy) -> PackedVector2Array:
	var center := enemy.center()
	var ray := PhysicsRayQueryParameters2D.create(_collision.global_position, center, collision_mask, [get_rid()])
	if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
		return PackedVector2Array()

	var body := _body_rect()
	var feet := global_position
	var path := PackedVector2Array([feet])
	for i in ceili(dash_range * 1.5 / DASH_PATH_STEP):
		var next := _slide_along_terrain(feet, (center - _collision.position - feet).limit_length(DASH_PATH_STEP))
		if next.distance_to(feet) < 1.0:
			break
		feet = next
		path.append(feet)
		if enemy in _enemies_in(Rect2(body.position + feet - global_position, body.size)):
			return path
	return PackedVector2Array()


## Gdzie znajdą się stopy po przesunięciu o motion, jeśli ciało ześlizguje się po terenie.
## Róg ściany omija górą albo dołem, zależnie od tego, czy zahacza o niego nogami, czy głową.
func _slide_along_terrain(feet: Vector2, motion: Vector2) -> Vector2:
	var query := PhysicsTestMotionParameters2D.new()
	var result := PhysicsTestMotionResult2D.new()
	for i in 3:
		query.from = Transform2D(0.0, feet)
		query.motion = motion
		if not PhysicsServer2D.body_test_motion(get_rid(), query, result):
			return feet + motion
		feet += result.get_travel()
		var normal := result.get_collision_normal()
		motion = result.get_remainder().slide(normal)
		if absf(normal.x) > 0.9:
			var hits_legs := result.get_collision_point().y > feet.y + _collision.position.y
			motion = Vector2(0.0, result.get_remainder().length() * (-1.0 if hits_legs else 1.0))
	return feet


func _start_dash() -> void:
	_stop_aiming()
	_is_dashing = true
	_attack_left = 0.0
	_jump_buffer_left = 0.0
	_jump_rising = false
	_sword.show_swing(0.66) # Ostrze prosto przed siebie.


## Leci dokładnie po pokazanej trasie. Na jej końcu dotyka wroga i go zabija.
func _dash(delta: float) -> void:
	var from := global_position
	var left := dash_speed * delta
	while left > 0.0 and not _dash_path.is_empty():
		var next := _dash_path[0]
		var distance := global_position.distance_to(next)
		global_position = global_position.move_toward(next, left)
		left -= distance
		if left >= 0.0:
			_dash_path.remove_at(0)
	velocity = (global_position - from) / delta
	_kill(_enemies_in(_body_rect()))
	if _dash_path.is_empty():
		_end_dash()


func _end_dash() -> void:
	_is_dashing = false
	_sword.hide()
	# Pusty ruch odświeża is_on_floor(), które pamięta jeszcze miejsce sprzed dasha.
	velocity = Vector2.ZERO
	move_and_slide()
	velocity = Vector2(speed, 0.0)
	_coyote_left = 0.0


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
