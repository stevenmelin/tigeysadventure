extends Node2D
## Tigey's Adventure - World 1 (1-1 through 1-4 with Finish Signs, 1-5 Big Teddy Boss).
## Features Title Screen, Character Select, World Map, persistent saves, SNES 4-layer parallax,
## dynamic weather/ambience, unique character SFX, and journal hazards (^, F, V).

const PixelFont := preload("res://scripts/pixel_font.gd")
const HeroScript := preload("res://scripts/player.gd")
const BunnyScript := preload("res://scripts/bunny.gd")
const RockScript := preload("res://scripts/rock.gd")
const BearScript := preload("res://scripts/bear.gd")
const PickupScript := preload("res://scripts/pickups.gd")
const FxScript := preload("res://scripts/fx.gd")
const OverlayScript := preload("res://scripts/overlay.gd")
const Woolly := preload("res://scripts/woolly.gd")
const WOOLLY_LEVEL := 7       # index of the knitted level in LEVEL_META
const TILES_TEX := preload("res://assets/tiles.png")
const HILLS_TEX := preload("res://assets/hills.png")
const CANOPY_TEX := preload("res://assets/canopy_top.png")
const TILES_W2_TEX := preload("res://assets/tiles_w2.png")
const HILLS_W2_TEX := preload("res://assets/hills_w2.png")
const CANOPY_W2_TEX := preload("res://assets/canopy_top_w2.png")
const BUBBLE_TEX := preload("res://assets/bubble.png")
const BONE_TEX := preload("res://assets/bone.png")
const BUTTONS_TEX := preload("res://assets/buttons.png")
const JESSICA_TEX := preload("res://assets/jessica.png")
const CAGE_TEX := preload("res://assets/cage.png")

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
	"rock_push": preload("res://audio/sfx/rock_push.ogg"),
}
# Unique retro pixel pitch signature per playable character (jump, punch/spit, hurt)
const CHAR_SFX_PITCH := {
	"tigey": 1.0,
	"tangle": 1.24,
	"dozey": 0.78,
	"ellie": 0.92,
	"pan": 1.14,
}
const BOSS_SFX_PITCH := {
	"boss_intro": 0.72,
	"boss_hit": 0.80,
	"boss_land": 0.65,
	"boss_defeat": 0.75,
}
const CHAR_SFX_KEYS := ["jump", "punch", "spit", "hurt"]

const MUSIC_LEVEL := preload("res://audio/music/level1_sunny_platforming.ogg")
const MUSIC_BOSS := preload("res://audio/music/boss_the_big_baddie.ogg")
const MUSIC_VICTORY := preload("res://audio/music/victory_retro.ogg")
const MUSIC_W2_POND := preload("res://audio/music/w2_lily_pond.ogg")
const MUSIC_W2_SWAMP := preload("res://audio/music/w2_swamp.ogg")
const MUSIC_W2_BOSS := preload("res://audio/music/w2_boss_kraken_attack.ogg")
const MUSIC_WORLD_CLEAR := preload("res://audio/music/world_select_play_time.ogg")
const MUSIC_DB := -7.0
const SPEAKER_TEX := preload("res://assets/speaker.png")
const SPEAKER_FRAME_COUNT := 2
const SPEAKER_RECT := Rect2(140, 1, 18, 16)
const PAUSE_TEX := preload("res://assets/pause.png")
const PAUSE_RECT := Rect2(120, 1, 19, 16)
const SETTINGS_PATH := "user://settings.cfg"
const SHOP_RECT := Rect2(0, 0, 38, 15)
const UPGRADE_IDS := ["zap", "flame", "shield"]
const SFX_VOICES := 8

const TILE := 16
const VIEW := Vector2(160, 144)

# Tile indices in assets/tiles.png - MUST match TILE_ORDER in tools/make_art.py
const TILE_COUNT := 9
const T_GRASS := 0
const T_DIRT := 1
const T_BLOCK := 2
const T_FLOWER := 3
const T_TUFT := 4
const T_SPIKES := 5
const T_FIREWALL := 6
const T_VINEWALL := 7
const T_SIGN := 8

const BUTTON_ACTIONS := ["move_left", "move_right", "jump", "attack", "swap"]
const JESSICA_FRAME_COUNT := 4
const J_SAD := [0, 1]
const J_HAPPY := [2, 3]

# World 1-1: Rainforest (Finish Sign S)
const LEVEL_1 := [
	"................................................................................................................................",
	"................................................................................................................................",
	"................................................................................................................................",
	".............................................................................................................................S..",
	".........................................................................................................................#######",
	".....................................................................................===.................................#######",
	"............................................................................................F.........................##.#######",
	"...................................................f........................................F.........................##.#######",
	".....................r...........................====.......................................F...r..................##.##.#######",
	"...................====.....f.b...................................................##################...=........##.##.##.#######",
	"...........................#######........................................................V............=........##.##.##.#######",
	"..P...ft.r.t.b.B.......crr.#######.tc.....B.f.r.b.....b..rt..................c..##........V...b......c.=.b...H..##.##.##.#######",
	"######################################..###################################################################..###################",
	"######################################..###################################################################..###################",
]

# World 1-2: Waterfall Climb (Vertical + Rain + Hazards + Finish Sign S)
const LEVEL_2 := [
	"................................................................................................................................",
	"................................................................................................................................",
	"................................................................................................................................",
	"..............................r..r..c........................................................................................S..",
	"............................===========..................................................................................#######",
	"..................b...r....................b...r.....................................===.................................#######",
	"...............=========................=========...........................................F.........................##.#######",
	"............................................................................................F.........................##.#######",
	"..........===...............===......................===....................................F...r..................##.##.#######",
	"..................................................................................##################...V........##.##.##.#######",
	".....................f.b..........V.........F.............................................V............V........##.##.##.#######",
	"..P...t.^.r.b.B....#######....c...V....r....F....b..rt.......................c..##........V...b......c.V.b...H..##.##.##.#######",
	"######################################..###################################################################..###################",
	"######################################..###################################################################..###################",
]

