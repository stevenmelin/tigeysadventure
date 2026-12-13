extends Node2D
## One-shot effects: punch spark, defeat poof, rock debris.

const FX_TEX := preload("res://assets/fx.png")
const DEBRIS_TEX := preload("res://assets/debris.png")
# Frame indices in assets/fx.png - MUST match FX_FRAMES in tools/make_art.py
const FX_FRAME_COUNT := 5
const SEQ := {"spark": [0, 1], "poof": [2, 3, 4]}

var kind := "spark"
var velocity := Vector2.ZERO
var _t := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	z_index = 5
	_sprite = Sprite2D.new()
	if kind == "debris":
		_sprite.texture = DEBRIS_TEX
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
	if kind == "debris":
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
