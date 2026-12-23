extends Node2D
## Dodge-me toys: "inch" (Inchy, a caterpillar so flat only LOW attacks reach it), "bee" (Buzz, flies loops around home) and "pins" (Prickles the pincushion, patrols its platform).
## One hit defeats them. Same interface as bunny.gd. Node origin = bottom-centre.

const Woolly := preload("res://scripts/woolly.gd")
const PINS_SPEED := 24.0

var main: Node
var kind := "bee"
var alive := true
var hurt_t := 0.0
var dir := -1
var home := Vector2.ZERO
var _t := 0.0
var _vel := Vector2.ZERO
var _sprite: Sprite2D


func _ready() -> void:
	home = position
	_t = fposmod(position.x * 0.37 + position.y * 0.11, TAU)
	_sprite = Sprite2D.new()
	_sprite.texture = Woolly.tex(kind)
	_sprite.hframes = 4
	_sprite.texture_filter = Woolly.LINEAR
	_sprite.scale = Vector2.ONE * 0.105
	_sprite.position = Vector2(0, {"pins": -7.0, "bee": -8.0, "inch": -6.2}[kind])
	if kind == "inch":
		_sprite.scale *= 1.15
	add_child(_sprite)


func body_rect() -> Rect2:
	if kind == "inch":
		return Rect2(position + Vector2(-7.0, -4.5), Vector2(14, 4.5))
	return Rect2(position + Vector2(-5.5, -11), Vector2(11, 9.5))


func hit(from_dir: int, _dmg := 1) -> bool:
	if not alive or hurt_t > 0.0:
		return false
	hurt_t = 0.45
	_vel = Vector2(from_dir * 110.0, -150.0)
	return true


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_t += delta
	if hurt_t > 0.0:       # knocked away, tumbling
		hurt_t -= delta
		_vel.y += 520.0 * delta
		position += _vel * delta
		_sprite.rotation += signf(_vel.x) * 14.0 * delta
		_sprite.modulate = Color(1, 0.7, 0.7) if int(hurt_t * 30.0) % 2 == 0 else Color.WHITE
		if hurt_t <= 0.0:
			alive = false
			main.on_bunny_defeated(self)
			queue_free()
		return
	if kind == "bee":
		var was := position.x
		position = home + Vector2(sin(_t * 1.25) * 30.0, sin(_t * 2.5) * 11.0)
		dir = 1 if position.x > was else -1
		_sprite.frame = int(_t * 22.0) % 4
		_sprite.rotation = dir * 0.12
	else:
		if main.is_solid_at(position + Vector2(dir * 8.0, -5.0)) or not main.is_solid_at(position + Vector2(dir * 7.0, 2.0)) or main.nears_flag(position, dir):
			dir = -dir
		position.x += dir * (PINS_SPEED if kind == "pins" else 11.0) * delta
		_sprite.frame = int(_t * 8.0) % 4
		_sprite.scale = Vector2.ONE * (0.121 if kind == "inch" else 0.105) * Vector2(1.0 + 0.05 * sin(_t * 12.0), 1.0 - 0.05 * sin(_t * 12.0))
	_sprite.flip_h = dir > 0      # rendered facing left
