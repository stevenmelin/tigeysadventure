extends StaticBody2D
## Small rocks break with one punch. Boulders are solid: stand on them, punching just shakes them.
## Node origin = bottom-centre.

const ROCK_TEX := preload("res://assets/rock.png")
const BOULDER_TEX := preload("res://assets/boulder.png")

var main: Node
var breakable := true
var _size := Vector2(14, 11)
var _sprite: Sprite2D
var _shake := 0.0


func setup(is_boulder: bool) -> void:
	breakable = not is_boulder
	_size = Vector2(28, 24) if is_boulder else Vector2(14, 11)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = _size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -_size.y / 2.0)
	add_child(cs)
	_sprite = Sprite2D.new()
	_sprite.texture = ROCK_TEX if breakable else BOULDER_TEX
	_sprite.position = Vector2(0, -8) if breakable else Vector2(0, -16)
	add_child(_sprite)


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-_size.x / 2.0, -_size.y), _size)


func hit(dir: int) -> void:
	if breakable:
		main.spawn_debris(position + Vector2(0, -6), dir)
		queue_free()
	else:
		_shake = 0.15


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake -= delta
		_sprite.position.x = (1.0 if int(_shake * 60.0) % 2 == 0 else -1.0) if _shake > 0.0 else 0.0
