extends Node2D
## Tigey's Adventure - demo area. Builds the level from LEVEL text, spawns Tigey,
## bunnies and rocks, and runs camera, parallax, HUD and touch controls.

const PixelFont := preload("res://scripts/pixel_font.gd")
const PlayerScript := preload("res://scripts/player.gd")
const BunnyScript := preload("res://scripts/bunny.gd")
const RockScript := preload("res://scripts/rock.gd")
const FxScript := preload("res://scripts/fx.gd")
const TILES_TEX := preload("res://assets/tiles.png")
const HILLS_TEX := preload("res://assets/hills.png")
const CLOUD_TEX := preload("res://assets/cloud.png")
const STAR_TEX := preload("res://assets/star.png")
const HEARTS_TEX := preload("res://assets/hearts.png")
const BUTTONS_TEX := preload("res://assets/buttons.png")

const TILE := 16
const VIEW := Vector2(160, 144)

# Tile indices in assets/tiles.png - MUST match TILE_ORDER in tools/make_art.py
const TILE_COUNT := 5
const T_GRASS := 0
const T_DIRT := 1
const T_BLOCK := 2
const T_FLOWER := 3
const T_TUFT := 4
# Button order in assets/buttons.png - MUST match BUTTON_ORDER in tools/make_art.py
const BUTTON_ACTIONS := ["move_left", "move_right", "jump", "punch"]

# Level legend:
#  .  empty     #  ground       =  stone block
#  P  Tigey     b  bunny        r  small rock (breakable)
#  B  boulder (2x2, this cell is its bottom-left)
#  *  goal star f  flower       t  grass tuft
const LEVEL := [
	"................................................................",
	"................................................................",
	"...................................................f............",
	".....................r...........................====...........",
	"...................====.....f.b.................................",
	"...........................#######..............................",
	"..P...ft.r.t.b.B........rr.#######.t......B.f.r.b.....b..rt..*..",
	"######################################..########################",
	"######################################..########################",
]

const INPUT_KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"jump": [KEY_Z, KEY_SPACE, KEY_UP, KEY_W, KEY_K],
	"punch": [KEY_X, KEY_J, KEY_C],
}
const CLOUDS := [Vector2(20, 14), Vector2(120, 30), Vector2(210, 10), Vector2(330, 26),
	Vector2(450, 16), Vector2(560, 34), Vector2(680, 12), Vector2(800, 24)]

var player: CharacterBody2D
var bunnies: Array = []
var rocks: Array = []
var level_w := 0

var _cells := {}          # Vector2i -> level char for solid cells
var _tiles: Array = []    # [Vector2i, tile index]
var _goal := Vector2.ZERO
var _camera: Camera2D
var _world_draw: Node2D
var _bg_far: Node2D
var _bg_clouds: Node2D
var _star: Sprite2D
var _hud: Node2D
var _time := 0.0
var _banner := ""
var _banner_sub := ""
var _banner_t := 0.0
var _won := false


func _ready() -> void:
	_setup_input()
	_build_background()
	_parse_level()
	_build_hud()
	_build_touch_controls()
	var touch := DisplayServer.is_touchscreen_available()
	_show_banner("TIGEY'S ADVENTURE", "A JUMP  B PUNCH" if touch else "Z JUMP  X PUNCH", 4.0)
	if "--autotest" in OS.get_cmdline_user_args():
		var t: Node = load("res://scripts/autotest.gd").new()
		t.set("main", self)
		add_child(t)


# ------------------------------------------------------------------ setup

func _setup_input() -> void:
	for action in INPUT_KEYS:
		if InputMap.has_action(action):
			continue   # already registered (scene reload)
		InputMap.add_action(action, 0.3)
		for k in INPUT_KEYS[action]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
		match action:
			"move_left", "move_right":
				var b := InputEventJoypadButton.new()
				b.button_index = JOY_BUTTON_DPAD_LEFT if action == "move_left" else JOY_BUTTON_DPAD_RIGHT
				InputMap.action_add_event(action, b)
				var m := InputEventJoypadMotion.new()
				m.axis = JOY_AXIS_LEFT_X
				m.axis_value = -1.0 if action == "move_left" else 1.0
				InputMap.action_add_event(action, m)
			"jump":
				var b := InputEventJoypadButton.new()
				b.button_index = JOY_BUTTON_A
				InputMap.action_add_event(action, b)
			"punch":
				for idx in [JOY_BUTTON_X, JOY_BUTTON_B]:
					var b := InputEventJoypadButton.new()
					b.button_index = idx
					InputMap.action_add_event(action, b)


func _build_background() -> void:
	_bg_far = Node2D.new()
	_bg_far.z_index = -10
	_bg_far.draw.connect(_draw_hills)
	add_child(_bg_far)
	_bg_clouds = Node2D.new()
	_bg_clouds.z_index = -9
	_bg_clouds.draw.connect(_draw_clouds)
	add_child(_bg_clouds)


