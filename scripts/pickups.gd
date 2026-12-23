extends Node2D
## Small moving things: "bone" (collectible), "water" (Ellie's spit), "crate" (buddy crate),
## "barrel" (boss-arena throwable: rolls along the ground after it lands, smashes into Big Teddy),
## "rock" (a small rock Ellie lifted - shatters on impact and drops its bones), "zap" (Ellie's Zap Ball spit).
## One script, three kinds, so each stays tiny. Node origin = bottom-centre.

const Woolly := preload("res://scripts/woolly.gd")
const BONE_TEX := preload("res://assets/bone.png")
const WATER_TEX := preload("res://assets/water.png")
const CRATE_TEX := preload("res://assets/crate.png")
const BARREL_TEX := preload("res://assets/barrel.png")
const BARREL_ROLL_SPEED := 120.0
const ROCK_TEX := preload("res://assets/rock.png")
const ZAP_TEX := preload("res://assets/zap.png")
const ZAP_FRAME_COUNT := 2      # MUST match ZAP_FRAMES in tools/make_art.py
const ZAP_SPEED := 210.0
const ZAP_LIFE := 0.6

const WATER_SPEED := 170.0
const WATER_LIFE := 0.65

var main: Node
var kind := "bone"
var velocity := Vector2.ZERO
var dir := 1
var state := "idle"        # crate/barrel: idle / carried / thrown / rolling (barrel) / drop_in (falling in from above)
var holder: Node = null
var bones := 0             # rock: bones hidden inside

var _t := 0.0
var _landed := false
var leaf := false
var floating := false      # knitted level: bone hanging in the air
var _sprite: Sprite2D


func _ready() -> void:
	_sprite = Sprite2D.new()
	leaf = (kind == "water" or kind == "zap") and main.hero != null and main.hero.leader() == "pan"
	match kind:
		"heart":
			z_index = 4
		"bone":
			_sprite.texture = BONE_TEX
			_sprite.position = Vector2(0, -5)
			z_index = 4
		"water":
			_sprite.texture = WATER_TEX
			_sprite.flip_h = dir < 0
			z_index = 4
		"crate", "barrel":
			_sprite.texture = CRATE_TEX if kind == "crate" else BARREL_TEX
			_sprite.position = Vector2(0, -8)
			z_index = 1
		"rock":
			_sprite.texture = ROCK_TEX
			_sprite.hframes = 4
			_sprite.frame = 0
			_sprite.position = Vector2(0, -8)
			z_index = 1
		"zap":
			_sprite.texture = ZAP_TEX
			_sprite.hframes = ZAP_FRAME_COUNT
			_sprite.flip_h = dir < 0
			z_index = 4
		_:
			push_error("pickups.gd: unknown kind '%s'" % kind)
			queue_free()
			return
	add_child(_sprite)
	if main.woolly:
		if kind == "bone":
			_sprite.texture = Woolly.tex("bone")
			_sprite.hframes = 12
			_sprite.texture_filter = Woolly.LINEAR
			_sprite.scale = Vector2.ONE * 0.117
			_t = position.x * 0.05
			_landed = floating
		elif kind == "crate" or kind == "rock":
			Woolly.prop(_sprite, kind)
		elif kind == "barrel" or kind == "water" or kind == "zap":
			Woolly.prop(_sprite, "leafshot" if leaf else kind)
			if kind == "zap":
				_sprite.scale *= 1.15
			if leaf:      # Pan throws real leaves; the Zap upgrade makes them golden
				_sprite.rotation = -0.3
				if kind == "zap":
					_sprite.modulate = Color(1.7, 1.35, 0.4)
		elif kind == "heart":
			Woolly.prop(_sprite, "heart")
			_landed = true
			_t = position.x * 0.05
			if main.hearts.get(main.current_level, 0) & (1 << main._heart_nodes.size()):
				_sprite.modulate = Color(1, 1, 1, 0.38)      # already found


func body_rect() -> Rect2:
	match kind:
		"crate", "barrel", "rock":
			return Rect2(position + Vector2(-8, -16), Vector2(16, 16))
		"zap":
			return Rect2(position + Vector2(-5, -4), Vector2(10, 8))
		"water":
			return Rect2(position + Vector2(-4, -3), Vector2(8, 6))
	return Rect2(position + Vector2(-6, -10), Vector2(12, 10))


