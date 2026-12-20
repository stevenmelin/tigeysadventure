extends Node2D
## Tigey's Adventure - level 1. Builds the level from LEVEL text, spawns the hero party (Tigey + Ellie),
## bunnies, rocks, buddy crates and the Big Teddy boss arena where Jessica is held hostage.
## Also runs camera, parallax, HUD (bone counter), touch controls and the portrait "Game Boy" layout.

const PixelFont := preload("res://scripts/pixel_font.gd")
const HeroScript := preload("res://scripts/player.gd")
const BunnyScript := preload("res://scripts/bunny.gd")
const RockScript := preload("res://scripts/rock.gd")
const BearScript := preload("res://scripts/bear.gd")
const PickupScript := preload("res://scripts/pickups.gd")
const FxScript := preload("res://scripts/fx.gd")
const OverlayScript := preload("res://scripts/overlay.gd")
const TILES_TEX := preload("res://assets/tiles.png")
const HILLS_TEX := preload("res://assets/hills.png")
const CANOPY_TEX := preload("res://assets/canopy_top.png")   # hanging leaves + vines (near parallax)
const TILES_W2_TEX := preload("res://assets/tiles_w2.png")
const HILLS_W2_TEX := preload("res://assets/hills_w2.png")
const CANOPY_W2_TEX := preload("res://assets/canopy_top_w2.png")
const BUBBLE_TEX := preload("res://assets/bubble.png")
const BONE_TEX := preload("res://assets/bone.png")
const BUTTONS_TEX := preload("res://assets/buttons.png")
const JESSICA_TEX := preload("res://assets/jessica.png")
const CAGE_TEX := preload("res://assets/cage.png")

# Audio - Steven's own SFX (Pixel SFX Complete Collection) and music (SAGA series). See audio/SOURCES_*.txt
const SFX := {
	"jump": preload("res://audio/sfx/jump.ogg"),
	"punch": preload("res://audio/sfx/punch.ogg"),
	"spit": preload("res://audio/sfx/spit.ogg"),
	"hit": preload("res://audio/sfx/hit.ogg"),
	"clink": preload("res://audio/sfx/clink.ogg"),
	"rock_break": preload("res://audio/sfx/rock_break.ogg"),
	"bone": preload("res://audio/sfx/bone.ogg"),
	"pick_up": preload("res://audio/sfx/pick_up.ogg"),
	"throw": preload("res://audio/sfx/throw.ogg"),
	"crate_break": preload("res://audio/sfx/crate_break.ogg"),
	"buddy_join": preload("res://audio/sfx/buddy_join.ogg"),
	"swap": preload("res://audio/sfx/swap.ogg"),
	"hurt": preload("res://audio/sfx/hurt.ogg"),
	"defeat": preload("res://audio/sfx/defeat.ogg"),
	"died": preload("res://audio/sfx/died.ogg"),
	"boss_intro": preload("res://audio/sfx/boss_intro.ogg"),
	"boss_hit": preload("res://audio/sfx/boss_hit.ogg"),
	"boss_land": preload("res://audio/sfx/boss_land.ogg"),
	"boss_defeat": preload("res://audio/sfx/boss_defeat.ogg"),
	"tongue": preload("res://audio/sfx/tongue.ogg"),
	"frog_hop": preload("res://audio/sfx/frog_hop.ogg"),
	"pinky_hop": preload("res://audio/sfx/pinky_hop.ogg"),
	"dino_roar": preload("res://audio/sfx/dino_roar.ogg"),
	"tail_spin": preload("res://audio/sfx/tail_spin.ogg"),
	"wing_flap": preload("res://audio/sfx/wing_flap.ogg"),
	"splash": preload("res://audio/sfx/splash.ogg"),
	"bubble": preload("res://audio/sfx/bubble.ogg"),
	"pinky_hurt": preload("res://audio/sfx/pinky_hurt.ogg"),
	"ground_pound": preload("res://audio/sfx/ground_pound.ogg"),
	"pounce": preload("res://audio/sfx/pounce.ogg"),
	"glide": preload("res://audio/sfx/glide.ogg"),
	"world_enter": preload("res://audio/sfx/world_enter.ogg"),
	"quack": preload("res://audio/sfx/quack.ogg"),
}
const MUSIC_LEVEL := preload("res://audio/music/level1_sunny_platforming.ogg")
const MUSIC_BOSS := preload("res://audio/music/boss_the_big_baddie.ogg")
const MUSIC_VICTORY := preload("res://audio/music/victory_retro.ogg")
const MUSIC_W2_POND := preload("res://audio/music/w2_lily_pond.ogg")
const MUSIC_W2_SWAMP := preload("res://audio/music/w2_swamp.ogg")
const MUSIC_W2_BOSS := preload("res://audio/music/w2_boss_kraken_attack.ogg")
const MUSIC_WORLD_CLEAR := preload("res://audio/music/world_select_play_time.ogg")
const W2_SWAMP_COL := 44   # music switches from Lily Pond to Swamp here
const MUSIC_DB := -7.0     # music sits under the SFX
const DUCK_DB := -14.0     # music dips this much while a voice plays
# Voices recorded by Steven and his kids (pitch-shifted per character). See audio/SOURCES_voice.txt
const VOICES := {
	"tigey_intro": preload("res://audio/voice/tigey_intro.ogg"),
	"ellie_intro": preload("res://audio/voice/ellie_intro.ogg"),
	"big_beary": preload("res://audio/voice/big_beary.ogg"),
	"oh_jessica": preload("res://audio/voice/oh_jessica_song.ogg"),
}
const SPEAKER_TEX := preload("res://assets/speaker.png")
const SPEAKER_FRAME_COUNT := 2   # on, off - MUST match SPEAKER_FRAMES in tools/make_art.py
const SPEAKER_RECT := Rect2(140, 1, 18, 16)   # tap area, top-right of the game picture
const PAUSE_TEX := preload("res://assets/pause.png")
const PAUSE_RECT := Rect2(120, 1, 19, 16)     # II button, left of the speaker
const SETTINGS_PATH := "user://settings.cfg"
const SHOP_RECT := Rect2(0, 0, 38, 15)   # tap the bone counter to open the shop
const UPGRADE_IDS := ["zap", "flame", "shield"]
const SFX_VOICES := 8

