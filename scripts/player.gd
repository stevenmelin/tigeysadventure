extends CharacterBody2D
## The hero party, Donkey Kong Country style: 1 Short-Range buddy (Tigey, Tangle, or Dozey) +
## 1 Long-Range buddy (Ellie or Pan). party[0] is the leader; party[1] is the follower.
## Each character has unique movement/combat stats.

const Woolly := preload("res://scripts/woolly.gd")
const TEXTURES := {
	"tigey": preload("res://assets/tigey.png"),
	"tangle": preload("res://assets/tangle.png"),
	"dozey": preload("res://assets/dozey.png"),
	"ellie": preload("res://assets/ellie.png"),
	"pan": preload("res://assets/pan.png"),
	"dino": preload("res://assets/dino.png"),
	"froggy": preload("res://assets/froggy.png"),
}
const SHORT_RANGE := ["tigey", "tangle", "dozey", "dino"]
const LONG_RANGE := ["ellie", "pan", "froggy"]
const TONGUE_LEN := 52.0
const STAND_H := 20.0          # too tall for a one-tile gap: crouch and crawl
const CROUCH_H := 10.0
const CRAWL := 0.55            # crawl speed, share of walking speed

# Unique stats per character:
# - Tigey: balanced all-rounder
# - Tangle: agile jumper (faster walk, higher jump)
# - Dozey: heavy hitter (slower walk, +1 bonus punch damage)
# - Ellie: classic water spit (balanced)
# - Pan: nimble quick-shot panda (faster walk, higher jump, faster projectile)
# - Dino: TAIL SPIN hits both sides at once
# - Froggy: long sticky TONGUE (reaches far, no projectile) + highest jump
# Specials: Tigey POUNCE (attack in mid-air), Ellie EAR GLIDE (hold jump while falling)
const CHAR_STATS := {
	"tigey": {"speed": 66.0, "jump": -255.0, "bonus_dmg": 0, "proj_speed": 1.0},
	"tangle": {"speed": 78.0, "jump": -278.0, "bonus_dmg": 0, "proj_speed": 1.0},
	"dozey": {"speed": 58.0, "jump": -248.0, "bonus_dmg": 1, "proj_speed": 1.0},
	"ellie": {"speed": 66.0, "jump": -255.0, "bonus_dmg": 0, "proj_speed": 1.0},
	"pan": {"speed": 72.0, "jump": -268.0, "bonus_dmg": 0, "proj_speed": 1.35},
	"dino": {"speed": 60.0, "jump": -250.0, "bonus_dmg": 0, "proj_speed": 1.0},
	"froggy": {"speed": 64.0, "jump": -310.0, "bonus_dmg": 0, "proj_speed": 1.0},
}

# Frame indices - all character sheets share this layout. MUST match TIGEY_FRAMES / ELLIE_FRAMES in tools/make_art.py
const FRAME_COUNT := 12
const F_IDLE := [0, 1]
const F_WALK := [2, 3, 4, 5]
const F_JUMP := 6
const F_FALL := 7
const F_ATTACK := [8, 9, 10]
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
const ATTACK_TIME := 0.30
const ATTACK_ACTIVE_FROM := 0.07
const ATTACK_ACTIVE_TO := 0.19
const PUNCH_LUNGE := 45.0
const HURT_TIME := 0.3
const INVULN_TIME := 1.5

var main: Node
var party: Array = ["tigey", "ellie"]
var facing := 1
var puppet: RefCounted = null   # knitted level: plays the pre-rendered 3D toy
var bot_x = null       # replay test drives the hero with this
var bot_up := false
var bot_down := false
var pushing := false   # set by main while shoving a boulder: strain pose + sweat
var crouching := false
var stacked := false           # the buddy is riding on our head
var leap := {}                 # {from, to, t}: jumping over to a buddy who landed after a throw
var waiting := false           # buddy in the air
var _shape: RectangleShape2D
var _shape_node: CollisionShape2D
var dead := false
var controls_locked := false
var last_safe := Vector2.ZERO
var carrying: Node = null
var history: Array = []
var member_hp := {"tigey": 1, "tangle": 1, "dozey": 1, "ellie": 1, "pan": 1}
var max_hp := 1

