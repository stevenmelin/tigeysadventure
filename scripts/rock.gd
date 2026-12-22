extends StaticBody2D
## Rocks crack and shatter when punched (or hit by a thrown crate). Small rocks: 1 hit. Boulders: 3 hits.
## Each rock hides 0-3 bones that pop out when it breaks. Water just splashes off.
## Node origin = bottom-centre.

const Woolly := preload("res://scripts/woolly.gd")
const ROCK_TEX := preload("res://assets/rock.png")
const BOULDER_TEX := preload("res://assets/boulder.png")
# MUST match ROCK_FRAMES / BOULDER_FRAMES in tools/make_art.py
const ROCK_FRAME_COUNT := 4       # intact, crack, split, crumble
const BOULDER_FRAME_COUNT := 5    # intact, crack1, crack2, split, crumble
const BOULDER_HP := 3

var main: Node
var boulder := false
var hp := 1
var bones := 0
var breaking := false
var pushable := false   # heavy push-stone (level char H): unbreakable, blue-gray, slides when pushed

var _size := Vector2(14, 11)
var _sprite: Sprite2D
var _cs: CollisionShape2D
var _shake := 0.0
var _break_t := 0.0


func setup(is_boulder: bool, bone_count: int) -> void:
	boulder = is_boulder
	hp = BOULDER_HP if boulder else 1
	bones = bone_count
	_size = Vector2(28, 24) if boulder else Vector2(14, 11)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = _size
	_cs = CollisionShape2D.new()
	_cs.shape = shape
	_cs.position = Vector2(0, -_size.y / 2.0)
	add_child(_cs)
	_sprite = Sprite2D.new()
	_sprite.texture = BOULDER_TEX if boulder else ROCK_TEX
	_sprite.hframes = BOULDER_FRAME_COUNT if boulder else ROCK_FRAME_COUNT
	_sprite.position = Vector2(0, -16) if boulder else Vector2(0, -8)
	add_child(_sprite)
	if main.woolly:
		Woolly.prop(_sprite, "rock" if not boulder else ("stone" if pushable else "boulder"))
		_sprite.position.y = (-11.7 if pushable else -12.3) if boulder else -6.4


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-_size.x / 2.0, -_size.y), _size)


## Returns true if the hit connected.
func hit(dir: int, dmg := 1) -> bool:
	if breaking:
		return false
	if pushable:
		_shake = 0.1
		main.play_sfx("clink")
		return false
	hp -= dmg
	if hp > 0:
		if not main.woolly:
			_sprite.frame = BOULDER_HP - hp   # crack1, crack2
		_shake = 0.15
		main.play_sfx("clink")
		return true
	breaking = true
	_cs.set_deferred("disabled", true)
	main.on_rock_broken(self, dir)
	return true


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake -= delta
		_sprite.position.x = (1.0 if int(_shake * 60.0) % 2 == 0 else -1.0) if _shake > 0.0 else 0.0
	if breaking:
		_break_t += delta
		if main.woolly:   # unravels: shrinks away while the pom-poms fly
			_sprite.scale *= 0.80
			if _break_t > 0.2:
				queue_free()
			return
		var split := 3 if boulder else 2
		if _break_t < 0.08:
			_sprite.frame = split
		elif _break_t < 0.22:
			_sprite.frame = split + 1
			_sprite.modulate.a = 1.0 if int(_break_t * 40.0) % 2 == 0 else 0.4
		else:
			queue_free()