const TILE := 16
const VIEW := Vector2(160, 144)       # the game picture; portrait adds a control panel below it

# Tile indices in assets/tiles.png - MUST match TILE_ORDER in tools/make_art.py
const TILE_COUNT := 5
const T_GRASS := 0
const T_DIRT := 1
const T_BLOCK := 2
const T_FLOWER := 3
const T_TUFT := 4
# Button order in assets/buttons.png - MUST match BUTTON_ORDER in tools/make_art.py
const BUTTON_ACTIONS := ["move_left", "move_right", "jump", "attack", "swap"]
# Jessica frames - MUST match JESSICA_FRAMES in tools/make_art.py
const JESSICA_FRAME_COUNT := 4
const J_SAD := [0, 1]
const J_HAPPY := [2, 3]

# Level legend:
#  .  empty     #  ground        =  stone block
#  P  hero      b  bunny         r  small rock (1 punch)   B  boulder (3 punches, 2x2, this cell = bottom-left)
#  c  buddy crate                o  barrel (throwable, rolls)
#  T  Big Teddy (boss)           J  Jessica's cage (2x2, this cell = bottom-left)
#  f  flower    t  grass tuft
# Columns from ARENA_COL to the end are the boss arena (camera locks once you walk in).
const ARENA_COL := 66
const LEVEL := [
	"................................................................................",
	"................................................................................",
	"...................................................f............................",
	".....................r...........................====...........................",
	"...................====.....f.b.................................................",
	"...........................#######..............................................",
	"..P...ft.r.t.b.B.......crr.#######.tc.....B.f.r.b.....b..rt........o.c.o..T..J..",
	"######################################..########################################",
	"######################################..########################################",
]

const ARENA_COL_W2 := 82
## World 2: Lily Pond (Pinky bunnies, Quackers boss). Same legend as LEVEL; `b` spawns Pinky here.
const LEVEL_W2 := [
	"................................................................................................",
	"................................................................................................",
	".....................................................................c..........................",
	"........................r............................b..............===.........................",
	".......................====.........................===.........................................",
	"........................................###.....................................................",
	"..P..ft.r...b...c.......t.r...b....B...f###.....t.b....r..b.f......c....b...t.r.....o.c.o..T..J.",
	"####################..#######################..################..###############################",
	"####################..#######################..################..###############################",
]

const INPUT_KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"jump": [KEY_Z, KEY_SPACE, KEY_UP, KEY_W, KEY_K],
	"attack": [KEY_X, KEY_J],
	"swap": [KEY_C, KEY_SHIFT, KEY_L],
	"toggle_sound": [KEY_M],
	"shop": [KEY_P, KEY_ENTER],
	"pause": [KEY_ESCAPE, KEY_TAB],
}

## Survives scene reloads: once you reach Big Teddy, dying restarts at the start of the boss fight.
static var boss_checkpoint := false
## The Tigey + Ellie intro voices play once per visit, not after every death.
static var intro_played := false
## 1 = Rainforest (Big Teddy), 2 = Lily Pond (Quackers). Survives reloads.
static var world := 1

var level_rows: Array = LEVEL
var _tiles_tex: Texture2D = TILES_TEX
var _hills_tex: Texture2D = HILLS_TEX
var _canopy_tex: Texture2D = CANOPY_TEX
var _bubbles: Array = []   # [sprite, velocity] - Quackers' bubble shots
var _swamp_music := false

var hero: CharacterBody2D
var bunnies: Array = []
var rocks: Array = []
var crates: Array = []
var boss: CharacterBody2D = null
var bones := 0
var level_w := 0
var view_h := 144
var test_invuln := false
var jessica_free := false

var _cells := {}
var _tiles: Array = []
var _camera: Camera2D
var _world_draw: Node2D
var _bg_far: Node2D
var _bg_clouds: Node2D
var _follower: Sprite2D
var _follower_pos := Vector2.ZERO
var _follower_anim := 0.0
var _hud: Node2D
var _panel: Node2D
var _buttons: Array = []
var _time := 0.0
var _banner := ""
var _banner_sub := ""
var _banner_t := 0.0
var _won := false
var _arena_locked := false
var _arena_left := 0.0
var _shake := 0.0
var _cage_pos := Vector2.ZERO
var _cage: Sprite2D
var _jessica: Sprite2D
var _jessica_t := 0.0
var _last_window := Vector2i.ZERO
var _music: AudioStreamPlayer
var _voices: Array = []
var _next_voice := 0
var sound_on := true
var build_id := ""
var upgrades := {}          # id -> true; saved with bones in SETTINGS_PATH
var overlay: Node2D
var _web_visibility_cb = null
var _voice: AudioStreamPlayer
var _music_extra_db := 0.0
var _intro_pending := false
var _intro_armed := false        # a first input has happened (web: audio may still be waking up)
var _intro_wait := 0.0
var _song_started := false
var _toggle_cooldown := 0.0
var _build_label_t := 0.0