# World 1-3: Vine Canopy (Vertical + Jungle + Vine Walls + Spikes + Finish Sign S)
const LEVEL_3 := [
	"................................................................................................................................",
	"................................................................................................................................",
	"................................................................................................................................",
	".........................r.r.r.c.............................................................................................S..",
	".......................===========.......................................................................................#######",
	".............b....................................b..................................===.................................#######",
	"..........=======..............................=======......................................F.........................##.#######",
	".........................===..........===...................................................F.........................##.#######",
	"............................................................................................F...r..................##.##.#######",
	"......===..................................................===....................##################...F........##.##.##.#######",
	".................b...........V........V........b..........................................V............F........##.##.##.#######",
	"..P...^.r.^.B...###..c..r....V...^....V...B...###...rt.......................c..##........V...b......c.F.b...H..##.##.##.#######",
	"######################################..###################################################################..###################",
	"######################################..###################################################################..###################",
]

# World 1-4: Ember Ridge (Vertical + Snow + Fire Walls + Spikes + Finish Sign S)
const LEVEL_4 := [
	"................................................................................................................................",
	"................................................................................................................................",
	"................................................................................................................................",
	".......................r...r...c...r.........................................................................................S..",
	".....................=================...................................................................................#######",
	"...........b.............................................b...........................===.................................#######",
	"........=======.......................................=======...............................F.........................##.#######",
	".......................====...........====..................................................F.........................##.#######",
	"............................................................................................F...r..................##.##.#######",
	".....====.....................................................====................##################...V........##.##.##.#######",
	"...............b..........F.......V........F.........b....................................V............V........##.##.##.#######",
	"..P..^..r.B..###..c..r....F...^...V...^....F...B...###...rt..................c..##........V...b......c.V.b...H..##.##.##.#######",
	"######################################..###################################################################..###################",
	"######################################..###################################################################..###################",
]

# World 1-5: Big Teddy's Lair (Boss Level - also used by autotest.gd)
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

# World 2-1: Lily Pond (Pinky bunnies float down on their ears; spike reeds ^)
const LEVEL_W2_1 := [
	"................................................................................................................................",
	"................................................................................................................................",
	"................................................................................................................................",
	".............................................................................................................................S..",
	".........................................................................................................................#######",
	".....................................................................................===.................................#######",
	"............................................................................................F.........................##.#######",
	"...............................................................c............................F.........................##.#######",
	"......................r......................b................===...........................F...r..................##.##.#######",
	".....................====...................===...................................##################...F........##.##.##.#######",
	"............................###...........................................................V............F........##.##.##.#######",
	"..P..ft..r..b..c.......^..b.###..B..f.....^.....b...r..b.....t....b..r..^....c..##........V...b......c.F.b...H..##.##.##.#######",
	"##################..##################..##################..###############################################..###################",
	"##################..##################..##################..###############################################..###################",
]

# World 2-2: Quackers' Swamp (boss arena from ARENA_COL)
const LEVEL_W2_2 := [
	"................................................................................",
	"................................................................................",
	"................................................................................",
	".........................b......................................................",
	"........................===.....................................................",
	"................................................................................",
	"..P...t..r..b.......c.^.......B...b..f.......r..b...^...b...t.......o.c.o..T..J.",
	"################..######################..######################################",
	"################..######################..######################################",
]

