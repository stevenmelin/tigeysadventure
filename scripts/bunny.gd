extends CharacterBody2D
## Irritated bunny: hops around its home, hops at Tigey when he gets close.
## Two punches to defeat. Touching it hurts Tigey. Node origin = bottom-centre.

const Woolly := preload("res://scripts/woolly.gd")
const TEX := preload("res://assets/bunny.png")
const PINKY_TEX := preload("res://assets/pinky.png")   # World 2: floppy-eared bunny that floats down on its ears

# Frame indices in assets/bunny.png - MUST match BUNNY_FRAMES in tools/make_art.py
const FRAME_COUNT := 5
const F_IDLE := [0, 1]
const F_CROUCH := 2
const F_AIR := 3
const F_HURT := 4

const GRAVITY := 650.0
const MAX_HP := 2
const PATROL_RANGE := 32.0
const NOTICE_X := 64.0
const NOTICE_Y := 32.0

var main: Node
var pinky := false
var puppet: RefCounted = null
var home_x := 0.0
var dir := -1
var hp := MAX_HP
var hurt_t := 0.0
var alive := true

var _wait := 0.6
var _crouch := 0.0
var _angry := false
var _anim_t := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	home_x = position.x
	_wait = randf_range(0.3, 0.9)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 12)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -6)
	add_child(cs)
	_sprite = Sprite2D.new()
	_sprite.texture = PINKY_TEX if pinky else TEX
	_sprite.hframes = FRAME_COUNT
	_sprite.position = Vector2(0, -12)
	add_child(_sprite)
	if main.woolly:
		_sprite.hframes = 1
		puppet = Woolly.Puppet.new(_sprite)
		puppet.set_who("pinky" if pinky else "bunny")


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-6, -12), Vector2(12, 12))


func hit(from_dir: int, dmg := 1) -> bool:
	if not alive or hurt_t > 0.0:
		return false
	hp -= dmg
	hurt_t = 0.35
	velocity = Vector2(from_dir * 100.0, -120.0)
	dir = -from_dir
	_crouch = 0.0
	return true


func _physics_process(delta: float) -> void:
	if not alive:
		return
	velocity.y = minf(velocity.y + GRAVITY * delta, 50.0 if pinky and not is_on_floor() and velocity.y > 0.0 else 260.0)
	var p = main.hero
	var dx: float = p.position.x - position.x
	_angry = absf(dx) < NOTICE_X and absf(p.position.y - position.y) < NOTICE_Y and not p.dead

	if hurt_t > 0.0:
		hurt_t -= delta
		velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
		if hurt_t <= 0.0 and hp <= 0:
			_die()
			return
	elif is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		if _crouch > 0.0:
			_crouch -= delta
			if _crouch <= 0.0:
				_hop()
		else:
			_wait -= delta
			if _wait <= 0.0:
				_choose_dir(dx)
				_crouch = 0.12

	move_and_slide()
	if is_on_wall():
		dir = -dir
	if position.y > main.level_h + 32.0:
		_die()
		return
	_animate(delta)


func _choose_dir(dx: float) -> void:
	if _angry:
		dir = 1 if dx > 0.0 else -1
	else:
		if position.x < home_x - PATROL_RANGE:
			dir = 1
		elif position.x > home_x + PATROL_RANGE:
			dir = -1
	if main.nears_flag(position, dir):      # angry or not: checkpoints are safe
		dir = -dir
	if not main.is_solid_at(Vector2(position.x + dir * 12.0, position.y + 4.0)):
		dir = -dir   # don't hop off ledges


func _hop() -> void:
	if pinky:
		main.play_sfx("pinky_hop")
		velocity = Vector2(dir * (55.0 if _angry else 30.0), -230.0 if _angry else -170.0)
		_wait = 0.5 if _angry else 1.0
		return
	if _angry:
		velocity = Vector2(dir * 62.0, -170.0)
		_wait = 0.35
	else:
		velocity = Vector2(dir * 38.0, -130.0)
		_wait = 0.8


func _die() -> void:
	alive = false
	main.on_bunny_defeated(self)
	queue_free()


## Pinky has the full 12-frame hop; the grumpy bunny has just its 5 key poses.
func _hop_frame(key: int) -> void:
	puppet.show("hop", [0, 2, 4, 6, 10][key] if pinky else key)


func _animate_puppet(delta: float) -> void:
	var on_floor := is_on_floor()
	if on_floor and not puppet.was_floor:
		puppet.kick(-3.5)
	elif not on_floor and puppet.was_floor:
		puppet.kick(3.0)
	puppet.was_floor = on_floor
	puppet.springs(delta, sin(_anim_t * 4.0) * 0.03)
	_sprite.flip_h = dir > 0      # rendered facing left
	if hurt_t > 0.0:
		puppet.show("hit", 0)
		_sprite.modulate = Color(1, 0.7, 0.7) if int(hurt_t * 30.0) % 2 == 0 else Color.WHITE
		return
	_sprite.modulate = Color.WHITE
	if not on_floor:
		_hop_frame(1 if velocity.y < -90.0 else (2 if velocity.y < 0.0 else 3))
	else:
		_hop_frame(4 if _crouch > 0.0 else 0)


func _animate(delta: float) -> void:
	_anim_t += delta
	if puppet:
		_animate_puppet(delta)
		return
	var f: int
	if hurt_t > 0.0:
		f = F_HURT
		_sprite.modulate = Color(1, 0.55, 0.55) if int(hurt_t * 30.0) % 2 == 0 else Color.WHITE
	else:
		_sprite.modulate = Color.WHITE
		if not is_on_floor():
			f = F_AIR
		elif _crouch > 0.0:
			f = F_CROUCH
		else:
			f = F_IDLE[int(_anim_t * (6.0 if _angry else 2.0)) % F_IDLE.size()]
	_sprite.frame = f
	_sprite.flip_h = dir < 0