func _ready() -> void:
	randomize()
	if "--world2" in OS.get_cmdline_user_args():
		world = 2
		if "--boss" in OS.get_cmdline_user_args():
			boss_checkpoint = true
	if world == 2:
		level_rows = LEVEL_W2
		_tiles_tex = TILES_W2_TEX
		_hills_tex = HILLS_W2_TEX
		_canopy_tex = CANOPY_W2_TEX
	RenderingServer.set_default_clear_color(Color8(196, 228, 236) if world == 2 else Color8(176, 224, 200))
	_setup_input()
	_build_background()
	_parse_level()
	_build_hud()
	_build_touch_controls()
	_build_audio()
	if OS.has_feature("web"):
		build_id = str(JavaScriptBridge.eval("window.TIGEY_BUILD || ''", true))
		_web_visibility_cb = JavaScriptBridge.create_callback(_on_web_visibility)
		JavaScriptBridge.get_interface("window").tigeyOnVisibility = _web_visibility_cb
	if boss_checkpoint:
		_start_at_boss()
	else:
		play_music(MUSIC_W2_POND if world == 2 else MUSIC_LEVEL, true, 3.0)
	get_tree().root.size_changed.connect(_apply_layout)
	_apply_layout()
	var touch := DisplayServer.is_touchscreen_available() or _force_touch()
	if not boss_checkpoint and not intro_played:
		intro_played = true
		_intro_pending = true
		if not OS.has_feature("web"):
			get_tree().create_timer(0.8).timeout.connect(_start_intro)   # web waits for the first tap (audio unlock)
	if not boss_checkpoint and world == 2:
		_show_banner("WORLD 2: LILY POND", "FROGGY AND DINO JOIN!", 4.0)
		play_sfx("world_enter")
	elif not boss_checkpoint:
		_show_banner("TIGEY'S ADVENTURE", "TAP BONES FOR SHOP" if touch else "Z JUMP X ATTACK C SWAP ESC MENU", 4.0)
	if build_id != "" and not _panel.visible:
		_build_label_t = 5.0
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
		var pad_buttons := {
			"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT],
			"jump": [JOY_BUTTON_A], "attack": [JOY_BUTTON_X, JOY_BUTTON_B],
			"swap": [JOY_BUTTON_Y, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_BACK],
			"pause": [JOY_BUTTON_START],
		}
		for idx in pad_buttons.get(action, []):
			var b := InputEventJoypadButton.new()
			b.button_index = idx
			InputMap.action_add_event(action, b)
		if action == "move_left" or action == "move_right":
			var m := InputEventJoypadMotion.new()
			m.axis = JOY_AXIS_LEFT_X
			m.axis_value = -1.0 if action == "move_left" else 1.0
			InputMap.action_add_event(action, m)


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
	for row in level_rows:
		level_w = maxi(level_w, row.length())
	_arena_left = (ARENA_COL_W2 if world == 2 else ARENA_COL) * TILE
	for y in level_rows.size():
		var row: String = level_rows[y]
		for x in level_w:
			var c := row[x] if x < row.length() else "."
			var cell := Vector2i(x, y)
			var foot := Vector2(x * TILE + TILE / 2.0, (y + 1) * TILE)
			var foot2x2 := Vector2(x * TILE + TILE, (y + 1) * TILE)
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
					_spawn_rock(foot2x2, true)
				"c":
					_spawn_crate(foot)
				"o":
					_spawn_throwable(foot, "barrel")
				"T":
					_spawn_boss(foot)
				"J":
					_cage_pos = foot2x2
				"f":
					_tiles.append([cell, T_FLOWER])
				"t":
					_tiles.append([cell, T_TUFT])
				_:
					push_error("LEVEL: unknown character '%s' at column %d row %d" % [c, x, y])

	for cell in _cells:
		var t := T_BLOCK
		if _cells[cell] == "#":
			t = T_DIRT if _cells.get(Vector2i(cell.x, cell.y - 1), "") == "#" else T_GRASS
		_tiles.append([cell, t])

	for y in level_rows.size():
		var x := 0
		while x < level_w:
			if _cells.has(Vector2i(x, y)):
				var x0 := x
				while x < level_w and _cells.has(Vector2i(x, y)):
					x += 1
				_add_wall(Rect2(x0 * TILE, y * TILE, (x - x0) * TILE, TILE))
			else:
				x += 1
	_add_wall(Rect2(-TILE, -VIEW.y, TILE, VIEW.y * 3))
	_add_wall(Rect2(level_w * TILE, -VIEW.y, TILE, VIEW.y * 3))

	_world_draw = Node2D.new()
	_world_draw.draw.connect(_draw_tiles)
	add_child(_world_draw)

	_jessica = Sprite2D.new()
	_jessica.texture = JESSICA_TEX
	_jessica.hframes = JESSICA_FRAME_COUNT
	_jessica.position = _cage_pos + Vector2(0, -12)
	_jessica.flip_h = true
	_jessica.z_index = 1
	add_child(_jessica)
	_cage = Sprite2D.new()
	_cage.texture = CAGE_TEX
	_cage.position = _cage_pos + Vector2(0, -16)
	_cage.z_index = 2
	add_child(_cage)

	_follower = Sprite2D.new()
	_follower.hframes = HeroScript.FRAME_COUNT
	_follower.z_index = 2
	add_child(_follower)

	hero = HeroScript.new()
	hero.main = self
	hero.position = start
	hero.z_index = 3
	add_child(hero)
	if world == 2:
		hero.join("froggy")
		hero.join("dino")
		hero.make_leader("froggy")
	hero.refresh_upgrades()
	_follower_pos = start + Vector2(-16, 0)

	_camera = Camera2D.new()
	add_child(_camera)
	_camera.make_current()
	_update_camera()


func _add_wall(r: Rect2) -> StaticBody2D:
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
	return body


func _spawn_bunny(pos: Vector2) -> void:
	var b: CharacterBody2D = BunnyScript.new()
	b.main = self
	b.pinky = world == 2
	b.position = pos
	b.z_index = 2
	bunnies.append(b)
	add_child(b)


func _spawn_rock(pos: Vector2, boulder: bool) -> void:
	var r: StaticBody2D = RockScript.new()
	r.main = self
	r.setup(boulder, randi_range(0, 3))
	r.position = pos
	r.z_index = 1
	rocks.append(r)
	add_child(r)


func _spawn_crate(pos: Vector2) -> void:
	_spawn_throwable(pos, "crate")


## Crates and barrels both live in `crates` (anything you can pick up and throw).
func _spawn_throwable(pos: Vector2, kind: String, state := "idle") -> Node2D:
	var c: Node2D = PickupScript.new()
	c.kind = kind
	c.main = self
	c.position = pos
	c.state = state
	crates.append(c)
	add_child(c)
	return c