const LEVEL_META := [
	{"name": "1-1 RAINFOREST", "weather": "jungle", "rows": LEVEL_1, "arena_col": -1},
	{"name": "1-2 WATERFALL CLIMB", "weather": "rain", "rows": LEVEL_2, "arena_col": -1},
	{"name": "1-3 VINE CANOPY", "weather": "jungle", "rows": LEVEL_3, "arena_col": -1},
	{"name": "1-4 EMBER RIDGE", "weather": "snow", "rows": LEVEL_4, "arena_col": -1},
	{"name": "1-5 BIG TEDDY LAIR", "weather": "jungle", "rows": LEVEL, "arena_col": ARENA_COL},
	{"name": "2-1 LILY POND", "weather": "pond", "rows": LEVEL_W2_1, "arena_col": -1},
	{"name": "2-2 QUACKERS SWAMP", "weather": "pond", "rows": LEVEL_W2_2, "arena_col": ARENA_COL},
	{"name": "KNITTED WORLD", "weather": "woolly", "rows": Woolly.Data.LEVEL, "arena_col": -1},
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

static var boss_checkpoint := false
static var selected_short := "tigey"
static var selected_long := "ellie"
static var title_shown := false
static var current_level := 0
static var cleared_levels := {}

var hero: CharacterBody2D
var bunnies: Array = []
var rocks: Array = []
var crates: Array = []
var boss: CharacterBody2D = null
var bones := 0
var level_w := 0
var level_h := 144
var view_h := 144
var test_invuln := false
var jessica_free := false
var weather := "jungle"
var woolly := false
var ui_dx := 0.0              # widescreen: how far the 160-px UI box sits from the left edge
var _ui_layers: Array = []
var _follower_puppet: RefCounted = null
var pond := false   # World 2 (Lily Pond theme, Pinky, Quackers)
var _bubbles: Array = []   # [sprite, velocity] - Quackers' bubble shots

var _cells := {}
var _tiles: Array = []
var _spikes: Array = []
var _fire_walls := {}
var _blocks := {}
var _vine_walls := {}
var _finish_sign_rect := Rect2()
var _has_finish_sign := false
var _has_boss_arena := false
var _camera: Camera2D
var _world_draw: Node2D
var _bg_sky: Node2D
var _bg_mountains: Node2D
var _bg_far: Node2D
var _bg_clouds: Node2D
var _weather_draw: Node2D
var _particles: Array = []
var _birds: Array = []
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
var _cage: Sprite2D = null
var _jessica: Sprite2D = null
var _jessica_t := 0.0
var _last_window := Vector2i.ZERO
var _music: AudioStreamPlayer
var _voices: Array = []
var _next_voice := 0
var sound_on := true
var build_id := ""
var upgrades := {}
var overlay: Node2D
var _web_visibility_cb = null
var _music_extra_db := 0.0
var _toggle_cooldown := 0.0
var _overlay_close_cooldown := 0.0
var _build_label_t := 0.0


func _ready() -> void:
	randomize()
	_setup_input()
	_build_audio()
	var is_autotest := "--autotest" in OS.get_cmdline_user_args()
	if is_autotest:
		current_level = 4
	for arg in OS.get_cmdline_user_args():   # dev: --level=6 jumps straight to a level
		if arg.begins_with("--level="):
			current_level = int(arg.substr(8))
			title_shown = true
		if arg == "--boss":
			boss_checkpoint = true
	var meta: Dictionary = LEVEL_META[clampi(current_level, 0, LEVEL_META.size() - 1)]
	weather = meta.weather
	pond = weather == "pond"
	woolly = weather == "woolly"
	if not woolly:
		Woolly.release()
	get_viewport().snap_2d_transforms_to_pixel = not woolly
	get_viewport().snap_2d_vertices_to_pixel = not woolly
	_build_background()
	_parse_level(meta.rows, meta.arena_col)
	_build_weather()
	_build_hud()
	_build_touch_controls()
	if OS.has_feature("web"):
		build_id = str(JavaScriptBridge.eval("window.TIGEY_BUILD || ''", true))
		_web_visibility_cb = JavaScriptBridge.create_callback(_on_web_visibility)
		JavaScriptBridge.get_interface("window").tigeyOnVisibility = _web_visibility_cb
	if boss_checkpoint and _has_boss_arena:
		_start_at_boss()
	else:
		play_music(MUSIC_WORLD_CLEAR if woolly else ((MUSIC_W2_SWAMP if _has_boss_arena else MUSIC_W2_POND) if pond else MUSIC_LEVEL), true, 1.0 if woolly else 3.0)
	get_tree().root.size_changed.connect(_apply_layout)
	_apply_layout()
	var touch := DisplayServer.is_touchscreen_available() or _force_touch()
	if not boss_checkpoint and not title_shown and not is_autotest:
		title_shown = true
		overlay.open("title")
		play_music(MUSIC_WORLD_CLEAR, true, 1.0)   # title theme: Play Time
	if not boss_checkpoint:
		_show_banner(meta.name, "TAP BONES FOR SHOP" if touch else "Z JUMP X ATTACK C SWAP ESC MENU", 4.0)
	if build_id != "" and not _panel.visible:
		_build_label_t = 5.0
	if "--bot" in OS.get_cmdline_user_args() or "--shots" in OS.get_cmdline_user_args():
		var bot: Node = load("res://scripts/shots.gd").new()
		bot.set("main", self)
		bot.set("shots", "--shots" in OS.get_cmdline_user_args())
		add_child(bot)
	if is_autotest:
		var t: Node = load("res://scripts/autotest.gd").new()
		t.set("main", self)
		add_child(t)


func is_level_unlocked(idx: int) -> bool:
	if idx == 0 or idx == 5:   # PLAYTEST: World 2 open without beating World 1
		return true
	return cleared_levels.has(idx - 1)


func new_game() -> void:
	cleared_levels.clear()
	upgrades.clear()
	bones = 0
	current_level = 0
	boss_checkpoint = false
	save_progress()


## The knitted level always stars the toys that have 3D models.
func _team() -> Array:
	return ["tigey", "froggy"] if woolly else [selected_short, selected_long]


func is_won() -> bool:
	return _won


func start_level(idx: int) -> void:
	current_level = clampi(idx, 0, LEVEL_META.size() - 1)
	boss_checkpoint = false
	save_progress()
	get_tree().paused = false
	get_tree().reload_current_scene()


func apply_character_selection(short_id: String, long_id: String) -> void:
	if not short_id in HeroScript.SHORT_RANGE:
		push_error("apply_character_selection: '%s' is not SHORT_RANGE" % short_id)
		return
	if not long_id in HeroScript.LONG_RANGE:
		push_error("apply_character_selection: '%s' is not LONG_RANGE" % long_id)
		return
	selected_short = short_id
	selected_long = long_id
	if hero and not woolly:
		hero.party = [selected_short, selected_long]
		hero._refresh_texture()
		hero.refresh_upgrades()
	save_progress()
	play_sfx("buddy_join")


func _setup_input() -> void:
	for action in INPUT_KEYS:
		if InputMap.has_action(action):
			continue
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
	_bg_sky = Node2D.new()
	_bg_sky.z_index = -12
	_bg_sky.draw.connect(_draw_sky)
	add_child(_bg_sky)
	_bg_mountains = Node2D.new()
	_bg_mountains.z_index = -11
	_bg_mountains.draw.connect(_draw_mountains)
	add_child(_bg_mountains)
	_bg_far = Node2D.new()
	_bg_far.z_index = -10
	_bg_far.draw.connect(_draw_hills)
	add_child(_bg_far)
	_bg_clouds = Node2D.new()
	_bg_clouds.z_index = -9
	_bg_clouds.draw.connect(_draw_clouds)
	add_child(_bg_clouds)
	for i in 3:
		_birds.append({"x": randf_range(0, 320), "y": randf_range(16, 46), "spd": randf_range(12, 22), "phase": randf() * TAU})


func _build_weather() -> void:
	_weather_draw = Node2D.new()
	_weather_draw.z_index = 4
	_weather_draw.draw.connect(_draw_weather)
	add_child(_weather_draw)
	var count := 28 if weather == "rain" else (24 if weather == "snow" else 14)
	for i in count:
		_particles.append({
			"x": randf_range(0, VIEW.x),
			"y": randf_range(0, VIEW.y),
			"vx": -18.0 if weather == "rain" else randf_range(-8.0, 8.0),
			"vy": randf_range(90.0, 130.0) if weather == "rain" else (randf_range(16.0, 28.0) if weather == "snow" else randf_range(10.0, 20.0)),
			"phase": randf() * TAU,
		})


func _parse_level(rows: Array, arena_col: int) -> void:
	var start := Vector2(40, (rows.size() - 2) * TILE)
	level_w = 0
	for row in rows:
		level_w = maxi(level_w, row.length())
	level_h = rows.size() * TILE
	_has_boss_arena = arena_col >= 0
	_arena_left = arena_col * TILE if _has_boss_arena else 99999.0
	for y in rows.size():
		var row: String = rows[y]
		for x in level_w:
			var c := row[x] if x < row.length() else "."
			var cell := Vector2i(x, y)
			var foot := Vector2(x * TILE + TILE / 2.0, (y + 1) * TILE)
			var foot2x2 := Vector2(x * TILE + TILE, (y + 1) * TILE)
			match c:
				".":
					pass
				"#":
					_cells[cell] = c
				"=":   # breakable block: bonk from below or hit with a thrown crate/barrel/rock
					_blocks[cell] = _add_wall(Rect2(x * TILE, y * TILE, TILE, TILE))
					_tiles.append([cell, T_BLOCK])
				"P":
					start = foot
				"*":   # floating bone (knitted level)
					var fb: Node2D = PickupScript.new()
					fb.kind = "bone"
					fb.main = self
					fb.floating = true
					fb.position = foot + Vector2(0, -3)
					add_child(fb)
				"b":
					_spawn_bunny(foot)
				"r":
					_spawn_rock(foot, false)
				"B":
					_spawn_rock(foot2x2, true)
				"H":   # heavy push-stone
					var hs := _spawn_rock(foot2x2, true)
					hs.pushable = true
					hs.bones = 0
					if woolly:
						Woolly.prop(hs._sprite, "stone")
						hs._sprite.position.y = -11.7
					else:
						hs.modulate = Color(0.55, 0.7, 1.0)
				"c":
					_spawn_crate(foot)
				"o":
					_spawn_throwable(foot, "barrel")
				"T":
					_spawn_boss(foot)
				"J":
					_cage_pos = foot2x2
				"S":
					_tiles.append([cell, T_SIGN])
					_finish_sign_rect = Rect2(x * TILE, y * TILE, TILE, TILE)
					_has_finish_sign = true
				"f":
					_tiles.append([cell, T_FLOWER])
				"t":
					_tiles.append([cell, T_TUFT])
				"^":
					_tiles.append([cell, T_SPIKES])
					_spikes.append(Rect2(x * TILE + 2, y * TILE + 8, 12, 8))
				"F":
					_fire_walls[cell] = _add_wall(Rect2(x * TILE, y * TILE, TILE, TILE))
					_tiles.append([cell, T_FIREWALL])
				"V":
					_vine_walls[cell] = _add_wall(Rect2(x * TILE, y * TILE, TILE, TILE))
					_tiles.append([cell, T_VINEWALL])
				_:
					push_error("LEVEL: unknown character '%s' at column %d row %d" % [c, x, y])

	for cell in _cells:
		var t := T_BLOCK
		if _cells[cell] == "#":
			t = T_DIRT if _cells.get(Vector2i(cell.x, cell.y - 1), "") == "#" else T_GRASS
		_tiles.append([cell, t])

	for y in rows.size():
		var x := 0
		while x < level_w:
			if _cells.has(Vector2i(x, y)):
				var x0 := x
				while x < level_w and _cells.has(Vector2i(x, y)):
					x += 1
				_add_wall(Rect2(x0 * TILE, y * TILE, (x - x0) * TILE, TILE))
			else:
				x += 1
	_add_wall(Rect2(-TILE, -VIEW.y, TILE, level_h + VIEW.y * 2))
	_add_wall(Rect2(level_w * TILE, -VIEW.y, TILE, level_h + VIEW.y * 2))

	_world_draw = Node2D.new()
	_world_draw.draw.connect(_draw_tiles)
	add_child(_world_draw)

	if _has_boss_arena:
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
	if woolly:
		_follower.hframes = 1
		_follower_puppet = Woolly.Puppet.new(_follower)

	hero = HeroScript.new()
	hero.main = self
	hero.party = _team()
	hero.position = start
	hero.z_index = 3
	add_child(hero)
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
	b.pinky = pond
	b.main = self
	b.position = pos
	b.z_index = 2
	bunnies.append(b)
	add_child(b)


func _spawn_rock(pos: Vector2, boulder: bool) -> StaticBody2D:
	var r: StaticBody2D = RockScript.new()
	r.main = self
	r.setup(boulder, randi_range(0, 3))
	r.position = pos
	r.z_index = 1
	rocks.append(r)
	add_child(r)
	return r


func _spawn_crate(pos: Vector2) -> void:
	_spawn_throwable(pos, "crate")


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
	boss.duck = pond
	boss.main = self
	boss.position = pos
	boss.z_index = 2
	add_child(boss)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_ui_layers.append(layer)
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
	_ui_layers.append(overlay_layer)
	overlay = OverlayScript.new()
	overlay.main = self
	overlay_layer.add_child(overlay)


func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 7
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	_ui_layers.append(layer)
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


func _force_touch() -> bool:
	return "--touch" in OS.get_cmdline_user_args()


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
		w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL if woolly else Window.CONTENT_SCALE_STRETCH_INTEGER
	ui_dx = 0.0
	if woolly and not portrait:   # fill the whole widescreen window
		ui_dx = float((clampi(int(VIEW.y * win.x / win.y), int(VIEW.x), 312) - int(VIEW.x)) / 2)
	for l in _ui_layers:
		l.offset.x = ui_dx
	w.content_scale_size = Vector2i(int(VIEW.x + ui_dx * 2.0), view_h)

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
		b.position = spots[i] + Vector2(-ui_dx if i < 2 else ui_dx, 0)
		b.scale = Vector2.ONE * (1.0 if i == 4 and portrait else scale)
	_panel.visible = portrait
	_panel.queue_redraw()
	_update_camera()


func is_solid_at(p: Vector2) -> bool:
	var cell := Vector2i(floori(p.x / TILE), floori(p.y / TILE))
	if _cells.has(cell) or _blocks.has(cell) or _fire_walls.has(cell) or _vine_walls.has(cell):
		return true
	for r in rocks:
		if is_instance_valid(r) and not r.breaking and r.body_rect().has_point(p):
			return true
	return false


func is_safe_ground(foot: Vector2) -> bool:
	return is_solid_at(foot + Vector2(-5, 2)) and is_solid_at(foot + Vector2(5, 2))


func rock_touching(r: Rect2) -> Node:
	for rk in rocks:
		if is_instance_valid(rk) and not rk.boulder and not rk.breaking and r.grow(3).intersects(rk.body_rect()):
			return rk
	return null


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


## Breaks a "=" block at a world position. Returns true if one broke.
func break_block_at(p: Vector2) -> bool:
	var cell := Vector2i(floori(p.x / TILE), floori(p.y / TILE))
	if not _blocks.has(cell):
		return false
	_clear_wall_tile(_blocks, cell, T_BLOCK, "poof")
	_spawn_debris("debris", Vector2(cell.x * TILE + 8, cell.y * TILE + 8), 1, 4)
	play_sfx("rock_break")
	_shake = 0.12
	return true


func _clear_wall_tile(dict: Dictionary, cell: Vector2i, tile_type: int, fx_kind: String) -> void:
	var body: StaticBody2D = dict[cell]
	dict.erase(cell)
	if is_instance_valid(body):
		body.queue_free()
	for i in range(_tiles.size() - 1, -1, -1):
		if _tiles[i][0] == cell and _tiles[i][1] == tile_type:
			_tiles.remove_at(i)
	spawn_fx(fx_kind, Vector2(cell.x * TILE + 8, cell.y * TILE + 8))
	_world_draw.queue_redraw()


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


func resolve_punch(rect: Rect2, dir: int) -> bool:
	var dmg := (2 if has_upgrade("flame") else 1) + int(hero.leader_stat("bonus_dmg", 0.0))
	if has_upgrade("flame"):
		spawn_fx("flame", rect.get_center())
	var landed := _hit_enemies(rect, dir, dmg)
	for r in rocks.duplicate():
		if is_instance_valid(r) and not r.breaking and rect.intersects(r.body_rect()):
			if r.hit(dir, dmg):
				landed = true
				spawn_fx("spark", rect.intersection(r.body_rect()).get_center())
	for cell in _vine_walls.keys():
		if rect.intersects(Rect2(cell * TILE, Vector2(TILE, TILE))):
			_clear_wall_tile(_vine_walls, cell, T_VINEWALL, "flame")
			play_sfx("rock_break")
			landed = true
	return landed


func resolve_water(rect: Rect2, dir: int, dmg := 1) -> bool:
	if _hit_enemies(rect, dir, dmg):
		return true
	for cell in _fire_walls.keys():
		if rect.intersects(Rect2(cell * TILE, Vector2(TILE, TILE))):
			_clear_wall_tile(_fire_walls, cell, T_FIREWALL, "splash")
			play_sfx("clink")
			return true
	for r in rocks:
		if is_instance_valid(r) and not r.breaking and rect.intersects(r.body_rect()):
			return true
	return false


func crate_hits(rect: Rect2, dir: int) -> bool:
	var landed := _hit_enemies(rect, dir)
	for r in rocks.duplicate():
		if is_instance_valid(r) and not r.breaking and rect.intersects(r.body_rect()):
			r.hit(dir)
			landed = true
	return landed


func _build_audio() -> void:
	_load_progress()
	AudioServer.set_bus_mute(0, not sound_on)
	_music = AudioStreamPlayer.new()
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music)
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
	selected_short = str(cfg.get_value("progress", "selected_short", "tigey"))
	selected_long = str(cfg.get_value("progress", "selected_long", "ellie"))
	if not selected_short in HeroScript.SHORT_RANGE:
		selected_short = "tigey"
	if not selected_long in HeroScript.LONG_RANGE:
		selected_long = "ellie"
	for i in LEVEL_META.size():
		if cfg.get_value("world1", "cleared_%d" % i, false):
			cleared_levels[i] = true
	for id in UPGRADE_IDS:
		if cfg.get_value("upgrades", id, false):
			upgrades[id] = true


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "sound_on", sound_on)
	cfg.set_value("progress", "bones", bones)
	cfg.set_value("progress", "selected_short", selected_short)
	cfg.set_value("progress", "selected_long", selected_long)
	for i in LEVEL_META.size():
		cfg.set_value("world1", "cleared_%d" % i, cleared_levels.has(i))
	for id in UPGRADE_IDS:
		cfg.set_value("upgrades", id, upgrades.has(id))
	var err := cfg.save(SETTINGS_PATH)
	if err != OK:
		push_error("Could not save %s (error %d)" % [SETTINGS_PATH, err])