func _physics_process(delta: float) -> void:
	_t += delta
	match kind:
		"bone":
			_bone(delta)
		"heart":
			_sprite.position.y = -8.0 + sin(_t * 3.0) * 1.6
			_sprite.rotation = sin(_t * 2.0) * 0.14
			if main.hero.body_rect().intersects(body_rect().grow(1.0)):
				main.on_heart_collected(self)
				set_physics_process(false)
				queue_free()
		"water", "zap":
			_water(delta)
		"crate", "barrel", "rock":
			_crate(delta)


func _bone(delta: float) -> void:
	if main.woolly:
		_sprite.frame = int(_t * 12.0) % 12
	if not _landed:
		velocity.y += 500.0 * delta
		if main.is_solid_at(position + Vector2(signf(velocity.x) * 6.0, -4.0)):
			velocity.x = 0.0
		position += velocity * delta
		if velocity.y > 0.0 and main.is_solid_at(position + Vector2(0, 1)):
			_landed = true
			position.y = floorf(position.y)
	else:
		_sprite.position.y = -5.0 + (sin(_t * 4.0) * 1.2 if main.woolly else roundf(sin(_t * 5.0)))
	if _t > 0.25 and main.hero.body_rect().intersects(body_rect()):
		main.on_bone_collected(self)
		queue_free()
	elif position.y > main.level_h + 32.0:
		queue_free()


func _water(delta: float) -> void:
	var zap := kind == "zap"
	position.x += dir * (ZAP_SPEED if zap else WATER_SPEED) * delta
	if leaf:
		_sprite.rotation += dir * 15.0 * delta
		position.y += sin(_t * 18.0) * 30.0 * delta
	elif zap:
		if main.woolly:
			_sprite.rotation += dir * 18.0 * delta
		else:
			_sprite.frame = int(_t * 20.0) % ZAP_FRAME_COUNT
	else:
		position.y += 25.0 * _t * delta
	if main.resolve_water(body_rect(), dir, 2 if zap else 1) or main.is_solid_at(position) or _t > (ZAP_LIFE if zap else WATER_LIFE):
		main.spawn_fx("poof" if leaf else ("zap" if zap else "splash"), position)
		queue_free()


func is_throwable_ready() -> bool:
	return state == "idle"


func pick_up(h: Node) -> void:
	state = "carried"
	holder = h
	z_index = 4
	_sprite.rotation = 0.0


func throw(d: int) -> void:
	state = "thrown"
	holder = null
	velocity = Vector2(d * 140.0, -90.0)
	position.x += d * 6.0
	_t = 0.0


func drop() -> void:
	state = "thrown"
	holder = null
	velocity = Vector2.ZERO
	_t = 0.0


func _crate(delta: float) -> void:
	match state:
		"carried":
			if is_instance_valid(holder):
				position = holder.position + Vector2(0, -25)
		"drop_in":
			velocity.y = minf(velocity.y + 520.0 * delta, 260.0)
			position += velocity * delta
			if velocity.y > 0.0 and main.is_solid_at(position + Vector2(0, 1)):
				position.y = floorf(position.y / 16.0) * 16.0
				state = "idle"
				main.play_sfx("boss_land")
		"thrown":
			velocity.y += 520.0 * delta
			position += velocity * delta
			if kind == "barrel":
				_sprite.rotation += signf(velocity.x) * 12.0 * delta
			var d := 1 if velocity.x >= 0.0 else -1
			var ahead := Vector2(d * 8.0, -8.0)
			if _t > 0.04 and (main.break_block_at(position + ahead) or main.is_solid_at(position + ahead) or main.crate_hits(body_rect(), d)):
				_smash()
			elif _t > 0.04 and main.is_solid_at(position + Vector2(0, 1)):
				if kind == "barrel" and absf(velocity.x) < 1.0:
					state = "idle"            # dropped (not thrown): just sits there
					position.y = floorf(position.y / 16.0) * 16.0
				elif kind == "barrel":
					state = "rolling"         # barrels land and keep rolling
					position.y = floorf(position.y / 16.0) * 16.0
					velocity = Vector2(d * BARREL_ROLL_SPEED, 0.0)
				else:
					_smash()
			elif position.y > main.level_h + 40.0:
				_smash()
		"rolling":
			var d := 1 if velocity.x >= 0.0 else -1
			position.x += velocity.x * delta
			_sprite.rotation += d * 14.0 * delta
			if not main.is_solid_at(position + Vector2(0, 1)):
				state = "thrown"           # rolled off a ledge
				_t = 0.05
			elif main.is_solid_at(position + Vector2(d * 8.0, -8.0)) or main.crate_hits(body_rect(), d) or _t > 4.0:
				_smash()


func _smash() -> void:
	main.on_crate_smashed(self)
	queue_free()