func _spawn_boss(pos: Vector2) -> void:
	boss = BearScript.new()
	boss.main = self
	boss.duck = world == 2
	boss.position = pos
	boss.z_index = 2
	add_child(boss)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_hud = Node2D.new()
	_hud.draw.connect(_draw_hud)
	layer.add_child(_hud)
	var panel_layer := CanvasLayer.new()
	panel_layer.layer = 6
	add_child(panel_layer)
	_panel = Node2D.new()
	_panel.draw.connect(_draw_panel)
	panel_layer.add_child(_panel)
	var overlay_layer := CanvasLayer.new()
	overlay_layer.layer = 8
	overlay_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay_layer)
	overlay = OverlayScript.new()
	overlay.main = self
	overlay_layer.add_child(overlay)


func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 7
	layer.process_mode = Node.PROCESS_MODE_ALWAYS   # buttons keep working inside the shop
	add_child(layer)
	for i in BUTTON_ACTIONS.size():
		var tex := AtlasTexture.new()
		tex.atlas = BUTTONS_TEX
		tex.region = Rect2(i * 24, 0, 24, 24)
		var btn := TouchScreenButton.new()
		btn.texture_normal = tex
		btn.action = BUTTON_ACTIONS[i]
		btn.passby_press = i < 2
		btn.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS if _force_touch() else TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		layer.add_child(btn)
		_buttons.append(btn)


## "--touch" on the command line shows the on-screen buttons on a desktop (for testing the phone layout).
func _force_touch() -> bool:
	return "--touch" in OS.get_cmdline_user_args()


## Portrait phone: the game fills the screen width and a Game Boy style control panel sits below it.
## Landscape / desktop: classic 160x144, buttons drawn over the game on touch screens.
func _apply_layout() -> void:
	var win := DisplayServer.window_get_size()
	if win == _last_window or win.x <= 0 or win.y <= 0:
		return
	_last_window = win
	var portrait := win.y > win.x * 1.15
	var w := get_tree().root
	if portrait:
		view_h = clampi(int(round(VIEW.x * win.y / win.x)), 200, 420)
		w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	else:
		view_h = int(VIEW.y)
		w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	w.content_scale_size = Vector2i(int(VIEW.x), view_h)

	var spots: Array
	var scale := 1.0
	if portrait:
		var top := VIEW.y
		var hp := float(view_h) - top
		scale = 1.5
		spots = [Vector2(6, top + hp * 0.30), Vector2(44, top + hp * 0.30),
			Vector2(120, top + hp * 0.18), Vector2(84, top + hp * 0.36), Vector2(68, top + hp * 0.66)]
	else:
		spots = [Vector2(2, 118), Vector2(28, 118), Vector2(134, 118), Vector2(108, 118), Vector2(134, 92)]
	for i in _buttons.size():
		var b: TouchScreenButton = _buttons[i]
		b.position = spots[i]
		b.scale = Vector2.ONE * (1.0 if i == 4 and portrait else scale)
	_panel.visible = portrait
	_panel.queue_redraw()
	_update_camera()


# ------------------------------------------------------------------ queries used by actors

func is_solid_at(p: Vector2) -> bool:
	if _cells.has(Vector2i(floori(p.x / TILE), floori(p.y / TILE))):
		return true
	for r in rocks:
		if is_instance_valid(r) and not r.breaking and r.body_rect().has_point(p):
			return true
	return false


func is_safe_ground(foot: Vector2) -> bool:
	return is_solid_at(foot + Vector2(-5, 2)) and is_solid_at(foot + Vector2(5, 2))


## A small rock Ellie can lift with her trunk (boulders are too heavy).
func rock_touching(r: Rect2) -> Node:
	for rk in rocks:
		if is_instance_valid(rk) and not rk.boulder and not rk.breaking and r.grow(3).intersects(rk.body_rect()):
			return rk
	return null


## Turns a small rock into a carried throwable (keeps its hidden bones).
func lift_rock(rk: Node) -> Node2D:
	rocks.erase(rk)
	var c := _spawn_throwable(rk.position, "rock")
	c.bones = rk.bones
	rk.queue_free()
	play_sfx("pick_up")
	return c


func crate_touching(r: Rect2) -> Node:
	for c in crates:
		if is_instance_valid(c) and c.is_throwable_ready() and r.grow(2).intersects(c.body_rect()):
			return c
	return null


func _hit_enemies(rect: Rect2, dir: int, dmg := 1) -> bool:
	var landed := false
	for b in bunnies.duplicate():
		if is_instance_valid(b) and b.alive and rect.intersects(b.body_rect()):
			if b.hit(dir, dmg):
				landed = true
				spawn_fx("spark", rect.intersection(b.body_rect()).get_center())
				play_sfx("hit")
	if boss and is_instance_valid(boss) and rect.intersects(boss.body_rect()):
		if boss.hit(dir, dmg):
			landed = true
			spawn_fx("spark", rect.intersection(boss.body_rect()).get_center())
	return landed


## Tigey's punch. Flame Punch doubles the damage (and smashes boulders faster).
func resolve_punch(rect: Rect2, dir: int) -> bool:
	var dmg := 2 if has_upgrade("flame") else 1
	if has_upgrade("flame"):
		spawn_fx("flame", rect.get_center())
	var landed := _hit_enemies(rect, dir, dmg)
	for r in rocks.duplicate():
		if is_instance_valid(r) and not r.breaking and rect.intersects(r.body_rect()):
			if r.hit(dir, dmg):
				landed = true
				spawn_fx("spark", rect.intersection(r.body_rect()).get_center())
	return landed


## Water: hurts enemies, splashes harmlessly on rocks.
func resolve_water(rect: Rect2, dir: int, dmg := 1) -> bool:
	if _hit_enemies(rect, dir, dmg):
		return true
	for r in rocks:
		if is_instance_valid(r) and not r.breaking and rect.intersects(r.body_rect()):
			return true
	return false


## A thrown crate smashes into enemies and rocks.
func crate_hits(rect: Rect2, dir: int) -> bool:
	var landed := _hit_enemies(rect, dir)
	for r in rocks.duplicate():
		if is_instance_valid(r) and not r.breaking and rect.intersects(r.body_rect()):
			r.hit(dir)
			landed = true
	return landed