func wipe_run() -> void:
	bones = 0
	upgrades.clear()
	hero.refresh_upgrades()
	save_progress()
	_hud.queue_redraw()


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
	_overlay_close_cooldown = 0.28
	_hud.queue_redraw()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.tigeyUnlockAudio && window.tigeyUnlockAudio()", true)


func _on_web_visibility(args: Array) -> void:
	var visible_now: bool = bool(args[0]) if args.size() > 0 else true
	if not visible_now and not overlay.is_open():
		overlay.open("pause")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not OS.has_feature("web") and overlay and not overlay.is_open():
		overlay.open("pause")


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
	if pressed_at != null and (overlay.is_open() or _overlay_close_cooldown > 0.0):
		return
	if pressed_at != null:
		pressed_at.x -= ui_dx * (2.0 if pressed_at.x > VIEW.x / 2.0 + ui_dx else 0.0)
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
	var pitch := 1.0
	if sfx_name in CHAR_SFX_KEYS and hero != null:
		pitch = CHAR_SFX_PITCH.get(hero.leader(), 1.0)
	elif BOSS_SFX_PITCH.has(sfx_name):
		pitch = BOSS_SFX_PITCH[sfx_name]
	p.pitch_scale = pitch
	p.play()


func play_music(stream: AudioStreamOggVorbis, loop: bool, extra_db := 0.0) -> void:
	stream.loop = loop
	_music_extra_db = extra_db
	_music.stream = stream
	_music.volume_db = MUSIC_DB + extra_db
	_music.play()