func _parse_level() -> void:
	var start := Vector2(40, 112)
	for row in LEVEL:
		level_w = maxi(level_w, row.length())
	for y in LEVEL.size():
		var row: String = LEVEL[y]
		for x in level_w:
			var c := row[x] if x < row.length() else "."
			var cell := Vector2i(x, y)
			var foot := Vector2(x * TILE + TILE / 2.0, (y + 1) * TILE)
			match c:
				".":
					pass
				"#", "=":
					_cells[cell] = c
				"P":
					start = foot
				"b":
					_spawn_bunny(foot)
				"r":
					_spawn_rock(foot, false)
				"B":
					_spawn_rock(Vector2(x * TILE + TILE, (y + 1) * TILE), true)
				"*":
					_goal = foot + Vector2(0, -8)
				"f":
					_tiles.append([cell, T_FLOWER])
				"t":
					_tiles.append([cell, T_TUFT])
				_:
					push_error("LEVEL: unknown character '%s' at column %d row %d" % [c, x, y])

	for cell in _cells:
		var t := T_BLOCK
		if _cells[cell] == "#":
			var above := Vector2i(cell.x, cell.y - 1)
			t = T_DIRT if _cells.get(above, "") == "#" else T_GRASS
		_tiles.append([cell, t])

	# collision: merge each row's solid cells into horizontal runs
	for y in LEVEL.size():
		var x := 0
		while x < level_w:
			if _cells.has(Vector2i(x, y)):
				var x0 := x
				while x < level_w and _cells.has(Vector2i(x, y)):
					x += 1
				_add_wall(Rect2(x0 * TILE, y * TILE, (x - x0) * TILE, TILE))
			else:
				x += 1
	# invisible side walls
	_add_wall(Rect2(-TILE, -VIEW.y, TILE, VIEW.y * 3))
	_add_wall(Rect2(level_w * TILE, -VIEW.y, TILE, VIEW.y * 3))

	_world_draw = Node2D.new()
	_world_draw.z_index = 0
	_world_draw.draw.connect(_draw_tiles)
	add_child(_world_draw)

	_star = Sprite2D.new()
	_star.texture = STAR_TEX
	_star.position = _goal
	_star.z_index = 2
	add_child(_star)

	player = PlayerScript.new()
	player.main = self
	player.position = start
	player.z_index = 3
	add_child(player)

	_camera = Camera2D.new()
	add_child(_camera)
	_camera.make_current()
	_update_camera()