# ------------------------------------------------------------------ events

func _build_audio() -> void:
	_load_progress()
	AudioServer.set_bus_mute(0, not sound_on)
	_music = AudioStreamPlayer.new()
	_music.process_mode = Node.PROCESS_MODE_ALWAYS   # keeps playing in the shop (leaving the app suspends all audio in ios_audio.js)
	add_child(_music)
	_voice = AudioStreamPlayer.new()
	_voice.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_voice)
	for i in SFX_VOICES:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_voices.append(p)


func _load_progress() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err == ERR_FILE_NOT_FOUND:
		return
	if err != OK:
		push_error("Could not read %s (error %d) - starting with defaults" % [SETTINGS_PATH, err])
		return
	sound_on = cfg.get_value("audio", "sound_on", true)
	bones = int(cfg.get_value("progress", "bones", 0))
	for id in UPGRADE_IDS:
		if cfg.get_value("upgrades", id, false):
			upgrades[id] = true


## Bones and shop upgrades are kept between deaths and visits (saved in the browser / user folder).
func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "sound_on", sound_on)
	cfg.set_value("progress", "bones", bones)
	for id in UPGRADE_IDS:
		cfg.set_value("upgrades", id, upgrades.has(id))
	var err := cfg.save(SETTINGS_PATH)
	if err != OK:
		push_error("Could not save %s (error %d)" % [SETTINGS_PATH, err])


## Dying (or restarting) wipes this run: bones and shop upgrades go back to zero.
func wipe_run() -> void:
	bones = 0
	upgrades.clear()
	hero.refresh_upgrades()
	save_progress()
	_hud.queue_redraw()


## Pause menu RESTART: back to the very start of the level, fresh run.
func restart_level() -> void:
	boss_checkpoint = false
	wipe_run()
	get_tree().paused = false
	get_tree().reload_current_scene()


func open_pause_menu() -> void:
	if overlay.is_open() or hero.dead or _won:
		return
	overlay.open("pause")


func reset_progress() -> void:
	bones = 0
	upgrades.clear()
	hero.refresh_upgrades()
	save_progress()
	_hud.queue_redraw()


func has_upgrade(id: String) -> bool:
	return upgrades.has(id)


## Called by the shop. Returns "ok", "owned" or "poor".
func shop_buy(id: String, cost: int) -> String:
	if not id in UPGRADE_IDS:
		push_error("shop_buy: unknown upgrade '%s'" % id)
		return "unknown"
	if upgrades.has(id):
		return "owned"
	if bones < cost:
		return "poor"
	bones -= cost
	upgrades[id] = true
	hero.refresh_upgrades()
	save_progress()
	play_sfx("buddy_join")
	_hud.queue_redraw()
	return "ok"


func open_shop() -> void:
	if overlay.is_open() or hero.dead or _won:
		return
	play_sfx("pick_up")
	overlay.open("shop")


func on_overlay_closed() -> void:
	_hud.queue_redraw()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.tigeyUnlockAudio && window.tigeyUnlockAudio()", true)


## Leaving the web app (home button, app switch, lock screen) freezes the game and its sound.
func _on_web_visibility(args: Array) -> void:
	var visible_now: bool = bool(args[0]) if args.size() > 0 else true
	if not visible_now and not overlay.is_open():
		overlay.open("pause")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not OS.has_feature("web") and overlay and not overlay.is_open():
		overlay.open("pause")


## Speaker icon (tap/click) or M key. Also nudges the browser's audio awake (see web/ios_audio.js).
func toggle_sound() -> void:
	if _toggle_cooldown > 0.0:
		return
	_toggle_cooldown = 0.3
	sound_on = not sound_on
	AudioServer.set_bus_mute(0, not sound_on)
	save_progress()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.tigeyUnlockAudio && window.tigeyUnlockAudio()", true)
	_hud.queue_redraw()


func _input(event: InputEvent) -> void:
	if _intro_pending and (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton) and event.is_pressed():
		_intro_armed = true
	if event.is_action_pressed("toggle_sound"):
		toggle_sound()
		return
	if event.is_action_pressed("shop"):
		open_shop()
		return
	if event.is_action_pressed("pause"):
		open_pause_menu()
		return
	var pressed_at = null
	if event is InputEventScreenTouch and event.pressed:
		pressed_at = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed_at = event.position
	if pressed_at != null and overlay.is_open():
		return
	if pressed_at != null and PAUSE_RECT.has_point(pressed_at):
		open_pause_menu()
		get_viewport().set_input_as_handled()
	elif pressed_at != null and SPEAKER_RECT.has_point(pressed_at):
		toggle_sound()
		get_viewport().set_input_as_handled()
	elif pressed_at != null and SHOP_RECT.has_point(pressed_at):
		open_shop()
		get_viewport().set_input_as_handled()


func play_sfx(sfx_name: String) -> void:
	if sfx_name == "win":
		play_music(MUSIC_VICTORY, false)
		return
	if not SFX.has(sfx_name):
		push_error("play_sfx: no sound called '%s' in main.gd SFX" % sfx_name)
		return
	var p: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	p.stream = SFX[sfx_name]
	p.play()


func play_music(stream: AudioStreamOggVorbis, loop: bool, extra_db := 0.0) -> void:
	stream.loop = loop
	_music_extra_db = extra_db
	_music.stream = stream
	_music.volume_db = MUSIC_DB + extra_db
	_music.play()


## Plays a character voice with the music ducked underneath. Returns the clip length in seconds.
func play_voice(voice_name: String, duck := true) -> float:
	if not VOICES.has(voice_name):
		push_error("play_voice: no voice called '%s' in main.gd VOICES" % voice_name)
		return 0.0
	var stream: AudioStream = VOICES[voice_name]
	_voice.stream = stream
	_voice.play()
	var length := stream.get_length()
	if duck and _music.playing:
		var t := create_tween()
		t.tween_property(_music, "volume_db", MUSIC_DB + _music_extra_db + DUCK_DB, 0.15)
		t.tween_interval(maxf(length - 0.15, 0.0))
		t.tween_property(_music, "volume_db", MUSIC_DB + _music_extra_db, 0.4)
	return length