func stop_music(fade := 0.6) -> void:
	var t := create_tween()
	t.tween_property(_music, "volume_db", -60.0, fade)
	t.tween_callback(_music.stop)


func spawn_fx(kind: String, pos: Vector2) -> Node2D:
	var f: Node2D = FxScript.new()
	f.kind = kind
	f.woolly = woolly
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
	if c.kind == "crate" and hero.party.size() < 2 and not hero.dead:
		var tm := _team()
		var missing: String = tm[1] if hero.leader() == tm[0] else tm[0]
		hero.join(missing)
		_follower_pos = c.position
		play_sfx("buddy_join")


func on_buddy_lost(who: String, pos: Vector2, dir: int) -> void:
	var f := spawn_fx("fly", pos)
	if woolly:
		var d: Dictionary = Woolly.Data.CHARS[who]
		f.tex = Woolly.tex(who)
		f.hframes = d.cols
		f.vframes = d.rows
		f.frame = int(d.anims.hurt[0])
	else:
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


func on_finish_sign_reached() -> void:
	if _won:
		return
	_won = true
	hero.controls_locked = true
	cleared_levels[current_level] = true
	save_progress()
	spawn_fx("spark", _finish_sign_rect.get_center())
	play_sfx("win")
	_show_banner("LEVEL CLEAR!", "PLAY AGAIN!" if woolly else "NEXT STAGE UNLOCKED!", 4.0)
	get_tree().create_timer(3.2).timeout.connect(func():
		if not ("--autotest" in OS.get_cmdline_user_args()):
			if woolly:
				start_level(WOOLLY_LEVEL)
				return
			current_level = mini(current_level + 1, WOOLLY_LEVEL - 1)
			overlay.open("map"))