var _coyote := 0.0
var _jump_buffer := 0.0
var _jump_held := false
var _attack_t := -1.0
var _attack_done := false
var _lunged := false
var _hurt_t := 0.0
var _invuln_t := 0.0
var _anim_t := 0.0
var _sprite: Sprite2D
var _shield_fx: Node2D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 4.0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, STAND_H)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -STAND_H / 2.0)
	_shape = shape
	_shape_node = cs
	add_child(cs)
	_sprite = Sprite2D.new()
	_sprite.hframes = FRAME_COUNT
	_sprite.position = Vector2(0, -14)
	add_child(_sprite)
	if main.woolly:
		puppet = Woolly.Puppet.new(_sprite)
	_refresh_texture()
	last_safe = position
	_shield_fx = Node2D.new()
	_shield_fx.draw.connect(_draw_shield)
	add_child(_shield_fx)


func leader_stat(key: String, fallback: float) -> float:
	var st: Dictionary = CHAR_STATS.get(leader(), {})
	return float(st.get(key, fallback))


func refresh_upgrades() -> void:
	var new_max := 2 if main.has_upgrade("shield") else 1
	if new_max != max_hp:
		max_hp = new_max
		for m in member_hp:
			member_hp[m] = max_hp
	_shield_fx.queue_redraw()


func _draw_shield() -> void:
	if puppet and leader() == "froggy" and _attack_t >= ATTACK_ACTIVE_FROM and _attack_t <= ATTACK_TIME - 0.03:
		_draw_yarn_tongue()
		return
	if pushing:   # sweat drops flying off the head
		var t := fmod(_anim_t * 2.2, 1.0)
		for k in 3:
			var tt := fmod(t + k * 0.33, 1.0)
			var p := Vector2(-facing * (4.0 + tt * 10.0) + (k - 1) * 3.0, -24.0 - sin(tt * PI) * 6.0 + tt * 8.0)
			_shield_fx.draw_circle(p, 1.1, Color(0.55, 0.8, 1.0, 1.0 - tt), true, -1.0, true)
	if leader() == "froggy" and _attack_t >= ATTACK_ACTIVE_FROM and _attack_t <= ATTACK_TIME - 0.06:
		var k := clampf((_attack_t - ATTACK_ACTIVE_FROM) / 0.1, 0.0, 1.0)
		var tip := Vector2(facing * (6.0 + TONGUE_LEN * k), -14.0)
		_shield_fx.draw_line(Vector2(facing * 6.0, -14.0), tip, Color(0.94, 0.42, 0.55), 2.0)
		_shield_fx.draw_circle(tip, 2.0, Color(0.94, 0.42, 0.55))
	if member_hp.get(leader(), 1) > 1:
		_shield_fx.draw_arc(Vector2(0, -7 if crouching else -12), 10.0 if crouching else 13.0, 0.0, TAU, 40, Color(0.75, 0.92, 1.0, 0.38), 0.9, true)


## Two-ply yarn tongue with a pom-pom tip; shoots out, wobbles, snaps back.
func _draw_yarn_tongue() -> void:
	var u := (_attack_t - ATTACK_ACTIVE_FROM) / (ATTACK_TIME - 0.03 - ATTACK_ACTIVE_FROM)
	var reach := TONGUE_LEN * sin(clampf(u, 0.0, 1.0) * PI) ** 0.6
	var from := Vector2(facing * (9.0 if crouching else 6.0), -5.5 if crouching else -15.0)
	var n := int(reach / 1.6) + 1
	for i in n:
		var p := from + Vector2(facing * reach * i / n, sin(i * 0.55 + _attack_t * 50.0) * 1.3 * (1.0 - u))
		_shield_fx.draw_circle(p, 1.35, Color(0.90, 0.33, 0.44) if i % 2 == 0 else Color(0.74, 0.20, 0.32))
	var tip := from + Vector2(facing * reach, 0)
	_shield_fx.draw_circle(tip, 3.4, Color(0.74, 0.20, 0.32))
	_shield_fx.draw_circle(tip + Vector2(-0.6, -0.7), 2.4, Color(0.93, 0.40, 0.50))


func leader() -> String:
	return party[0]


func follower() -> String:
	return party[1] if party.size() > 1 else ""


func is_short_range(who: String) -> bool:
	return who in SHORT_RANGE


func is_long_range(who: String) -> bool:
	return who in LONG_RANGE


func is_attacking() -> bool:
	return _attack_t >= 0.0


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-5, -9), Vector2(10, 9)) if crouching else Rect2(position + Vector2(-5, -15), Vector2(10, 15))


func head_y() -> float:
	return position.y - (CROUCH_H if crouching else STAND_H)


func can_stand() -> bool:
	return not main.is_box_solid(Rect2(position + Vector2(-4.5, -STAND_H + 0.5), Vector2(9, STAND_H - CROUCH_H)))