## Game start: Tigey introduces himself, then Ellie.
func _start_intro() -> void:
	if not _intro_pending:
		return
	_intro_pending = false
	print("[voice] intro start")
	var t1 := play_voice("tigey_intro")
	_show_banner("TIGEY", "", t1)
	get_tree().create_timer(t1 + 0.25).timeout.connect(func():
		var t2 := play_voice("ellie_intro")
		_show_banner("ELLIE", "", t2))


func stop_music(fade := 0.6) -> void:
	var t := create_tween()
	t.tween_property(_music, "volume_db", -60.0, fade)
	t.tween_callback(_music.stop)


func spawn_fx(kind: String, pos: Vector2) -> Node2D:
	var f: Node2D = FxScript.new()
	f.kind = kind
	f.position = pos
	add_child(f)
	return f


func spawn_water(pos: Vector2, dir: int) -> void:
	var w: Node2D = PickupScript.new()
	w.kind = "zap" if has_upgrade("zap") else "water"
	w.main = self
	w.dir = dir
	w.position = pos
	add_child(w)


func _spawn_debris(kind: String, pos: Vector2, dir: int, n: int) -> void:
	for i in n:
		var f := spawn_fx(kind, pos)
		f.velocity = Vector2((30.0 + i * 20.0) * dir * (1 if i % 2 == 0 else -0.6) + randf_range(-10, 10),
			-90.0 - randf_range(0, 80))


func on_rock_broken(r: Node, dir: int) -> void:
	rocks.erase(r)
	_shatter_rock(r.body_rect().get_center(), dir, 6 if r.boulder else 4, r.bones)


func _shatter_rock(center: Vector2, dir: int, pieces: int, bone_count: int) -> void:
	play_sfx("rock_break")
	_spawn_debris("debris", center, dir, pieces)
	for i in bone_count:
		var b: Node2D = PickupScript.new()
		b.kind = "bone"
		b.main = self
		b.position = center
		b.velocity = Vector2((i - (bone_count - 1) / 2.0) * 35.0 + dir * 15.0, -170.0 - i * 15.0)
		add_child(b)


func on_bone_collected(_b: Node) -> void:
	bones += 1
	save_progress()
	spawn_fx("spark", _b.position + Vector2(0, -5))
	play_sfx("bone")
	_hud.queue_redraw()


func on_crate_smashed(c: Node) -> void:
	crates.erase(c)
	if c.kind == "rock":
		_shatter_rock(c.position + Vector2(0, -6), 1 if c.velocity.x >= 0.0 else -1, 4, c.bones)
		return
	_spawn_debris("wood", c.position + Vector2(0, -8), 1, 4)
	spawn_fx("poof", c.position + Vector2(0, -8))
	play_sfx("crate_break")
	if c.kind == "crate" and hero.party.size() < _team().size() and not hero.dead:
		var missing := ""
		for m in _team():
			if not hero.party.has(m):
				missing = m
				break
		hero.join(missing)
		_follower_pos = c.position
		play_sfx("buddy_join")


func on_buddy_lost(who: String, pos: Vector2, dir: int) -> void:
	var f := spawn_fx("fly", pos)
	f.tex = HeroScript.TEXTURES[who]
	f.hframes = HeroScript.FRAME_COUNT
	f.frame = HeroScript.F_HURT
	f.flip = dir > 0
	f.velocity = Vector2(dir * 70.0, -220.0)
	f.z_index = 6
	_shake = 0.15


func on_swapped() -> void:
	spawn_fx("poof", hero.position + Vector2(0, -12))
	var p := hero.position
	hero.position = Vector2(_follower_pos.x, p.y) if absf(_follower_pos.x - p.x) < 24.0 else p
	_follower_pos = p
	play_sfx("swap")


func on_bunny_defeated(b: Node) -> void:
	bunnies.erase(b)
	spawn_fx("poof", b.position + Vector2(0, -8))
	play_sfx("defeat")


func on_boss_landed(pos: Vector2) -> void:
	_shake = 0.3
	spawn_fx("poof", pos + Vector2(-14, -4))
	spawn_fx("poof", pos + Vector2(14, -4))
	play_sfx("boss_land")
	_drop_barrel_if_needed()


## Big Teddy's stomps shake a barrel loose from above whenever fewer than 2 throwables are lying in the arena.
func _drop_barrel_if_needed() -> void:
	var ready := 0
	for c in crates:
		if is_instance_valid(c) and c.state in ["idle", "drop_in", "carried"] and c.position.x >= _arena_left:
			ready += 1
	if ready >= 2:
		return
	var x := 0.0
	for _i in 10:
		x = randf_range(_arena_left + 24.0, _cage_pos.x - 32.0)
		if absf(x - hero.position.x) > 28.0:
			break
	_spawn_throwable(Vector2(roundf(x), -16.0), "barrel", "drop_in")


func on_boss_defeated() -> void:
	play_sfx("boss_defeat")
	stop_music(1.0)
	_show_banner("QUACKERS IS DOWN!" if world == 2 else "BIG TEDDY IS DOWN!", "", 1.8)
	get_tree().create_timer(1.6).timeout.connect(_finish_boss)


func _finish_boss() -> void:
	if is_instance_valid(boss):
		spawn_fx("poof", boss.position + Vector2(-8, -20))
		spawn_fx("poof", boss.position + Vector2(8, -12))
		boss.queue_free()
	boss = null
	get_tree().create_timer(0.5).timeout.connect(_free_jessica)


func _free_jessica() -> void:
	jessica_free = true
	boss_checkpoint = false
	_cage.visible = false
	spawn_fx("poof", _cage_pos + Vector2(0, -16))
	_spawn_debris("debris", _cage_pos + Vector2(0, -16), -1, 5)
	_won = true
	hero.controls_locked = true
	_show_banner("JESSICA IS SAVED!", "", 99.0)
	play_sfx("win")
	hero.make_leader("tigey")     # Tigey sings to Jessica when she reaches him
	get_tree().create_timer(15.0).timeout.connect(func():
		if not _song_started:
			_sing_to_jessica())