func on_boss_landed(pos: Vector2) -> void:
	_shake = 0.3
	spawn_fx("poof", pos + Vector2(-14, -4))
	spawn_fx("poof", pos + Vector2(14, -4))
	play_sfx("boss_land")
	_drop_barrel_if_needed()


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
	_show_banner("QUACKERS IS DOWN!" if pond else "BIG TEDDY IS DOWN!", "", 1.8)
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
	cleared_levels[current_level] = true
	save_progress()
	if _cage:
		_cage.visible = false
	spawn_fx("poof", _cage_pos + Vector2(0, -16))
	_spawn_debris("debris", _cage_pos + Vector2(0, -16), -1, 5)
	_won = true
	hero.controls_locked = true
	_show_banner("WORLD 1 CLEAR!", "JESSICA IS SAVED!", 99.0)
	play_sfx("win")
	hero.make_leader(selected_short)
	get_tree().create_timer(5.0).timeout.connect(func():
		if not ("--autotest" in OS.get_cmdline_user_args()):
			overlay.open("map"))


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


func _physics_process(_delta: float) -> void:
	if hero.dead or _won:
		return
	var pr: Rect2 = hero.body_rect()
	if hero.is_on_ceiling():   # Mario-style head bonk
		if not break_block_at(Vector2(pr.position.x + 2.0, pr.position.y - 3.0)):
			break_block_at(Vector2(pr.end.x - 2.0, pr.position.y - 3.0))
	if _has_finish_sign and pr.intersects(_finish_sign_rect):
		on_finish_sign_reached()
		return
	for sr in _spikes:
		if pr.intersects(sr):
			hero.take_hit(sr.get_center().x)
			break
	for b in bunnies:
		if is_instance_valid(b) and b.alive and b.hurt_t <= 0.0 and pr.intersects(b.body_rect()):
			hero.take_hit(b.position.x)
			break
	if boss and is_instance_valid(boss) and boss.alive and boss.active and pr.intersects(boss.body_rect().grow(-2)):
		hero.take_hit(boss.position.x)
	_update_bubbles(_delta, pr)
	_update_push(_delta, pr)
	if _has_boss_arena and not _arena_locked and hero.position.x > _arena_left + 24.0:
		_lock_arena()


## Boulders can be shoved by walking into them; they slide until blocked and fall off ledges.
var _push_sfx_t := 0.0


func _update_push(delta: float, pr: Rect2) -> void:
	for r in rocks:   # unsupported boulders fall
		if is_instance_valid(r) and r.pushable and r.position.y < level_h + 32.0:
			if not is_solid_at(r.position + Vector2(-8, 1)) and not is_solid_at(r.position + Vector2(8, 1)):
				r.position.y += 150.0 * delta
				if is_solid_at(r.position + Vector2(0, 1)):
					r.position.y = floorf(r.position.y / TILE) * TILE
	hero.pushing = false
	var dir := int(signf(Input.get_axis("move_left", "move_right")))
	if dir == 0 or not hero.is_on_floor() or hero.carrying or hero.is_attacking():
		return
	var probe := Rect2(pr.position + Vector2(dir * 3.0, 0.0), pr.size)
	for r in rocks:
		if not (is_instance_valid(r) and r.pushable and probe.intersects(r.body_rect())):
			continue
		var br: Rect2 = r.body_rect()
		var front_x := br.end.x + 1.0 if dir > 0 else br.position.x - 1.0
		if is_solid_at(Vector2(front_x, br.position.y + 3.0)) or is_solid_at(Vector2(front_x, br.end.y - 3.0)):
			return   # blocked
		hero.pushing = true
		r.position.x += dir * 30.0 * delta
		_push_sfx_t -= delta
		if _push_sfx_t <= 0.0:
			play_sfx("rock_push")
			_push_sfx_t = 0.4
		return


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
		var gone := s.position.y > level_h + 16.0 or is_solid_at(s.position) or absf(s.position.x - hero.position.x) > 200.0
		if not gone and pr.intersects(Rect2(s.position - Vector2(4, 4), Vector2(8, 8))):
			hero.take_hit(s.position.x)
			gone = true
		if gone:
			spawn_fx("splash", s.position)
			s.queue_free()
			_bubbles.remove_at(i)


func _lock_arena() -> void:
	_arena_locked = true
	boss_checkpoint = true
	_add_wall(Rect2(_arena_left - TILE, -VIEW.y, TILE, level_h + VIEW.y * 2))
	play_music(MUSIC_W2_BOSS if pond else MUSIC_BOSS, true, 2.0)
	play_sfx("quack" if pond else "boss_intro")
	_show_banner("QUACKERS!" if pond else "BIG TEDDY!", "SAVE JESSICA AGAIN!" if pond else "SAVE JESSICA!", 2.0)
	get_tree().create_timer(1.5).timeout.connect(func():
		if boss and is_instance_valid(boss):
			boss.activate())


func _start_at_boss() -> void:
	hero.position = Vector2(_arena_left + 40.0, level_h - 2 * TILE)
	hero.last_safe = hero.position
	_follower_pos = hero.position + Vector2(-16, 0)
	_lock_arena()
	_update_camera()