func _add_wall(r: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = r.size / 2.0
	body.add_child(cs)
	body.position = r.position
	add_child(body)


func _spawn_bunny(pos: Vector2) -> void:
	var b: CharacterBody2D = BunnyScript.new()
	b.main = self
	b.position = pos
	b.z_index = 2
	bunnies.append(b)
	add_child(b)


func _spawn_rock(pos: Vector2, boulder: bool) -> void:
	var r: StaticBody2D = RockScript.new()
	r.main = self
	r.setup(boulder)
	r.position = pos
	r.z_index = 1
	rocks.append(r)
	add_child(r)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_hud = Node2D.new()
	_hud.draw.connect(_draw_hud)
	layer.add_child(_hud)


func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	var spots := [Vector2(2, 118), Vector2(28, 118), Vector2(134, 118), Vector2(108, 118)]
	for i in BUTTON_ACTIONS.size():
		var tex := AtlasTexture.new()
		tex.atlas = BUTTONS_TEX
		tex.region = Rect2(i * 24, 0, 24, 24)
		var btn := TouchScreenButton.new()
		btn.texture_normal = tex
		btn.action = BUTTON_ACTIONS[i]
		btn.position = spots[i]
		btn.passby_press = i < 2
		btn.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		layer.add_child(btn)


# ------------------------------------------------------------------ queries used by actors

func is_solid_at(p: Vector2) -> bool:
	if _cells.has(Vector2i(floori(p.x / TILE), floori(p.y / TILE))):
		return true
	for r in rocks:
		if is_instance_valid(r) and r.body_rect().has_point(p):
			return true
	return false


func is_safe_ground(foot: Vector2) -> bool:
	return is_solid_at(foot + Vector2(-5, 2)) and is_solid_at(foot + Vector2(5, 2))


func resolve_punch(rect: Rect2, dir: int) -> bool:
	var landed := false
	for b in bunnies.duplicate():
		if is_instance_valid(b) and b.alive and rect.intersects(b.body_rect()):
			if b.hit(dir):
				landed = true
				spawn_fx("spark", rect.intersection(b.body_rect()).get_center())
				play_sfx_hook("hit")
	for r in rocks.duplicate():
		if is_instance_valid(r) and rect.intersects(r.body_rect()):
			landed = true
			spawn_fx("spark", rect.intersection(r.body_rect()).get_center())
			r.hit(dir)
			if r.breakable:
				rocks.erase(r)
				play_sfx_hook("rock_break")
			else:
				play_sfx_hook("clink")
	return landed


# ------------------------------------------------------------------ events

func play_sfx_hook(_name: String) -> void:
	pass   # sound effects + music slot in here once Steven's audio is added


func spawn_fx(kind: String, pos: Vector2) -> void:
	var f: Node2D = FxScript.new()
	f.kind = kind
	f.position = pos
	add_child(f)


func spawn_debris(pos: Vector2, dir: int) -> void:
	for v in [Vector2(40, -150), Vector2(80, -110), Vector2(20, -90), Vector2(65, -170)]:
		var f: Node2D = FxScript.new()
		f.kind = "debris"
		f.position = pos
		f.velocity = Vector2(v.x * dir + randf_range(-10, 10), v.y)
		add_child(f)


func on_bunny_defeated(b: Node) -> void:
	bunnies.erase(b)
	spawn_fx("poof", b.position + Vector2(0, -8))
	play_sfx_hook("defeat")


func on_player_health_changed() -> void:
	_hud.queue_redraw()


func on_player_fell() -> void:
	player.health -= 1
	on_player_health_changed()
	if player.health <= 0:
		player.dead = true
		on_player_died()
	else:
		player.respawn_at(player.last_safe)


func on_player_died() -> void:
	player.controls_locked = true
	_show_banner("OUCH!", "TRY AGAIN", 2.0)
	get_tree().create_timer(1.6).timeout.connect(func(): get_tree().reload_current_scene())


func _win() -> void:
	_won = true
	player.controls_locked = true
	_show_banner("DEMO CLEAR!", "THANKS FOR PLAYING", 99.0)
	play_sfx_hook("win")
	get_tree().create_timer(4.0).timeout.connect(func(): get_tree().reload_current_scene())


func _show_banner(title: String, sub: String, secs: float) -> void:
	_banner = title
	_banner_sub = sub
	_banner_t = secs
	if _hud:
		_hud.queue_redraw()


# ------------------------------------------------------------------ loop

func _physics_process(_delta: float) -> void:
	if player.dead or _won:
		return
	var pr: Rect2 = player.body_rect()
	for b in bunnies:
		if is_instance_valid(b) and b.alive and b.hurt_t <= 0.0 and pr.intersects(b.body_rect()):
			player.take_hit(b.position.x)
			break
	if pr.grow(2).has_point(_goal):
		_win()


func _process(delta: float) -> void:
	_time += delta
	_update_camera()
	_star.position = _goal + Vector2(0, roundf(sin(_time * 4.0) * 2.0))
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_hud.queue_redraw()


func _update_camera() -> void:
	var cx := clampf(roundf(player.position.x), VIEW.x / 2.0, level_w * TILE - VIEW.x / 2.0)
	_camera.position = Vector2(cx, VIEW.y / 2.0)
	var left := cx - VIEW.x / 2.0
	_bg_far.position.x = roundf(left * 0.6)
	_bg_clouds.position.x = roundf(left * 0.8)


# ------------------------------------------------------------------ drawing

func _draw_hills() -> void:
	var x := -128
	while x < level_w * TILE + 128:
		_bg_far.draw_texture(HILLS_TEX, Vector2(x, 56))
		x += 128


func _draw_clouds() -> void:
	for c in CLOUDS:
		_bg_clouds.draw_texture(CLOUD_TEX, c)


func _draw_tiles() -> void:
	for entry in _tiles:
		var cell: Vector2i = entry[0]
		var t: int = entry[1]
		_world_draw.draw_texture_rect_region(TILES_TEX, Rect2(cell * TILE, Vector2(TILE, TILE)),
			Rect2(t * TILE, 0, TILE, TILE))


func _draw_hud() -> void:
	for i in PlayerScript.MAX_HEALTH:
		var full: bool = i < player.health
		_hud.draw_texture_rect_region(HEARTS_TEX, Rect2(4 + i * 9, 4, 8, 8),
			Rect2(0 if full else 8, 0, 8, 8))
	if _banner_t > 0.0 and _banner != "":
		var w := maxi(PixelFont.width(_banner), PixelFont.width(_banner_sub)) + 12
		_hud.draw_rect(Rect2(roundf(VIEW.x / 2.0 - w / 2.0), 26, w, 22), Color(0.094, 0.063, 0.125, 0.75))
		PixelFont.draw_centered(_hud, _banner, VIEW.x / 2.0, 30, Color(0.973, 0.847, 0.251))
		PixelFont.draw_centered(_hud, _banner_sub, VIEW.x / 2.0, 39)