func _sing_to_jessica() -> void:
	if _song_started:
		return
	_song_started = true
	stop_music(0.4)
	var song := play_voice("oh_jessica", false)
	_show_banner("OH JESSICA!", "WORLD %d CLEAR!" % world, 99.0)
	get_tree().create_timer(song + 2.5).timeout.connect(_after_song)


## The party for this world (World 2 adds Froggy + Dino).
func _team() -> Array:
	return HeroScript.ALL_MEMBERS if world == 2 else ["tigey", "ellie"]


## After the "Oh Jessica" song: World 1 leads into World 2; World 2 plays the clear tune, then back to World 1.
func _after_song() -> void:
	if world == 1:
		go_to_world(2)
		return
	play_music(MUSIC_WORLD_CLEAR, true, 1.0)
	_show_banner("YOU BEAT WORLD 2!", "MORE WORLDS SOON", 99.0)
	get_tree().create_timer(9.0).timeout.connect(func(): go_to_world(1))


func go_to_world(n: int) -> void:
	world = n
	boss_checkpoint = false
	get_tree().paused = false
	get_tree().reload_current_scene()


func spawn_bubble(pos: Vector2, dir: int, vy: float) -> void:
	var s := Sprite2D.new()
	s.texture = BUBBLE_TEX
	s.position = pos
	s.z_index = 4
	add_child(s)
	_bubbles.append([s, Vector2(dir * 70.0, vy)])
	play_sfx("bubble")


func _update_bubbles(delta: float, pr: Rect2) -> void:
	for i in range(_bubbles.size() - 1, -1, -1):
		var s: Sprite2D = _bubbles[i][0]
		var v: Vector2 = _bubbles[i][1]
		v.y = minf(v.y + 120.0 * delta, 60.0)
		_bubbles[i][1] = v
		s.position += v * delta
		var gone := s.position.y > VIEW.y + 16.0 or is_solid_at(s.position) or absf(s.position.x - hero.position.x) > 200.0
		if not gone and pr.intersects(Rect2(s.position - Vector2(4, 4), Vector2(8, 8))):
			hero.take_hit(s.position.x)
			gone = true
		if gone:
			spawn_fx("splash", s.position)
			s.queue_free()
			_bubbles.remove_at(i)


func on_player_fell() -> void:
	hero.fell_in_pit()


func on_player_died() -> void:
	hero.controls_locked = true
	wipe_run()
	stop_music(0.3)
	play_sfx("died")
	_show_banner("OUCH!", "TRY AGAIN", 2.0)
	get_tree().create_timer(1.6).timeout.connect(func(): get_tree().reload_current_scene())


func _show_banner(title: String, sub: String, secs: float) -> void:
	_banner = title
	_banner_sub = sub
	_banner_t = secs
	if _hud:
		_hud.queue_redraw()


# ------------------------------------------------------------------ loop

func _physics_process(_delta: float) -> void:
	if hero.dead or _won:
		return
	var pr: Rect2 = hero.body_rect()
	for b in bunnies:
		if is_instance_valid(b) and b.alive and b.hurt_t <= 0.0 and pr.intersects(b.body_rect()):
			hero.take_hit(b.position.x)
			break
	if boss and is_instance_valid(boss) and boss.alive and boss.active and pr.intersects(boss.body_rect().grow(-2)):
		hero.take_hit(boss.position.x)
	if not _arena_locked and hero.position.x > _arena_left + 24.0:
		_lock_arena()
	if world == 2 and not _swamp_music and not _arena_locked and hero.position.x > W2_SWAMP_COL * TILE:
		_swamp_music = true
		play_music(MUSIC_W2_SWAMP, true, 2.0)
		_show_banner("THE SWAMP", "", 1.5)
	_update_bubbles(_delta, pr)


func _lock_arena() -> void:
	_arena_locked = true
	boss_checkpoint = true
	_add_wall(Rect2(_arena_left - TILE, -VIEW.y, TILE, VIEW.y * 3))
	play_music(MUSIC_W2_BOSS if world == 2 else MUSIC_BOSS, true, 2.0)
	var talk := 2.0
	if world == 2:
		play_sfx("quack")
		_show_banner("QUACKERS!", "SAVE JESSICA AGAIN!", talk)
	else:
		talk = play_voice("big_beary")
		_show_banner("BIG TEDDY!", "SAVE JESSICA!", talk)
	get_tree().create_timer(maxf(talk, 1.5)).timeout.connect(func():
		if boss and is_instance_valid(boss):
			boss.activate())


## Restart from the boss checkpoint: both buddies, standing at the arena entrance.
func _start_at_boss() -> void:
	hero.position = Vector2(_arena_left + 40.0, (level_rows.size() - 2) * TILE)
	hero.last_safe = hero.position
	_follower_pos = hero.position + Vector2(-16, 0)
	_lock_arena()
	_update_camera()


## Starts the voice intro after the player's first input of any kind (screen, on-screen buttons, keys, pad),
## and on the web only once the browser's audio is actually running (iPhone unlocks it on touch release).
func _update_intro(delta: float) -> void:
	if not _intro_pending:
		return
	if not _intro_armed:
		for a in BUTTON_ACTIONS:
			if Input.is_action_pressed(a):
				_intro_armed = true
		if Input.is_anything_pressed():
			_intro_armed = true
		if not _intro_armed:
			return
	_intro_wait += delta
	if OS.has_feature("web") and _intro_wait < 4.0:
		var running = JavaScriptBridge.eval("(function(){var c=window.tigeyAudioContexts||[];return c.length>0&&c.every(function(x){return x.state==='running'});})()", true)
		if not running:
			return
	_start_intro()


func _process(delta: float) -> void:
	_time += delta
	_update_intro(delta)
	_toggle_cooldown = maxf(_toggle_cooldown - delta, 0.0)
	if _build_label_t > 0.0:
		_build_label_t -= delta
		if _build_label_t <= 0.0:
			_hud.queue_redraw()
	_update_camera()
	_update_follower(delta)
	_update_jessica(delta)
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_hud.queue_redraw()


