extends CharacterBody2D
## Big Teddy - the level 1 boss holding Jessica hostage.
## Pattern: stomp toward Tigey -> crouch -> leap at him -> land (screen shake) -> rest. Faster when hurt.
## 9 hits to defeat (punch, water, thrown objects; upgrades hit for 2). Touching him costs the leader. Node origin = bottom-centre.

const Woolly := preload("res://scripts/woolly.gd")
const TEX := preload("res://assets/bear.png")
const DUCK_TEX := preload("res://assets/quackers.png")   # World 2 boss: flutters down slowly and spits bubbles
# MUST match BEAR_FRAMES in tools/make_art.py
const FRAME_COUNT := 8
const F_IDLE := [0, 1]
const F_WALK := [2, 3]
const F_CROUCH := 4
const F_JUMP := 5
const F_HURT := 6
const F_DIZZY := 7

const MAX_HP := 14   # 1.5x tougher
const GRAVITY := 700.0

var main: Node
var duck := false
var hp := MAX_HP
var active := false
var alive := true
var facing := -1
var state := "wait"

var _t := 0.0
var _invuln := 0.0
var _anim_t := 0.0
var _airborne := false
var _sprite: Sprite2D
var puppet: RefCounted = null


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 34)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -17)
	add_child(cs)
	_sprite = Sprite2D.new()
	_sprite.texture = DUCK_TEX if duck else TEX
	_sprite.hframes = FRAME_COUNT
	_sprite.position = Vector2(0, -25)   # 48x52 frame; feet outline on row 49
	add_child(_sprite)
	if main.woolly:
		_sprite.hframes = 1
		puppet = Woolly.Puppet.new(_sprite)
		puppet.set_who("quackers" if duck else "teddy")


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-14, -34), Vector2(28, 34))


func enraged() -> bool:
	return hp <= MAX_HP / 2


func activate() -> void:
	active = true
	state = "walk"
	_t = 1.0


func hit(dir: int, dmg := 1) -> bool:
	if not active or not alive or _invuln > 0.0:
		return false
	hp -= dmg
	_invuln = 0.6
	main.play_sfx("boss_hit")
	if hp <= 0:
		alive = false
		state = "dizzy"
		velocity = Vector2(dir * 40.0, -120.0)
		main.on_boss_defeated()
	else:
		state = "hurt"
		_t = 0.3
		if is_on_floor():
			velocity = Vector2(dir * 60.0, -100.0)
	return true


## Soft contact shadow under the toy (2.5D depth)
var _shadow: Node2D = null


func _ensure_shadow(r: float) -> void:
	if _shadow:
		return
	_shadow = Node2D.new()
	_shadow.show_behind_parent = true
	add_child(_shadow)
	_shadow.draw.connect(func():
		_shadow.draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.32))
		_shadow.draw_circle(Vector2.ZERO, r, Color(0.05, 0.02, 0.12, 0.28)))
	_shadow.queue_redraw()


func _physics_process(delta: float) -> void:
	_ensure_shadow(15.0)
	_shadow.visible = is_on_floor()
	velocity.y = minf(velocity.y + GRAVITY * delta, 90.0 if duck and state == "air" else 320.0)
	_invuln = maxf(_invuln - delta, 0.0)
	var hero = main.hero
	var dx: float = hero.position.x - position.x
	match state:
		"wait":
			velocity.x = 0.0
		"walk":
			facing = 1 if dx > 0.0 else -1
			velocity.x = facing * (34.0 if enraged() else 22.0)
			_t -= delta
			if _t <= 0.0:
				state = "crouch"
				_t = 0.25 if enraged() else 0.4
		"crouch":
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
			_t -= delta
			if _t <= 0.0:
				state = "air"
				_airborne = false
				velocity = Vector2(clampf(dx / 1.0, -95.0, 95.0), -340.0)
				if duck:
					main.play_sfx("wing_flap")   # higher, slower leap = easier to dodge under
		"air":
			if not is_on_floor():
				_airborne = true
			elif _airborne and velocity.y >= 0.0:
				state = "rest"
				_t = 0.45 if enraged() else 0.75
				velocity.x = 0.0
				main.on_boss_landed(position)
				if duck:
					main.play_sfx("quack")
					for i in (3 if enraged() else 2):
						main.spawn_bubble(position + Vector2(facing * 18, -30), facing, -40.0 - i * 45.0)
		"rest":
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
			_t -= delta
			if _t <= 0.0:
				state = "walk"
				_t = 1.0 if enraged() else 1.4
		"hurt":
			velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
			_t -= delta
			if _t <= 0.0:
				state = "walk"
				_t = 0.8
		"dizzy":
			velocity.x = move_toward(velocity.x, 0.0, 200.0 * delta)
	move_and_slide()
	if state == "walk" and is_on_wall():
		_t = 0.0
	_animate(delta)


func _animate_puppet(delta: float) -> void:
	var fl := is_on_floor()
	if fl and not puppet.was_floor:
		puppet.kick(-4.5)
	elif not fl and puppet.was_floor:
		puppet.kick(3.0)
	puppet.was_floor = fl
	puppet.springs(delta, 0.0)
	match state:
		"walk":
			puppet.show("walk", int(_anim_t * (16.0 if enraged() else 11.0)))
		"crouch":
			puppet.show("crouch", 0)
		"air":
			puppet.show("up" if velocity.y < 0.0 else "down", 0)
			if duck and velocity.y > 0.0:
				puppet.show("up" if int(_anim_t * 9.0) % 2 == 0 else "down", 0)   # flapping
		"rest":
			puppet.show("land" if _t > 0.25 else "crouch", 0)
		"hurt":
			puppet.show("hurt", 0)
		"dizzy":
			puppet.show("dizzy", int(_anim_t * 7.0))
		_:
			puppet.show("idle", int(_anim_t * 5.0))
	_sprite.flip_h = facing < 0
	_sprite.modulate = Color(1, 0.6, 0.6) if _invuln > 0.0 and alive and int(_invuln * 30.0) % 2 == 0 else Color.WHITE


func _animate(delta: float) -> void:
	_anim_t += delta
	if puppet:
		_animate_puppet(delta)
		return
	var f: int
	match state:
		"walk":
			f = F_WALK[int(_anim_t * (8.0 if enraged() else 5.0)) % 2]
		"crouch":
			f = F_CROUCH
		"air":
			f = F_JUMP
		"hurt":
			f = F_HURT
		"dizzy":
			f = F_DIZZY
		_:
			f = F_IDLE[int(_anim_t * 2.0) % 2]
	_sprite.frame = f
	_sprite.flip_h = facing < 0
	if _invuln > 0.0 and alive:
		_sprite.modulate = Color(1, 0.5, 0.5) if int(_invuln * 30.0) % 2 == 0 else Color.WHITE
	else:
		_sprite.modulate = Color.WHITE
