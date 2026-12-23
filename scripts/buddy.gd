extends CharacterBody2D
## The buddy in mid-air after a buddy throw. Lands on anything the hero could stand on, then main brings the hero over.
## Same body size as the hero, so wherever the buddy lands the hero fits too.

const Woolly := preload("res://scripts/woolly.gd")
const H := 20.0

var main: Node
var who := ""
var dir := 1
var speed := 95.0
var _t := 0.0
var _sprite: Sprite2D
var _puppet: RefCounted
var _hit := {}


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, H)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -H / 2.0)
	add_child(cs)
	_sprite = Sprite2D.new()
	add_child(_sprite)
	_puppet = Woolly.Puppet.new(_sprite)
	_puppet.set_who(who)
	_puppet.show("jump", 3)
	_puppet.kick(4.0)
	z_index = 4


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-7, -18), Vector2(14, 18))


func _physics_process(delta: float) -> void:
	_t += delta
	velocity.x = dir * speed
	velocity.y = minf(velocity.y + 720.0 * delta, 260.0)
	move_and_slide()
	_puppet.springs(delta, 0.06)
	_sprite.flip_h = dir < 0
	# spin around the middle of the toy
	var a := dir * _t * 11.0 if velocity.y < 60.0 else lerp_angle(_sprite.rotation, 0.0, 0.25)
	_sprite.rotation = a
	_sprite.position = Vector2(0, -12) + Vector2(0, 12).rotated(a)
	if main.crate_hits(body_rect(), dir):
		main.play_sfx("hit")
	if is_on_ceiling():
		main.break_block_at(position + Vector2(-4, -H - 3.0))
		main.break_block_at(position + Vector2(4, -H - 3.0))
	if is_on_floor():
		main.on_buddy_landed(self, true)
	elif position.y > main.level_h + 24.0 or _t > 3.0:
		main.on_buddy_landed(self, false)