func _set_crouch(on: bool) -> void:
	if on == crouching:
		return
	crouching = on
	var h := CROUCH_H if on else STAND_H
	_shape.size = Vector2(10, h)
	_shape_node.position = Vector2(0, -h / 2.0)
	if puppet:
		puppet.kick(-2.5 if on else 2.5)


## Y button: buddy up, then throw. Up aims the throw high.
func _on_stack_pressed() -> void:
	if stacked:
		_throw_buddy()
		return
	if carrying or is_attacking() or not is_on_floor():
		return
	if party.size() < 2 or crouching:
		main.play_sfx("clink")
		if party.size() < 2:
			main.hint("NO BUDDY!", "BREAK A CRATE TO GET ONE")
		return
	stacked = true
	main.play_sfx("pick_up")
	main.hint_once("stack", "BUDDY UP!", "Y AGAIN: THROW  UP: AIM HIGH  DOWN: GET OFF")


func unstack() -> void:
	stacked = false


func _throw_buddy() -> void:
	if main.is_box_solid(Rect2(position + Vector2(-4.5, -STAND_H * 2.0), Vector2(9, STAND_H))):
		main.play_sfx("clink")      # no room above our head
		return
	stacked = false
	waiting = true
	velocity.x = 0.0
	if puppet:
		puppet.kick(4.0)
	main.throw_buddy(follower(), position + Vector2(0, -STAND_H), facing, bot_up if bot_x != null else Input.is_action_pressed("move_up"))


## Whee: down a playground slide.
func ride_slide(from: Vector2, to: Vector2) -> void:
	if not leap.is_empty() or waiting or dead:
		return
	stacked = false
	_drop_carried()
	_set_crouch(false)
	_attack_t = -1.0
	leap = {"from": from, "to": to, "t": 0.0, "time": 0.85, "arc": -5.0}
	main.play_sfx("glide")


func join_buddy(at: Vector2) -> void:
	waiting = false
	leap = {"from": position, "to": at, "t": 0.0}
	_set_crouch(false)
	main.play_sfx("jump")


func _update_leap(delta: float) -> void:
	leap.t += delta / float(leap.get("time", 0.42))
	var k := minf(leap.t, 1.0)
	var top: float = leap.arc if leap.has("arc") else maxf(16.0, 26.0 - absf(leap.to.y - leap.from.y) * 0.1)
	position = leap.from.lerp(leap.to, k) - Vector2(0, sin(k * PI) * top)
	facing = 1 if leap.to.x >= leap.from.x else -1
	velocity = Vector2(facing * 60.0, -120.0 if k < 0.5 else 80.0)
	history.append(position)
	if history.size() > 40:
		history.pop_front()
	if k >= 1.0:
		position = leap.to
		velocity = Vector2.ZERO
		leap = {}
		last_safe = position
	_animate(delta)


func punch_rect() -> Rect2:
	var x := 3.0 if facing > 0 else -19.0
	return Rect2(position + Vector2(x, -10), Vector2(16, 10)) if crouching else Rect2(position + Vector2(x, -15), Vector2(16, 10))


func bounce(v: float) -> void:
	velocity.y = v
	_jump_held = false
	_jump_buffer = 0.0
	_coyote = 0.0
	if puppet:
		puppet.kick(5.0)


func _refresh_texture() -> void:
	if puppet:
		puppet.set_who(leader())
	elif _sprite:
		_sprite.texture = TEXTURES[leader()]


