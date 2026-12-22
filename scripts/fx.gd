extends Node2D
## One-shot effects: punch spark, defeat poof, water splash, rock/wood debris,
## and "fly" (a buddy knocked out of the party, tumbling off screen).

const Woolly := preload("res://scripts/woolly.gd")
const FX_TEX := preload("res://assets/fx.png")
const DEBRIS_TEX := preload("res://assets/debris.png")
const WOOD_TEX := preload("res://assets/wood_debris.png")
# Frame indices in assets/fx.png - MUST match FX_FRAMES in tools/make_art.py
const FX_FRAME_COUNT := 11
const SEQ := {"spark": [0, 1], "poof": [2, 3, 4], "splash": [5, 6], "flame": [7, 8, 7, 8], "zap": [9, 10, 9]}

var kind := "spark"
var velocity := Vector2.ZERO
var tex: Texture2D = null      # for "fly"
var hframes := 1
var frame := 0
var flip := false
var woolly := false            # knitted level: every effect is a burst of little pom-poms
var vframes := 1
var _poms: Array = []
var _t := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	z_index = 5
	if woolly and kind != "fly":
		var n := 1 if kind == "debris" or kind == "wood" else (5 if kind == "spark" else 7)
		for i in n:
			var p := Sprite2D.new()
			p.texture = Woolly.tex("poms")
			p.hframes = 3
			p.frame = randi() % 3
			p.texture_filter = Woolly.LINEAR
			add_child(p)
			_poms.append([p, Vector2.from_angle(TAU * (i + randf() * 0.5) / n) * randf_range(45, 80) if n > 1 else Vector2.ZERO, randf_range(0.055, 0.10)])
		return
	_sprite = Sprite2D.new()
	if kind == "debris" or kind == "wood":
		_sprite.texture = DEBRIS_TEX if kind == "debris" else WOOD_TEX
	elif kind == "fly":
		_sprite.texture = tex
		_sprite.hframes = hframes
		_sprite.frame = frame
		_sprite.flip_h = flip
		_sprite.position = Vector2(0, -14)
		if woolly:
			_sprite.vframes = vframes
			_sprite.frame = frame
			_sprite.texture_filter = Woolly.LINEAR
			_sprite.scale = Vector2.ONE * Woolly.Data.PX_PER_UNIT
	else:
		if not SEQ.has(kind):
			push_error("fx.gd: unknown effect kind '%s'" % kind)
			queue_free()
			return
		_sprite.texture = FX_TEX
		_sprite.hframes = FX_FRAME_COUNT
		_sprite.frame = SEQ[kind][0]
	add_child(_sprite)


func _process(delta: float) -> void:
	_t += delta
	if woolly and kind != "fly":
		var life := 0.7 if kind == "debris" or kind == "wood" else 0.4
		if life > 0.5:
			velocity.y += 500.0 * delta
			position += velocity * delta
		for q in _poms:
			q[0].position += q[1] * delta
			q[1] *= 0.92
			q[0].scale = Vector2.ONE * q[2] * (1.0 - (_t / life) ** 2)
		if _t >= life:
			queue_free()
		return
	if kind == "fly":
		velocity.y += 400.0 * delta
		position += velocity * delta
		rotation += delta * 6.0 * signf(velocity.x)
		_sprite.visible = int(_t * 16.0) % 2 == 0
		if _t > 1.4:
			queue_free()
		return
	if kind == "debris" or kind == "wood":
		velocity.y += 500.0 * delta
		position += velocity * delta
		_sprite.visible = _t < 0.4 or int(_t * 20.0) % 2 == 0
		if _t > 0.7:
			queue_free()
		return
	var seq: Array = SEQ[kind]
	var i := int(_t / 0.07)
	if i >= seq.size():
		queue_free()
		return
	_sprite.frame = seq[i]
