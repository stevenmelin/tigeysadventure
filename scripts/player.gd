extends CharacterBody2D
## Tigey: walk, variable-height jump, punch (ground or air), hurt knockback.
## Node origin = bottom-centre of the feet.

const TEX := preload("res://assets/tigey.png")

# Frame indices in assets/tigey.png - MUST match TIGEY_FRAMES in tools/make_art.py
const FRAME_COUNT := 12
const F_IDLE := [0, 1]
const F_WALK := [2, 3, 4, 5]
const F_JUMP := 6
const F_FALL := 7
const F_PUNCH := [8, 9, 10]
const F_HURT := 11

const WALK_SPEED := 66.0
const ACCEL := 700.0
const AIR_ACCEL := 520.0
const FRICTION := 900.0
const GRAVITY := 720.0
const JUMP_VELOCITY := -255.0
const JUMP_CUT := 0.45
const MAX_FALL := 260.0
const COYOTE := 0.08
const JUMP_BUFFER := 0.12
const PUNCH_TIME := 0.30
const PUNCH_ACTIVE_FROM := 0.07
const PUNCH_ACTIVE_TO := 0.19
const PUNCH_LUNGE := 45.0
const HURT_TIME := 0.45
const INVULN_TIME := 1.3
const MAX_HEALTH := 3

var main: Node
var facing := 1
var health := MAX_HEALTH
var dead := false
var controls_locked := false
var last_safe := Vector2.ZERO

var _coyote := 0.0
var _jump_buffer := 0.0
var _jump_held := false
var _punch_t := -1.0
var _punch_landed := false
var _lunged := false
var _hurt_t := 0.0
var _invuln_t := 0.0
var _anim_t := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 4.0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 15)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -7.5)
	add_child(cs)
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.hframes = FRAME_COUNT
	_sprite.position = Vector2(0, -14)   # 28x28 frame, feet on its bottom row
	add_child(_sprite)
	last_safe = position


func is_punching() -> bool:
	return _punch_t >= 0.0


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-5, -15), Vector2(10, 15))


func punch_rect() -> Rect2:
	var x := 3.0 if facing > 0 else -19.0
	return Rect2(position + Vector2(x, -15), Vector2(16, 11))


func _physics_process(delta: float) -> void:
	var can_act := not controls_locked and _hurt_t <= 0.0 and not dead
	var input_x := Input.get_axis("move_left", "move_right") if can_act else 0.0

	_coyote = COYOTE if is_on_floor() else _coyote - delta
	if can_act and Input.is_action_just_pressed("jump"):
		_jump_buffer = JUMP_BUFFER
	else:
		_jump_buffer -= delta

	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

	if _hurt_t > 0.0:
		_hurt_t -= delta
		velocity.x = move_toward(velocity.x, 0.0, 250.0 * delta)
	else:
		if can_act and Input.is_action_just_pressed("punch") and not is_punching():
			_punch_t = 0.0
			_punch_landed = false
			_lunged = false
			main.play_sfx_hook("punch")

		var planted := is_punching() and is_on_floor()
		var target := 0.0 if planted else input_x * WALK_SPEED
		var accel := ACCEL if is_on_floor() else AIR_ACCEL
		if input_x == 0.0 or planted:
			accel = FRICTION if is_on_floor() else AIR_ACCEL * 0.5
		velocity.x = move_toward(velocity.x, target, accel * delta)
		if input_x != 0.0 and not is_punching():
			facing = 1 if input_x > 0.0 else -1

		if _jump_buffer > 0.0 and _coyote > 0.0:
			velocity.y = JUMP_VELOCITY
			_jump_buffer = 0.0
			_coyote = 0.0
			_jump_held = true
			main.play_sfx_hook("jump")
		if _jump_held and (not Input.is_action_pressed("jump") or not can_act):
			_jump_held = false
			if velocity.y < 0.0:
				velocity.y *= JUMP_CUT
		if velocity.y >= 0.0:
			_jump_held = false

	if is_punching():
		_punch_t += delta
		if _punch_t >= PUNCH_ACTIVE_FROM and not _lunged:
			_lunged = true
			if is_on_floor():
				velocity.x = facing * PUNCH_LUNGE
		if _punch_t >= PUNCH_ACTIVE_FROM and _punch_t <= PUNCH_ACTIVE_TO and not _punch_landed:
			if main.resolve_punch(punch_rect(), facing):
				_punch_landed = true
		if _punch_t >= PUNCH_TIME:
			_punch_t = -1.0

	move_and_slide()

	if is_on_floor() and main.is_safe_ground(position):
		last_safe = position
	if position.y > main.VIEW.y + 32.0 and not dead:
		main.on_player_fell()

	if _invuln_t > 0.0:
		_invuln_t -= delta
		_sprite.visible = int(_invuln_t * 20.0) % 2 == 0
	else:
		_sprite.visible = true
	_animate(delta)


func take_hit(from_x: float) -> void:
	if _invuln_t > 0.0 or dead or controls_locked:
		return
	health -= 1
	_hurt_t = HURT_TIME
	_invuln_t = INVULN_TIME
	_punch_t = -1.0
	var dir := 1 if position.x >= from_x else -1
	facing = -dir
	velocity = Vector2(dir * 110.0, -150.0)
	main.play_sfx_hook("hurt")
	main.on_player_health_changed()
	if health <= 0:
		dead = true
		main.on_player_died()


func respawn_at(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	_hurt_t = 0.0
	_punch_t = -1.0
	_invuln_t = INVULN_TIME


func _animate(delta: float) -> void:
	_anim_t += delta
	var f: int
	if _hurt_t > 0.0 or dead:
		f = F_HURT
	elif is_punching():
		if _punch_t < PUNCH_ACTIVE_FROM:
			f = F_PUNCH[0]
		elif _punch_t <= PUNCH_ACTIVE_TO:
			f = F_PUNCH[1]
		else:
			f = F_PUNCH[2]
	elif not is_on_floor():
		f = F_JUMP if velocity.y < 0.0 else F_FALL
	elif absf(velocity.x) > 6.0:
		f = F_WALK[int(_anim_t * 10.0) % F_WALK.size()]
	else:
		f = F_IDLE[int(_anim_t * 1.6) % F_IDLE.size()]
	_sprite.frame = f
	_sprite.flip_h = facing < 0