func _physics_process(delta: float) -> void:
	if not leap.is_empty():
		_update_leap(delta)
		return
	var can_act := not controls_locked and _hurt_t <= 0.0 and not dead and not waiting
	var down := can_act and (bot_down if bot_x != null else Input.is_action_pressed("move_down"))
	if stacked and can_act and Input.is_action_just_pressed("move_down"):
		unstack()
		down = false
	if down and is_on_floor() and not stacked and carrying == null:
		_set_crouch(true)
	elif crouching and can_stand():
		_set_crouch(false)
	var input_x := (Input.get_axis("move_left", "move_right") if bot_x == null else float(bot_x)) if can_act else 0.0

	_coyote = COYOTE if is_on_floor() else _coyote - delta
	if can_act and Input.is_action_just_pressed("jump"):
		if down and main.is_on_ledge(position):      # Down + jump: drop through a soft ledge
			position.y += 6.0
			_coyote = 0.0
			_set_crouch(false)
		elif not crouching or can_stand():
			_jump_buffer = JUMP_BUFFER
	else:
		_jump_buffer -= delta

	var glide: bool = leader() == "ellie" and not controls_locked and not dead and Input.is_action_pressed("jump") and velocity.y > 0.0 and carrying == null
	velocity.y = minf(velocity.y + GRAVITY * delta, 55.0 if glide else MAX_FALL)

	if _hurt_t > 0.0:
		_hurt_t -= delta
		velocity.x = move_toward(velocity.x, 0.0, 250.0 * delta)
	else:
		if can_act and Input.is_action_just_pressed("attack") and not is_attacking():
			_on_attack_pressed()
		if can_act and Input.is_action_just_pressed("swap"):
			_try_swap()
		if can_act and Input.is_action_just_pressed("stack"):
			_on_stack_pressed()
			can_act = can_act and not waiting

		var planted := is_attacking() and is_on_floor()
		var spd := leader_stat("speed", WALK_SPEED)
		if crouching:
			spd *= CRAWL
		var target := 0.0 if planted or waiting else input_x * spd
		var accel := ACCEL if is_on_floor() else AIR_ACCEL
		if input_x == 0.0 or planted:
			accel = FRICTION if is_on_floor() else AIR_ACCEL * 0.5
		velocity.x = move_toward(velocity.x, target, accel * delta)
		if input_x != 0.0 and not is_attacking():
			facing = 1 if input_x > 0.0 else -1

		if _jump_buffer > 0.0 and _coyote > 0.0:
			_set_crouch(false)
			velocity.y = leader_stat("jump", JUMP_VELOCITY)
			_jump_buffer = 0.0
			_coyote = 0.0
			_jump_held = true
			main.play_sfx("jump")
		if _jump_held and (not Input.is_action_pressed("jump") or not can_act):
			_jump_held = false
			if velocity.y < 0.0:
				velocity.y *= JUMP_CUT
		if velocity.y >= 0.0:
			_jump_held = false

	if is_attacking():
		_update_attack(delta)

	move_and_slide()

	history.append(position)
	if history.size() > 40:
		history.pop_front()
	if is_on_floor() and main.is_safe_ground(position):
		last_safe = position
	if position.y > main.level_h + 32.0 and not dead:
		main.on_player_fell()

	if _invuln_t > 0.0:
		_invuln_t -= delta
		_sprite.visible = int(_invuln_t * 20.0) % 2 == 0
	else:
		_sprite.visible = true
	_animate(delta)


func _on_attack_pressed() -> void:
	if stacked:
		_throw_buddy()
		return
	if carrying:
		carrying.throw(facing)
		carrying = null
		main.play_sfx("throw")
		return
	if is_on_floor() and not crouching:
		var c: Node = main.crate_touching(body_rect())
		if c == null and is_long_range(leader()):
			var rk: Node = main.rock_touching(body_rect())
			if rk:
				c = main.lift_rock(rk)
		if c:
			carrying = c
			c.pick_up(self)
			main.play_sfx("pick_up")
			return
	_attack_t = 0.0
	_attack_done = false
	_lunged = false
	match leader():
		"dino": main.play_sfx("tail_spin")
		"froggy": main.play_sfx("tongue")
		_: main.play_sfx("punch" if is_short_range(leader()) else "spit")
	if leader() == "tigey" and not is_on_floor():
		velocity = Vector2(facing * 150.0, -70.0)   # pounce
		main.play_sfx("pounce")


func _update_attack(delta: float) -> void:
	_attack_t += delta
	_shield_fx.queue_redraw()
	if leader() == "froggy":
		if _attack_t >= ATTACK_ACTIVE_FROM and _attack_t <= ATTACK_ACTIVE_TO + 0.04 and not _attack_done:
			var r := Rect2(position.x + (6.0 if facing > 0 else -6.0 - TONGUE_LEN), position.y - (9.0 if crouching else 16.0), TONGUE_LEN, 9.0)
			var wet: bool = main.resolve_water(r, facing)   # wet tongue also douses fire walls
			if main.resolve_punch(r, facing) or wet:
				_attack_done = true
	elif leader() == "dino":
		if _attack_t >= ATTACK_ACTIVE_FROM and _attack_t <= ATTACK_ACTIVE_TO and not _attack_done:
			var hit_r: bool = main.resolve_punch(Rect2(position.x + 2.0, position.y - (10.0 if crouching else 16.0), 20.0, 10.0), 1)
			var hit_l: bool = main.resolve_punch(Rect2(position.x - 22.0, position.y - (10.0 if crouching else 16.0), 20.0, 10.0), -1)
			if hit_r or hit_l:
				_attack_done = true
	elif is_short_range(leader()):
		if _attack_t >= ATTACK_ACTIVE_FROM and not _lunged:
			_lunged = true
			if is_on_floor() and not crouching:
				velocity.x = facing * PUNCH_LUNGE
		if _attack_t >= ATTACK_ACTIVE_FROM and _attack_t <= ATTACK_ACTIVE_TO and not _attack_done:
			if main.resolve_punch(punch_rect(), facing):
				_attack_done = true
	else:
		if _attack_t >= ATTACK_ACTIVE_FROM and not _attack_done:
			_attack_done = true
			main.spawn_water(position + Vector2(facing * 12, -5 if crouching else -13), facing)
	if _attack_t >= ATTACK_TIME:
		_attack_t = -1.0
		_shield_fx.queue_redraw()