func _update_camera() -> void:
	if hero == null:
		return
	var min_x := VIEW.x / 2.0 if not _arena_locked else _arena_left + VIEW.x / 2.0
	var cx := clampf(roundf(hero.position.x), min_x, level_w * TILE - VIEW.x / 2.0)
	var pos := Vector2(cx, view_h / 2.0)
	if _shake > 0.0:
		_shake -= get_process_delta_time()
		pos += Vector2(randi_range(-2, 2), randi_range(-1, 1))
	_camera.position = pos
	var left := cx - VIEW.x / 2.0
	_bg_far.position.x = roundf(left * 0.6)
	_bg_clouds.position.x = roundf(left * 0.8)


## DKC-style buddy: trails behind the leader, replaying his jumps a few frames late.
func _update_follower(delta: float) -> void:
	var who: String = hero.follower()
	_follower.visible = who != "" and not hero.dead
	if not _follower.visible:
		return
	_follower.texture = HeroScript.TEXTURES[who]
	var hist: Array = hero.history
	var delayed: Vector2 = hist[maxi(hist.size() - 10, 0)] if hist.size() > 0 else hero.position
	var target := Vector2(hero.position.x - hero.facing * 16.0, delayed.y)
	var before := _follower_pos
	if _follower_pos.distance_to(target) > 80.0:
		_follower_pos = target
	else:
		_follower_pos.x = move_toward(_follower_pos.x, target.x, 90.0 * delta)
		_follower_pos.y = move_toward(_follower_pos.y, target.y, 260.0 * delta)
	_follower.position = _follower_pos.round() + Vector2(0, -14)
	var moved := _follower_pos - before
	_follower_anim += delta
	var f: int
	if moved.y < -0.3:
		f = HeroScript.F_JUMP
	elif moved.y > 0.3:
		f = HeroScript.F_FALL
	elif absf(moved.x) > 0.2:
		f = HeroScript.F_WALK[int(_follower_anim * 10.0) % 4]
	else:
		f = HeroScript.F_IDLE[int(_follower_anim * 1.6) % 2]
	_follower.frame = f
	if absf(moved.x) > 0.2:
		_follower.flip_h = moved.x < 0.0
	else:
		_follower.flip_h = hero.facing < 0


func _update_jessica(delta: float) -> void:
	_jessica_t += delta
	if not jessica_free:
		_jessica.frame = J_SAD[int(_jessica_t * 2.0) % 2]
		return
	var dx: float = hero.position.x + 22.0 - _jessica.position.x
	if absf(dx) > 2.0:
		_jessica.position.x += signf(dx) * minf(absf(dx), 40.0 * delta)
		_jessica.flip_h = dx < 0.0
	elif not _song_started:
		_jessica.flip_h = true      # face Tigey
		hero.facing = 1
		_sing_to_jessica()
	_jessica.frame = J_HAPPY[int(_jessica_t * 5.0) % 2]
	_jessica.position.y = _cage_pos.y - 12.0 - (2.0 if _jessica.frame == J_HAPPY[1] else 0.0)


# ------------------------------------------------------------------ drawing

func _draw_hills() -> void:
	var x := -128
	while x < level_w * TILE + 128:
		_bg_far.draw_texture(_hills_tex, Vector2(x, 28))
		x += 128


func _draw_clouds() -> void:
	var x := -128
	while x < level_w * TILE + 128:
		_bg_clouds.draw_texture(_canopy_tex, Vector2(x, 0))
		x += 128


func _draw_tiles() -> void:
	for entry in _tiles:
		var cell: Vector2i = entry[0]
		var t: int = entry[1]
		_world_draw.draw_texture_rect_region(_tiles_tex, Rect2(cell * TILE, Vector2(TILE, TILE)),
			Rect2(t * TILE, 0, TILE, TILE))


func _draw_hud() -> void:
	_hud.draw_texture(BONE_TEX, Vector2(2, 1))
	PixelFont.draw_text(_hud, "X%d" % bones, Vector2(17, 4))
	_hud.draw_texture_rect_region(SPEAKER_TEX, Rect2(142, 2, 16, 14), Rect2(0 if sound_on else 16, 0, 16, 14))
	_hud.draw_texture(PAUSE_TEX, Vector2(122, 2))
	if _build_label_t > 0.0:
		PixelFont.draw_text(_hud, "BUILD " + build_id.to_upper(), Vector2(2, 137), Color(1, 1, 1, 0.8))
	if _banner_t > 0.0 and _banner != "":
		var w := maxi(PixelFont.width(_banner), PixelFont.width(_banner_sub)) + 12
		var h := 22 if _banner_sub != "" else 13
		_hud.draw_rect(Rect2(roundf(VIEW.x / 2.0 - w / 2.0), 26, w, h), Color(0.094, 0.063, 0.125, 0.75))
		PixelFont.draw_centered(_hud, _banner, VIEW.x / 2.0, 30, Color(0.973, 0.847, 0.251))
		if _banner_sub != "":
			PixelFont.draw_centered(_hud, _banner_sub, VIEW.x / 2.0, 39)


func _draw_panel() -> void:
	var top := VIEW.y
	var h := view_h - top
	_panel.draw_rect(Rect2(0, top, VIEW.x, h), Color(0.18, 0.16, 0.24))
	_panel.draw_rect(Rect2(0, top, VIEW.x, 2), Color(0.094, 0.063, 0.125))
	var dim := Color(0.62, 0.6, 0.72)
	if DisplayServer.is_touchscreen_available() or _force_touch():
		PixelFont.draw_centered(_panel, "SWAP", 80, top + h * 0.66 + 27, dim)
	else:
		PixelFont.draw_centered(_panel, "Z JUMP  X ATTACK  C SWAP  P SHOP", 80, top + h * 0.4, dim)
	PixelFont.draw_centered(_panel, "TIGEY'S ADVENTURE" + ("  BUILD " + build_id.to_upper() if build_id != "" else ""), 80, view_h - 10, dim)
