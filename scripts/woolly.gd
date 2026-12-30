extends RefCounted
## Knitted look: loads the pre-rendered 3D toys and plays their animation and draws the felt panels.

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


## Frees the ground and backdrop art of the other worlds when a level starts.
static func keep_theme(theme: String, toys: Array) -> void:
	for n in _cache.keys():
		for th in ["jungle", "rain", "snow", "pond", "ember", "cloud"]:
			if th != theme and n.contains("_" + th):
				_cache.erase(n)
				break
		if n.begins_with("bd_") or n.begins_with("ui_map") or n == "ui_logo" or (Data.CHARS.has(n) and not n in toys):   # toys that play again stay loaded
			_cache.erase(n)


## Prop art: name -> how high its picture centre sits above the ground, in game px.
const LIFT := {"tree": 31.1, "flower0": 4.8, "flower1": 4.8, "flower2": 4.8, "leaves": 6.3, "yarnball": 4.8, "sign": 9.2,
	"spikes": 5.2, "fire": 7.9, "fire_top": 7.9, "vines": 7.9, "barrel": 7.2, "cage": 13.8, "flag": 11.0, "arch": 19.0, "spot": 11.5}
const PX := 16.0 / 112.0


## Draws a prop standing on `foot`. `wob` leans it a little (flames, leaves).
static func draw_prop(ci: CanvasItem, n: String, foot: Vector2, k := 1.0, col := Color.WHITE, wob := 0.0) -> void:
	var t := tex(n)
	var s := t.get_size() * PX * k
	var lift: float = LIFT["tree" if n.begins_with("tree") else n] * k
	ci.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(wob, 1), foot))
	ci.draw_texture_rect(t, Rect2(-s.x / 2.0, -lift - s.y / 2.0, s.x, s.y), false, col)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## A stuffed felt patch with a running stitch around the edge (all menus and signs).
static func panel(ci: CanvasItem, r: Rect2, col: Color, stitch := Color(1, 0.96, 0.86, 0.9), radius := 3.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(radius))
	sb.corner_detail = 6
	sb.border_color = col.darkened(0.28)
	sb.border_width_bottom = 1
	sb.shadow_color = Color(0.05, 0.02, 0.1, 0.28)
	sb.shadow_size = 1
	sb.shadow_offset = Vector2(0, 1)
	sb.draw(ci.get_canvas_item(), r)
	var f := tex("felt")
	var q := r.grow(-minf(1.0, radius * 0.4))
	ci.texture_filter = LINEAR
	ci.draw_texture_rect_region(f, q, Rect2(Vector2.ZERO, q.size * minf(3.3, 510.0 / maxf(q.size.x, q.size.y))), Color(1, 1, 1, 0.55), false, false)
	if stitch.a > 0.0 and r.size.y > 7.0:
		var i := r.grow(-1.9)
		for e in [[i.position, Vector2.RIGHT, i.size.x], [Vector2(i.position.x, i.end.y), Vector2.RIGHT, i.size.x], [i.position, Vector2.DOWN, i.size.y], [Vector2(i.end.x, i.position.y), Vector2.DOWN, i.size.y]]:
			var n := maxi(int(e[2] / 3.0), 1)
			var st: float = e[2] / n
			for j in n:
				var a: Vector2 = e[0] + e[1] * (j * st + st * 0.2)
				ci.draw_line(a, a + e[1] * st * 0.6, stitch, 0.55, true)


## One frame of a toy, feet at `foot`, drawn directly (menus).
static func draw_toy(ci: CanvasItem, who: String, anim: String, i: int, foot: Vector2, k := 1.0, flip := false, col := Color.WHITE) -> void:
	var d: Dictionary = Data.CHARS[who]
	var a: Array = d.anims[anim]
	var f := int(a[0]) + posmod(i, int(a[1]))
	var s: float = d.ppu * k
	ci.texture_filter = LINEAR
	ci.draw_set_transform(foot, 0.0, Vector2(-s if flip else s, s))
	ci.draw_texture_rect_region(tex(who), Rect2(-d.w / 2.0, -d.foot, d.w, d.h), Rect2((f % int(d.cols)) * d.w, (f / int(d.cols)) * d.h, d.w, d.h), col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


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
	var ppu := 0.12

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
		spr.texture = load("res://scripts/woolly.gd").tex(w)
		spr.hframes = d.cols
		spr.vframes = d.rows
		ppu = d.ppu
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
		spr.scale = ppu * Vector2(1.0 - sq * 0.75, 1.0 + sq)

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
		spr.scale.y *= 0.92 if pose == "duck" else 1.0      # stay under a one-tile gap
		if pose == "hurt":
			show("hurt", 0)
		elif pose == "duck":
			if attack >= 0.0:
				show("low", 0 if attack < 0.06 else 1)
			elif absf(vel.x) > 4.0:
				phase += absf(vel.x) * delta / 20.0 * 6.0
				show("crawl", int(phase))
			else:
				show("duck", 0)
		elif pose == "ride":
			show("ride", 0)
		elif pose == "hold" and attack < 0.0:
			if not floor_:
				show("holdjump", 0)
			elif absf(vel.x) > 6.0:
				phase += absf(vel.x) * delta / 32.0 * 6.0
				show("holdrun", int(phase))
			else:
				show("hold", 0)
		elif attack >= 0.0:
			var pn := int(Data.CHARS[who].anims.punch[1])
			if pn == 2:      # froggy, ellie, pan: wind up, let go
				show("punch", 0 if attack < 0.06 else 1)
			elif pn == 8:    # dino: tail spin
				show("punch", mini(int(attack / 0.30 * 8.0), 7))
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