func _try_swap() -> void:
	if party.size() < 2 or carrying or is_attacking() or waiting:
		return
	stacked = false
	party.reverse()
	_refresh_texture()
	_shield_fx.queue_redraw()
	main.on_swapped()


func make_leader(member: String) -> void:
	if not party.has(member):
		party.append(member)
		member_hp[member] = max_hp
	while party[0] != member:
		party.push_back(party.pop_front())
	_refresh_texture()
	_shield_fx.queue_redraw()


func join(member: String) -> void:
	if party.has(member):
		push_error("join(): %s is already in the party" % member)
		return
	party.append(member)
	member_hp[member] = max_hp


func take_hit(from_x: float) -> void:
	if _invuln_t > 0.0 or dead or controls_locked or waiting or not leap.is_empty() or main.test_invuln:
		return
	var dir := 1 if position.x >= from_x else -1
	_drop_carried()
	stacked = false
	_attack_t = -1.0
	if member_hp.get(leader(), 1) > 1:
		member_hp[leader()] -= 1
		_shield_fx.queue_redraw()
		main.spawn_fx("spark", position + Vector2(0, -12))
		_hurt_t = HURT_TIME
		_invuln_t = INVULN_TIME
		velocity = Vector2(dir * 90.0, -140.0)
		main.play_sfx("clink")
		return
	if party.size() > 1:
		var lost: String = party.pop_front()
		_refresh_texture()
		_shield_fx.queue_redraw()
		main.on_buddy_lost(lost, position, dir)
		_hurt_t = HURT_TIME
		_invuln_t = INVULN_TIME
		facing = -dir
		velocity = Vector2(dir * 90.0, -140.0)
		main.play_sfx("hurt")
	else:
		dead = true
		_hurt_t = 99.0
		velocity = Vector2(dir * 60.0, -200.0)
		main.play_sfx("hurt")
		main.on_player_died()


func fell_in_pit() -> void:
	_drop_carried()
	stacked = false
	_set_crouch(false)
	if party.size() > 1:
		var lost: String = party.pop_front()
		_refresh_texture()
		main.on_buddy_lost(lost, position + Vector2(0, -40), 1)
		position = last_safe
		velocity = Vector2.ZERO
		history.clear()
		_invuln_t = INVULN_TIME
	else:
		dead = true
		main.on_player_died()


func _drop_carried() -> void:
	if carrying:
		carrying.drop()
		carrying = null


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


func _animate(delta: float) -> void:
	_anim_t += delta
	_ensure_shadow(8.0)
	_shadow.visible = is_on_floor()
	if puppet:
		var pose := "hurt" if _hurt_t > 0.0 or dead else ("cheer" if main.is_won() and is_on_floor() else ("push" if pushing else ("duck" if crouching else ("hold" if stacked or carrying else ""))))
		puppet.update(delta, velocity, is_on_floor(), pose, _attack_t)
		_sprite.flip_h = facing < 0
		if pushing:
			_shield_fx.queue_redraw()
		return
	var f: int
	if _hurt_t > 0.0 or dead:
		f = F_HURT
	elif is_attacking():
		if _attack_t < ATTACK_ACTIVE_FROM:
			f = F_ATTACK[0]
		elif _attack_t <= ATTACK_ACTIVE_TO:
			f = F_ATTACK[1]
		else:
			f = F_ATTACK[2]
	elif pushing:
		f = F_HURT   # eyes squeezed shut, straining
	elif not is_on_floor():
		f = F_JUMP if velocity.y < 0.0 else F_FALL
	elif absf(velocity.x) > 6.0:
		f = F_WALK[int(_anim_t * 10.0) % F_WALK.size()]
	else:
		f = F_IDLE[int(_anim_t * 1.6) % F_IDLE.size()]
	_sprite.frame = f
	_sprite.rotation = facing * 0.14 if pushing else 0.0
	_sprite.flip_h = (facing < 0) != (leader() == "dino" and is_attacking() and int(_attack_t * 20.0) % 2 == 0)
