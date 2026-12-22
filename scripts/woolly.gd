extends RefCounted
## Knitted look: loads the pre-rendered 3D toys and plays their animation (used only by the woolly level).

const Data := preload("res://scripts/woolly_data.gd")
const DIR := "res://assets/woolly/"
const LINEAR := CanvasItem.TEXTURE_FILTER_LINEAR


static var _cache := {}   # draw calls do not keep textures alive, so hold them here


static func tex(n: String) -> Texture2D:
	if _cache.has(n):
		return _cache[n]
	var t: Texture2D = load(DIR + n + ".png")
	if t == null:
		push_error("woolly: missing texture " + n)
	_cache[n] = t
	return t


## Frees the art when leaving the knitted level.
static func release() -> void:
	_cache.clear()


## A static prop (art rendered at 112 px per 16 px tile).
static func prop(s: Sprite2D, n: String) -> void:
	s.texture = tex(n)
	s.hframes = 1
	s.vframes = 1
	s.frame = 0
	s.texture_filter = LINEAR
	s.scale = Vector2.ONE * (16.0 / 112.0)


## Animation state for one toy. The sprite's origin sits at its feet, so squash and stretch stay planted.
class Puppet:
	var who := ""
	var spr: Sprite2D
	var phase := 0.0
	var t := 0.0
	var land_t := 0.0
	var was_floor := true
	var fall_v := 0.0
	var sq := 0.0          # + = stretched, - = squashed
	var sqv := 0.0

	func _init(s: Sprite2D) -> void:
		spr = s
		s.texture_filter = LINEAR
		s.centered = false
		s.position = Vector2.ZERO

	func set_who(w: String) -> void:
		if w == who:
			return
		who = w
		var d: Dictionary = Data.CHARS[w]
		spr.frame = 0
		spr.texture = load(DIR + w + ".png")
		spr.hframes = d.cols
		spr.vframes = d.rows
		spr.offset = Vector2(-d.w / 2.0, -d.foot)
		kick(3.0)

	func kick(v: float) -> void:
		sqv = clampf(sqv + v, -5.0, 4.0)

	func show(anim: String, i: int) -> void:
		var a: Array = Data.CHARS[who].anims[anim]
		spr.frame = int(a[0]) + posmod(i, int(a[1]))

	func springs(delta: float, target: float) -> void:
		sqv += ((target - sq) * 420.0 - sqv * 15.0) * delta
		sq = clampf(sq + sqv * delta, -0.28, 0.20)
		spr.scale = Data.PX_PER_UNIT * Vector2(1.0 - sq * 0.75, 1.0 + sq)

	## vel in px/s. Extra poses win over movement: "hurt", "push", "cheer", or attack >= 0 (seconds into the attack).
	func update(delta: float, vel: Vector2, floor_: bool, pose := "", attack := -1.0) -> void:
		t += delta
		land_t = maxf(land_t - delta, 0.0)
		if floor_ and not was_floor and fall_v > 60.0:
			land_t = 0.13
			kick(-clampf(fall_v / 40.0, 2.0, 5.5))
		elif not floor_ and was_floor and vel.y < 0.0:
			kick(3.2)
		was_floor = floor_
		if not floor_:
			fall_v = vel.y
		springs(delta, 0.0 if floor_ else clampf(absf(vel.y) / 2600.0, 0.0, 0.10))
		if pose == "hurt":
			show("hurt", 0)
		elif attack >= 0.0:
			if who == "froggy":
				show("punch", 0 if attack < 0.06 else 1)
			else:
				show("punch", 0 if attack < 0.06 else (1 if attack < 0.10 else (2 if attack < 0.22 else 3)))
		elif pose == "push":
			phase += delta * 7.0
			show("push", int(phase))
		elif pose == "cheer":
			show("cheer", int(t * 15.0))
		elif not floor_:
			show("jump", 1 if vel.y < -170.0 else (2 if vel.y < -45.0 else (3 if vel.y < 70.0 else 4)))
		elif absf(vel.x) > 6.0:
			if land_t > 0.07:
				show("jump", 5)
			else:
				phase += absf(vel.x) * delta / 32.0 * 12.0   # one full stride every 32 px
				show("run", int(phase))
		elif land_t > 0.0:
			show("jump", 5 if land_t > 0.05 else 6)
		else:
			show("idle", int(t * 9.0))