func _process(delta: float) -> void:
	_time += delta
	_toggle_cooldown = maxf(_toggle_cooldown - delta, 0.0)
	_overlay_close_cooldown = maxf(_overlay_close_cooldown - delta, 0.0)
	if _build_label_t > 0.0:
		_build_label_t -= delta
		if _build_label_t <= 0.0:
			_hud.queue_redraw()
	_update_camera()
	_update_weather(delta)
	_update_follower(delta)
	_update_jessica(delta)
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_hud.queue_redraw()


## Zoomed-in camera (DKC / Yoshi feel): heroes fill ~20% of the screen height.
const CAM_ZOOM := 1.25


func _update_camera() -> void:
	if hero == null:
		return
	_camera.zoom = Vector2(CAM_ZOOM, CAM_ZOOM)
	var hw := (VIEW.x + ui_dx * 2.0) / (2.0 * CAM_ZOOM)
	var play_h := VIEW.y / CAM_ZOOM            # visible gameplay height (panel sits below on phones)
	var min_x := hw if not _arena_locked else _arena_left + hw
	if woolly:
		_update_woolly_camera(hw, play_h)
		return
	var cx := clampf(roundf(hero.position.x), min_x, maxf(min_x, level_w * TILE - hw))
	var ty := clampf(roundf(hero.position.y - 18.0 - play_h / 2.0), 0.0, maxf(0.0, level_h - play_h))
	var cy := ty + view_h / (2.0 * CAM_ZOOM)
	var pos := Vector2(cx, cy)
	if _shake > 0.0:
		_shake -= get_process_delta_time()
		pos += Vector2(randi_range(-2, 2), randi_range(-1, 1))
	_camera.position = pos
	var left := cx - hw
	var top := ty
	_bg_sky.position = Vector2(roundf(left * 0.85), roundf(top * 0.9))
	_bg_mountains.position = Vector2(roundf(left * 0.65), roundf(top * 0.75))
	_bg_far.position = Vector2(roundf(left * 0.4), roundf(top * 0.5))
	_bg_clouds.position = Vector2(roundf(left * 0.15), roundf(top * 0.25))
	if _weather_draw:
		_weather_draw.position = Vector2(roundf(left), roundf(top))


## Knitted level: smooth camera that looks ahead and only follows jumps loosely.
var _cam := Vector2.INF


func _update_woolly_camera(hw: float, play_h: float) -> void:
	var want := Vector2(hero.position.x + hero.facing * 14.0, hero.position.y - 24.0)
	if _cam == Vector2.INF:
		_cam = want
	var dt := get_process_delta_time()
	_cam.x = lerpf(_cam.x, want.x, 1.0 - exp(-4.5 * dt))
	_cam.y = lerpf(_cam.y, want.y, 1.0 - exp(-(6.0 if hero.is_on_floor() or absf(want.y - _cam.y) > 34.0 else 1.5) * dt))
	var cx := clampf(_cam.x, hw, maxf(hw, level_w * TILE - hw))
	var ty := clampf(_cam.y - play_h * 0.5, 0.0, maxf(0.0, level_h - play_h))
	var pos := Vector2(cx, ty + view_h / (2.0 * CAM_ZOOM))
	if _shake > 0.0:
		_shake -= dt
		pos += Vector2(randf_range(-1.5, 1.5), randf_range(-1, 1))
	_camera.position = pos
	var left := cx - hw
	var drop := 24.0 * ty / maxf(1.0, level_h - play_h)
	_bg_sky.position = Vector2(left * 0.94, ty - drop)
	_bg_mountains.position = Vector2(left * 0.84, ty - drop * 0.8)
	_bg_far.position = Vector2(left * 0.60, ty - drop)


func _update_weather(delta: float) -> void:
	for b in _birds:
		b.x += b.spd * delta
		if b.x > 320.0:
			b.x = -20.0
			b.y = randf_range(14, 48)
	if not woolly:
		_bg_sky.queue_redraw()
	if weather == "rain":
		_bg_mountains.queue_redraw()
	for p in _particles:
		var sway := sin(_time * 2.5 + p.phase) * (16.0 if weather == "jungle" else (10.0 if weather == "snow" else 0.0))
		p.x += (p.vx + sway) * delta
		p.y += p.vy * delta
		if p.y > VIEW.y + 4.0:
			p.y = -4.0
			p.x = randf_range(0, VIEW.x)
		if p.x < -8.0:
			p.x = VIEW.x + 4.0
		elif p.x > VIEW.x + 8.0:
			p.x = -4.0
	_weather_draw.queue_redraw()


func _update_follower(delta: float) -> void:
	var who: String = hero.follower()
	_follower.visible = who != "" and not hero.dead
	if not _follower.visible:
		return
	if not _follower_puppet:
		_follower.texture = HeroScript.TEXTURES[who]
	var hist: Array = hero.history
	var delayed: Vector2 = hist[maxi(hist.size() - 10, 0)] if hist.size() > 0 else hero.position
	var target := Vector2(hero.position.x - hero.facing * (20.0 if woolly else 16.0), delayed.y)
	var before := _follower_pos
	if _follower_pos.distance_to(target) > 80.0:
		_follower_pos = target
	else:
		_follower_pos.x = move_toward(_follower_pos.x, target.x, 90.0 * delta)
		_follower_pos.y = move_toward(_follower_pos.y, target.y, 260.0 * delta)
	var moved := _follower_pos - before
	if _follower_puppet:
		_follower.position = _follower_pos
		_follower_puppet.set_who(who)
		var air := absf(moved.y) > 0.25
		_follower_puppet.update(delta, moved / maxf(delta, 0.001), not air, "cheer" if _won else "")
		_follower.flip_h = moved.x < 0.0 if absf(moved.x) > 0.2 else hero.facing < 0
		return
	_follower.position = _follower_pos.round() + Vector2(0, -14)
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
	if _jessica == null:
		return
	_jessica_t += delta
	if not jessica_free:
		_jessica.frame = J_SAD[int(_jessica_t * 2.0) % 2]
		return
	var dx: float = hero.position.x + 22.0 - _jessica.position.x
	if absf(dx) > 2.0:
		_jessica.position.x += signf(dx) * minf(absf(dx), 40.0 * delta)
		_jessica.flip_h = dx < 0.0
	else:
		_jessica.flip_h = true
		hero.facing = 1
	_jessica.frame = J_HAPPY[int(_jessica_t * 5.0) % 2]
	_jessica.position.y = _cage_pos.y - 12.0 - (2.0 if _jessica.frame == J_HAPPY[1] else 0.0)


# ------------------------------------------------------------------ drawing (4-layer SNES parallax + weather)

## Seamless knitted backdrop strips, drawn at the art's own scale.
func _draw_strip(node: Node2D, n: String) -> void:
	node.texture_filter = Woolly.LINEAR
	var t := Woolly.tex(n)
	var w := 256.934
	for i in range(-1, ceili(level_w * TILE / w) + 1):
		node.draw_texture_rect(t, Rect2(i * w, 0, w + 0.05, w * t.get_height() / t.get_width()), false)


func _draw_sky() -> void:
	if woolly:
		_draw_strip(_bg_sky, "sky")
		return
	var sky_col := Color(0.77, 0.89, 0.93) if pond else Color(0.75, 0.86, 0.94) if weather == "snow" else (Color(0.55, 0.72, 0.78) if weather == "rain" else Color(0.69, 0.88, 0.78))
	_bg_sky.draw_rect(Rect2(-64, -64, 480, 260), sky_col)
	var drift := fmod(_time * 4.0, 160.0)
	for i in 4:
		var cx := fmod(i * 64.0 + drift, 260.0) - 32.0
		var cy := 16.0 + (i % 2) * 14.0
		_bg_sky.draw_rect(Rect2(cx, cy, 24, 6), Color(1, 1, 1, 0.75))
		_bg_sky.draw_rect(Rect2(cx + 4, cy - 4, 16, 4), Color(1, 1, 1, 0.75))
	for b in _birds:
		var wing := -2.0 if int(_time * 6.0 + b.phase) % 2 == 0 else 1.5
		_bg_sky.draw_line(Vector2(b.x - 3, b.y + wing), Vector2(b.x, b.y), Color(0.15, 0.2, 0.25), 1.0)
		_bg_sky.draw_line(Vector2(b.x, b.y), Vector2(b.x + 3, b.y + wing), Color(0.15, 0.2, 0.25), 1.0)


func _draw_mountains() -> void:
	if woolly:
		_draw_strip(_bg_mountains, "far")
		return
	var mcol := Color(0.58, 0.68, 0.80) if weather == "snow" else Color(0.35, 0.62, 0.56)
	var cap := Color(0.95, 0.98, 1.0) if weather == "snow" else Color(0.48, 0.74, 0.62)
	var x := -128
	while x < level_w * TILE + 128:
		var pts := PackedVector2Array([Vector2(x, 128), Vector2(x + 44, 44), Vector2(x + 88, 128)])
		_bg_mountains.draw_colored_polygon(pts, mcol)
		var cpts := PackedVector2Array([Vector2(x + 34, 64), Vector2(x + 44, 44), Vector2(x + 54, 64)])
		_bg_mountains.draw_colored_polygon(cpts, cap)
		if weather == "rain":
			var wx := x + 64
			_bg_mountains.draw_rect(Rect2(wx, 58, 12, 70), Color(0.35, 0.68, 0.95, 0.8))
			var fy := int(_time * 40.0) % 10
			for wy in range(60 + fy, 126, 10):
				_bg_mountains.draw_rect(Rect2(wx + 2, wy, 8, 3), Color(0.85, 0.95, 1.0, 0.85))
		x += 88


func _draw_hills() -> void:
	if woolly:
		_draw_strip(_bg_far, "mid")
		return
	var x := -128
	while x < level_w * TILE + 128:
		_bg_far.draw_texture(HILLS_W2_TEX if pond else HILLS_TEX, Vector2(x, level_h - 116))
		x += 128


func _draw_clouds() -> void:
	if woolly:
		return
	var x := -128
	while x < level_w * TILE + 128:
		_bg_clouds.draw_texture(CANOPY_W2_TEX if pond else CANOPY_TEX, Vector2(x, 0))
		x += 128


func _draw_weather() -> void:
	if woolly:
		return
	for p in _particles:
		if weather == "rain":
			_weather_draw.draw_line(Vector2(p.x, p.y), Vector2(p.x - 2, p.y + 6), Color(0.75, 0.9, 1.0, 0.65), 1.0)
		elif weather == "snow":
			_weather_draw.draw_rect(Rect2(p.x, p.y, 2, 2), Color(1, 1, 1, 0.9))
		else:
			var col := Color(0.38, 0.72, 0.25, 0.85) if int(p.phase * 10) % 2 == 0 else Color(0.98, 0.92, 0.45, 0.75)
			_weather_draw.draw_rect(Rect2(p.x, p.y, 2, 1), col)


func _draw_tiles() -> void:
	if woolly:
		_world_draw.texture_filter = Woolly.LINEAR
		for w in Woolly.Data.WORLD:
			_world_draw.draw_texture_rect(Woolly.tex(w[0]), Rect2(w[1], w[2], w[3], w[4]), false)
		var bt := Woolly.tex("block")
		for cell in _blocks:
			_world_draw.draw_texture_rect(bt, Rect2(cell.x * TILE - 2.4, cell.y * TILE - 2.4, 20.8, 20.8), false)
		return
	for entry in _tiles:
		var cell: Vector2i = entry[0]
		var t: int = entry[1]
		_world_draw.draw_texture_rect_region(TILES_W2_TEX if pond else TILES_TEX, Rect2(cell * TILE, Vector2(TILE, TILE)),
			Rect2(t * TILE, 0, TILE, TILE))


func _draw_hud() -> void:
	_hud.draw_texture(BONE_TEX, Vector2(2 - ui_dx, 1))
	PixelFont.draw_text(_hud, "X%d" % bones, Vector2(17 - ui_dx, 4))
	_hud.draw_texture_rect_region(SPEAKER_TEX, Rect2(142 + ui_dx, 2, 16, 14), Rect2(0 if sound_on else 16, 0, 16, 14))
	_hud.draw_texture(PAUSE_TEX, Vector2(122 + ui_dx, 2))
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
