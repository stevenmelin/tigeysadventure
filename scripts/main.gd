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
const Levels := preload("res://scripts/levels.gd")
const BuddyScript := preload("res://scripts/buddy.gd")
const FoeScript := preload("res://scripts/foe.gd")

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
const SPEAKER_RECT := Rect2(140, 1, 18, 16)
const PAUSE_RECT := Rect2(120, 1, 19, 16)
const SETTINGS_PATH := "user://settings.cfg"      # sound, and which save file is in use
const NAME_MAX := 20
const SLOTS := 5                                    # save files, one per player: user://save_1.cfg ...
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

const BUTTON_ACTIONS := ["move_left", "move_right", "move_up", "move_down", "jump", "attack", "swap", "stack", "pause", "swap"]
const BUTTON_ART := ["left", "right", "up", "down", "a", "b", "x", "y", "start", "select"]

# Little flat test level for autotest.gd (the real levels live in scripts/levels.gd)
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

## Levels 0-6 = the two worlds, 7-11 = secret levels behind the heart gates, 12 = the little test level above.
const LEVELS: Array = Levels.ALL
const MAIN_COUNT := 7
const LEVEL_COUNT := 13
const PARK := 12              # TREEHOUSE PARK: open from the start, no hearts to find
const TEST_LEVEL := 13
const TEST_META := {"name": "TEST", "weather": "jungle", "theme": "ember", "tint": "", "bonus": "", "decor": [], "rows": LEVEL, "arena_col": ARENA_COL}
const SECRET_OF := {0: 7, 1: 8, 2: 9, 3: 10, 5: 11}      # level -> the secret level its heart gate opens
const STARTERS := ["tigey", "ellie"]                      # everybody else is found in the secret levels

const INPUT_KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"jump": [KEY_Z, KEY_SPACE, KEY_K],
	"attack": [KEY_X, KEY_J],
	"swap": [KEY_C, KEY_SHIFT, KEY_L],
	"stack": [KEY_V, KEY_I],
	"toggle_sound": [KEY_M],
	"shop": [KEY_P, KEY_ENTER],
	"pause": [KEY_ESCAPE, KEY_TAB],
}

static var boss_checkpoint := false
static var selected_short := "tigey"
static var selected_long := "ellie"
static var file_name := ""        # what the player called this save file
static var slot := 1             # save file in use
static var title_shown := false
static var current_level := 0
static var cleared_levels := {}
static var hearts := {}          # level -> bitmask of Stuffing Hearts found
static var secrets := {}         # secret levels that have been opened
static var friends := {}         # rescued buddies
static var resume := {}          # saved on the phone: {level, x, y} or {level, boss}, so a restarted page continues here
static var _music_player: AudioStreamPlayer = null   # one player for the whole session: no second copy of a song per restart
static var checkpoint := {}      # {level, pos} - pillow flag touched in this level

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
var woolly := true           # the whole game is knitted now
var _decor: Array = []       # playground pieces and toys from the kids' drawings: [name, column, row above the ground line, size]
var _swings: Array = []      # [body, pivot, phase, seat sprite]
var bonus := ""              # secret level: who waits at the sign
var tint := ""
var theme := "jungle"        # yarn colours: jungle, rain, snow, pond, ember
var ui_dx := 0.0              # widescreen: how far the 160-px UI box sits from the left edge
var _ui_layers: Array = []
var _follower_puppet: RefCounted = null
var pond := false   # World 2 (Lily Pond theme, Pinky, Quackers)
var _bubbles: Array = []   # [sprite, velocity] - Quackers' bubble shots

var _cells := {}
var _ledges := {}        # jump-through ledges
var _under := {}         # logs "l" and bridges "g": solid, crawl underneath
var _spots: Array = []   # "Y" signs: a buddy throw is needed here
var _help_t := 0.0
var _flying: Node = null # buddy in the air
var _touch_wide := false # sideways phone: buttons float over the picture
var _pad := false        # a real controller is in use: hide the touch buttons
var edge_l := 0.0        # like ui_dx, but clear of the phone's notch
var edge_r := 0.0
var _peek := 0.0
static var _hinted := {}
var _false := {}         # false walls: look solid, hide a secret
var _springs := {}       # pillow cell -> its left cell
var _spring_t := {}      # left cell -> squash timer
var _clouds: Array = []  # [body, base, "M"/"N", phase, sprite]
var _gate := Vector2.INF
var _gate_t := 0.0
var _flags: Array = []
var _front: Node2D
var _front_a := 1.0
var _friend: Sprite2D = null
var _friend_puppet: RefCounted = null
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
var _jessica_puppet: RefCounted = null
var _deco: Node2D
var _last_window := Vector2i.ZERO
var _music: AudioStreamPlayer
var _voices: Array = []
var _next_voice := 0
var sound_on := true
var build_id := ""
static var crash_note := ""      # where the player was when the phone restarted the page (web/crash_note.js)
var _alive_t := 0.0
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
		current_level = TEST_LEVEL
		selected_short = "tigey"
		selected_long = "ellie"
	for arg in OS.get_cmdline_user_args():   # dev: --level=6 jumps straight to a level
		if arg.begins_with("--level="):
			current_level = int(arg.substr(8))
			title_shown = true
		if arg == "--boss":
			boss_checkpoint = true
	var meta: Dictionary = TEST_META if current_level == TEST_LEVEL else LEVELS[clampi(current_level, 0, LEVEL_COUNT - 1)]
	weather = meta.weather
	pond = weather == "pond"
	theme = meta.theme
	bonus = meta.bonus
	_decor = meta.decor
	tint = meta.tint
	Woolly.keep_theme(theme, _team() + ["bunny", "pinky"] + (["teddy", "quackers", "jessica"] if meta.arena_col >= 0 else []))
	get_viewport().snap_2d_transforms_to_pixel = false
	get_viewport().snap_2d_vertices_to_pixel = false
	_build_background()
	_parse_level(meta.rows, meta.arena_col)
	_build_weather()
	_build_hud()
	_build_touch_controls()
	if OS.has_feature("web"):
		build_id = str(JavaScriptBridge.eval("window.TIGEY_BUILD || ''", true))
		_web_visibility_cb = JavaScriptBridge.create_callback(_on_web_visibility)
		JavaScriptBridge.get_interface("window").tigeyOnVisibility = _web_visibility_cb
		if not title_shown:
			crash_note = str(JavaScriptBridge.eval("window.tigeyCrash ? window.tigeyCrash() : ''", true))
	if boss_checkpoint and _has_boss_arena:
		_start_at_boss()
	else:
		play_music(MUSIC_WORLD_CLEAR if bonus != "" else ((MUSIC_W2_SWAMP if _has_boss_arena else MUSIC_W2_POND) if pond else MUSIC_LEVEL), true, 1.0 if bonus != "" else 3.0)
	get_tree().root.size_changed.connect(_apply_layout)
	_apply_layout()
	var touch := DisplayServer.is_touchscreen_available() or _force_touch()
	if not boss_checkpoint and not title_shown and not is_autotest:
		title_shown = true
		overlay.open("title")
		play_music(MUSIC_WORLD_CLEAR, true, 1.0)   # title theme: Play Time
	if not boss_checkpoint:
		_show_banner(meta.name, "A SECRET FRIEND IS HERE..." if bonus != "" and not is_friend(bonus) else ("COME AND PLAY!" if current_level == PARK else ("FIND 3 STUFFING HEARTS" if bonus == "" else "WELCOME BACK")), 3.0)
	if build_id != "" and not _panel.visible:
		_build_label_t = 5.0
	var dev := false
	for a in ["--tour", "--menus", "--smoke", "--replay", "--overview", "--moves", "--flags", "--slots", "--board"]:
		dev = dev or a in OS.get_cmdline_user_args()
	if dev:
		var bot: Node = load("res://scripts/shots.gd").new()
		bot.set("main", self)
		add_child(bot)
	if is_autotest:
		var t: Node = load("res://scripts/autotest.gd").new()
		t.set("main", self)
		add_child(t)


## A player (not a toy) won the board game.
func board_won() -> void:
	bones += 3
	save_progress()
	_hud.queue_redraw()


func is_level_unlocked(idx: int) -> bool:
	if idx == PARK:
		return true
	if idx >= MAIN_COUNT:
		return secrets.has(idx)
	if idx == 0 or idx == 5:   # PLAYTEST: World 2 open without beating World 1
		return true
	return cleared_levels.has(idx - 1)


func is_friend(who: String) -> bool:
	return who in STARTERS or friends.has(who)


func heart_count(idx := -1) -> int:
	var m: int = hearts.get(current_level if idx < 0 else idx, 0)
	return heart_bits(m)


func heart_bits(m: int) -> int:
	return (m & 1) + (m >> 1 & 1) + (m >> 2 & 1)


func new_game() -> void:
	_clear_progress()
	save_progress()


func _team() -> Array:
	return [selected_short, selected_long]


func is_won() -> bool:
	return _won


## CONTINUE after the page was closed or restarted: straight back to the last checkpoint.
func resume_run() -> void:
	current_level = int(resume.level)
	boss_checkpoint = resume.get("boss", false)
	checkpoint = {} if boss_checkpoint else {"level": current_level, "pos": Vector2(resume.x, resume.y)}
	get_tree().paused = false
	get_tree().reload_current_scene()


func start_level(idx: int) -> void:
	current_level = clampi(idx, 0, LEVEL_COUNT - 1)
	boss_checkpoint = false
	checkpoint = {}
	resume = {}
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
	if not is_friend(short_id) or not is_friend(long_id):
		push_error("apply_character_selection: %s / %s is still locked" % [short_id, long_id])
		return
	selected_short = short_id
	selected_long = long_id
	if hero:
		hero.party = [selected_short, selected_long]
		hero._refresh_texture()
		hero.refresh_upgrades()
	save_progress()
	play_sfx("buddy_join")


func _setup_input() -> void:
	for action in INPUT_KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.55 if action in ["move_up", "move_down"] else 0.3)
		for k in INPUT_KEYS[action]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
		var pad_buttons := {
			"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT],
			"move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
			# by POSITION, like the screen: right = jump, bottom = hit (Godot calls the bottom button "A" on every pad)
			"jump": [JOY_BUTTON_B], "attack": [JOY_BUTTON_A],
			"swap": [JOY_BUTTON_X, JOY_BUTTON_BACK, JOY_BUTTON_RIGHT_SHOULDER],
			"stack": [JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER],
			"pause": [JOY_BUTTON_START],
		}
		for idx in pad_buttons.get(action, []):
			var b := InputEventJoypadButton.new()
			b.button_index = idx
			InputMap.action_add_event(action, b)
		if action.begins_with("move_"):
			var m := InputEventJoypadMotion.new()
			m.axis = JOY_AXIS_LEFT_X if action in ["move_left", "move_right"] else JOY_AXIS_LEFT_Y
			m.axis_value = -1.0 if action in ["move_left", "move_up"] else 1.0
			InputMap.action_add_event(action, m)


func _build_background() -> void:
	_bg_sky = Node2D.new()
	_bg_sky.z_index = -13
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
	_bg_clouds.z_index = -12
	_bg_clouds.draw.connect(_draw_clouds)
	add_child(_bg_clouds)
	var dim: Color = {"deep": Color(0.66, 0.76, 0.80), "night": Color(0.36, 0.42, 0.74)}.get(tint, Color.WHITE)
	for n in [_bg_sky, _bg_mountains, _bg_far, _bg_clouds]:
		n.modulate = dim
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
				"-":
					_ledges[cell] = true
				"l", "g":
					_under[cell] = c
					_add_wall(Rect2(x * TILE, y * TILE, TILE, TILE))
				"Y":
					_spots.append(foot)
				"w":
					_spawn_swing(foot)
				"%":
					_false[cell] = true
				"U":
					_springs[cell] = cell
					_springs[cell + Vector2i(1, 0)] = cell
					_add_one_way(Rect2(x * TILE, y * TILE, TILE * 2, 4))
				"M", "N":
					_spawn_cloud(Vector2(x * TILE + 8, y * TILE), c)
				"@":
					_spawn_heart(foot, x)
				"K":
					_flags.append(foot)
				"D":
					_gate = foot
				"z", "i", "j":
					var fo: Node2D = FoeScript.new()
					fo.kind = {"z": "bee", "i": "pins", "j": "inch"}[c]
					fo.main = self
					fo.position = foot
					fo.z_index = 2
					bunnies.append(fo)
					add_child(fo)
				"*":   # floating bone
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

	for y in rows.size():      # ground and walls carry on past both ends (seen on wide screens)
		for k in range(1, 6):
			if _cells.has(Vector2i(0, y)):
				_cells[Vector2i(-k, y)] = "#"
			if _cells.has(Vector2i(level_w - 1, y)):
				_cells[Vector2i(level_w - 1 + k, y)] = "#"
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
				var up := 12 * TILE if y == 0 else 0      # walls that touch the top go on above it: no throwing a buddy over them
				_add_wall(Rect2(x0 * TILE, y * TILE - up, (x - x0) * TILE, TILE + up))
			else:
				x += 1
	for y in rows.size():
		var x := 0
		while x < level_w:
			var x0 := x
			while x < level_w and _ledges.has(Vector2i(x, y)):
				x += 1
			if x > x0:
				_add_one_way(Rect2(x0 * TILE, y * TILE, (x - x0) * TILE, 4))
			x += 1
	_add_wall(Rect2(-TILE, -VIEW.y, TILE, level_h + VIEW.y * 2))
	_add_wall(Rect2(level_w * TILE, -VIEW.y, TILE, level_h + VIEW.y * 2))

	if not _decor.is_empty():
		_park = Node2D.new()
		_park.z_index = -1
		_park.draw.connect(_draw_park)
		add_child(_park)
	_world_draw = Node2D.new()
	_world_draw.draw.connect(_draw_tiles)
	add_child(_world_draw)
	_deco = Node2D.new()
	_deco.texture_filter = Woolly.LINEAR
	_deco.draw.connect(_draw_deco)
	add_child(_deco)

	_front = Node2D.new()      # false walls are drawn in front of the heroes and fade when you slip inside
	_front.z_index = 5
	_front.texture_filter = Woolly.LINEAR
	_front.draw.connect(func(): _draw_cells(_front, _false))
	add_child(_front)
	if bonus != "":
		_friend = Sprite2D.new()
		_friend.z_index = 1
		add_child(_friend)
		_friend_puppet = Woolly.Puppet.new(_friend)
		_friend_puppet.set_who(bonus)
		_friend.position = _finish_sign_rect.position + Vector2(26, 16)
		_friend.flip_h = true
		_friend.modulate = Color.WHITE if is_friend(bonus) else Color(0.02, 0.01, 0.05)

	if _has_boss_arena:
		_jessica = Sprite2D.new()
		_jessica.position = _cage_pos + Vector2(0, -12)
		_jessica.z_index = 1
		add_child(_jessica)
		_jessica.hframes = 1
		_jessica_puppet = Woolly.Puppet.new(_jessica)
		_jessica_puppet.set_who("jessica")
		_jessica.position = _cage_pos
		_cage = Sprite2D.new()
		Woolly.prop(_cage, "cage")
		_cage.position = _cage_pos + Vector2(0, -Woolly.LIFT.cage)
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
	if checkpoint.get("level", -1) == current_level:
		start = checkpoint.pos
		hero._invuln_t = 2.0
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


## Jump up through it, land on top.
func _add_one_way(r: Rect2, moving := false) -> PhysicsBody2D:
	var body: PhysicsBody2D = AnimatableBody2D.new() if moving else StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = r.size / 2.0
	cs.one_way_collision = true
	body.add_child(cs)
	body.position = r.position
	add_child(body)
	return body


const CLOUD_W := 72.0


## Cotton cloud you can ride: "M" drifts sideways, "N" floats up and down (3 tiles each way).
func _spawn_cloud(at: Vector2, c: String) -> void:
	var b := _add_one_way(Rect2(at - Vector2(CLOUD_W / 2.0, 0), Vector2(CLOUD_W, 4)), true)
	var s := Sprite2D.new()
	Woolly.prop(s, "cloudplat")
	s.scale *= CLOUD_W / 48.0      # drawn 48 px wide
	s.position = Vector2(CLOUD_W / 2.0, 4.2 + (CLOUD_W / 48.0 - 1.0) * 5.0)
	s.z_index = 1
	b.add_child(s)
	_clouds.append([b, at - Vector2(CLOUD_W / 2.0, 0), c, at.x * 0.13, s])


func _spawn_heart(foot: Vector2, col: int) -> void:
	var h: Node2D = PickupScript.new()
	h.kind = "heart"
	h.main = self
	h.floating = true
	h.position = foot + Vector2(0, -2)
	h.set_meta("order", col)
	add_child(h)
	_heart_nodes.append(h)


var _heart_nodes: Array = []


func on_heart_collected(h: Node) -> void:
	var m: int = hearts.get(current_level, 0)
	var bit: int = 1 << _heart_nodes.find(h)
	spawn_fx("spark", h.position + Vector2(0, -7))
	play_sfx("bone")
	if m & bit:
		return
	hearts[current_level] = m | bit
	play_sfx("buddy_join")
	var n := heart_count()
	if n < 3:
		_show_banner("STUFFING HEART!", "%d OF 3" % n, 1.6)
	elif SECRET_OF.has(current_level):
		_gate_t = 0.0
		_show_banner("ALL 3 HEARTS!", "THE SECRET GATE IS OPEN!", 3.0)
		play_sfx("win")
	else:
		bones += 5
		_show_banner("ALL 3 HEARTS!", "+5 BONES!", 3.0)
		play_sfx("win")
	save_progress()
	_hud.queue_redraw()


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
		var btn := TouchScreenButton.new()
		btn.texture_normal = Woolly.tex("ui_" + BUTTON_ART[i])
		btn.texture_filter = Woolly.LINEAR
		btn.action = BUTTON_ACTIONS[i]
		btn.passby_press = i < 4
		layer.add_child(btn)
		_buttons.append(btn)
	Input.joy_connection_changed.connect(func(_device: int, connected: bool):
		if connected:
			_use_pad(true)
			_show_banner("CONTROLLER READY!", "RIGHT JUMP  BOTTOM HIT  LEFT SWAP  TOP BUDDY", 3.0)
		elif Input.get_connected_joypads().is_empty():
			_use_pad(false))


func _has_touch() -> bool:
	return DisplayServer.is_touchscreen_available() or _force_touch()


## Sideways, menus cover the whole screen and are tapped directly: take the buttons away meanwhile.
func _sync_buttons() -> void:
	if _touch_wide and _buttons[0].visible == overlay.is_open():
		for b in _buttons:
			b.visible = not overlay.is_open()


func _use_pad(on: bool) -> void:
	if on != _pad:
		_pad = on
		_last_window = Vector2i.ZERO
		_apply_layout()


func _force_touch() -> bool:
	return "--touch" in OS.get_cmdline_user_args()


## Upright phone: picture on top, buttons on a felt panel below.
## Sideways phone, tablet, computer: the picture fills the whole screen, with see-through buttons on top of it.
func _apply_layout() -> void:
	var win := DisplayServer.window_get_size()
	if win == _last_window or win.x <= 0 or win.y <= 0:
		return
	_last_window = win
	var portrait := win.y > win.x * 1.15
	var w := get_tree().root
	w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	view_h = clampi(int(round(VIEW.x * win.y / win.x)), 200, 420) if portrait else int(VIEW.y)
	ui_dx = 0.0
	if not portrait:   # up to 2.8 : 1, wider than any phone
		ui_dx = float((clampi(ceili(VIEW.y * win.x / win.y), int(VIEW.x), 404) - int(VIEW.x)) / 2)
	for l in _ui_layers:
		l.offset.x = ui_dx
	var full := VIEW.x + ui_dx * 2.0
	w.content_scale_size = Vector2i(int(full), view_h)
	edge_l = ui_dx
	edge_r = ui_dx
	if OS.has_feature("web") and not portrait:
		var ins := str(JavaScriptBridge.eval("window.tigeyInsets ? window.tigeyInsets() : '0,0'", true)).split(",")
		if ins.size() == 2:
			edge_l -= minf(ins[0].to_float() * full, ui_dx)
			edge_r -= minf(ins[1].to_float() * full, ui_dx)

	var touch := _has_touch() and not _pad
	var px := 220.0
	var dpad := Vector2(26 - edge_l, 112)
	var face := Vector2(134 + edge_r, 112)
	var size := 21.0           # button size, game px
	var gap := 17.5            # distance from the middle of the cross
	var pills := [Vector2(102, 135), Vector2(58, 135)]      # start, select
	if portrait:
		var top := VIEW.y
		var hp := float(view_h) - top
		size = 31.0
		gap = 23.5
		dpad = Vector2(40, top + hp * 0.40)
		face = Vector2(120, top + hp * 0.40)
		pills = [Vector2(112, top + hp * 0.80), Vector2(48, top + hp * 0.80)]
	var at := [dpad + Vector2(-gap, 0), dpad + Vector2(gap, 0), dpad + Vector2(0, -gap), dpad + Vector2(0, gap),
		face + Vector2(gap, 0), face + Vector2(0, gap), face + Vector2(-gap, 0), face + Vector2(0, -gap)] + pills
	for i in _buttons.size():
		var b: TouchScreenButton = _buttons[i]
		var k := size / px if i < 8 else (58.0 if portrait else 40.0) / 330.0
		b.scale = Vector2(k, k)
		b.position = at[i] - b.texture_normal.get_size() * k / 2.0
		b.modulate = Color.WHITE if portrait else Color(1, 1, 1, 0.68 if i < 8 else 0.85)
		b.visible = touch and (portrait or not overlay.is_open())
	_touch_wide = touch and not portrait
	_panel.visible = portrait
	_panel.queue_redraw()
	_hud.queue_redraw()
	overlay.queue_redraw()
	_update_camera()


func is_solid_at(p: Vector2) -> bool:
	var cell := Vector2i(floori(p.x / TILE), floori(p.y / TILE))
	if _cells.has(cell) or _under.has(cell) or _blocks.has(cell) or _fire_walls.has(cell) or _vine_walls.has(cell):
		return true
	if _ledges.has(cell) and fposmod(p.y, TILE) < 5.0:
		return true
	for r in rocks:
		if is_instance_valid(r) and not r.breaking and r.body_rect().has_point(p):
			return true
	return false


## Is any part of this box inside something solid? (soft ledges and springs do not count)
func is_box_solid(b: Rect2) -> bool:
	for y in range(floori(b.position.y / TILE), floori((b.end.y - 0.01) / TILE) + 1):
		for x in range(floori(b.position.x / TILE), floori((b.end.x - 0.01) / TILE) + 1):
			var c := Vector2i(x, maxi(y, 0))
			if _cells.has(c) or _under.has(c) or _blocks.has(c) or _fire_walls.has(c) or _vine_walls.has(c):
				return true
	for r in rocks:
		if is_instance_valid(r) and not r.breaking and r.body_rect().intersects(b):
			return true
	return false


## Standing on nothing but a soft ledge (so Down + A can drop through)?
func is_on_ledge(foot: Vector2) -> bool:
	var any := false
	for dx in [-4.5, 4.5]:
		var c := Vector2i(floori((foot.x + dx) / TILE), floori((foot.y + 2.0) / TILE))
		if _cells.has(c) or _under.has(c) or _blocks.has(c):
			return false
		any = any or _ledges.has(c)
	return any


func hint(title: String, sub: String) -> void:
	_show_banner(title, sub, 2.4)


func hint_once(key: String, title: String, sub: String) -> void:
	if not _hinted.has(key):
		_hinted[key] = true
		_show_banner(title, sub, 4.0)


## Buddy throw, Donkey Kong Country style: the buddy flies, lands, and the hero follows.
func throw_buddy(who: String, from: Vector2, dir: int, high: bool) -> void:
	var b := CharacterBody2D.new()
	b.set_script(BuddyScript)
	b.main = self
	b.who = who
	b.dir = dir
	b.speed = 34.0 if high else 95.0
	b.velocity = Vector2(dir * b.speed, -385.0 if high else -360.0)
	b.position = from
	add_child(b)
	_flying = b
	play_sfx("throw")


func on_buddy_landed(b: Node, firm: bool) -> void:
	if b != _flying:
		return
	_flying = null
	var at: Vector2 = b.position
	b.queue_free()
	if hero.dead or hero.party.size() < 2:
		hero.waiting = false
		return
	if firm:
		_follower_pos = at + Vector2(6 * b.dir, 0)
		spawn_fx("poof", at)
		play_sfx("buddy_join")
		hero.join_buddy(at)
	else:       # fell into a pit: straight back to us, nobody is lost
		_follower_pos = hero.position
		hero.waiting = false
		spawn_fx("poof", hero.position + Vector2(-hero.facing * 14, -8))
		play_sfx("clink")


## Alone at a throw sign or a fire/vine wall? A crate with a new buddy drops in, so nobody ever gets stuck.
func _help_lonely_hero(delta: float) -> void:
	for s in _spots:
		if absf(hero.position.x - s.x) < 44.0 and absf(hero.position.y - s.y) < 24.0:
			hint_once("spot", "TOO HIGH TO JUMP!", "Y: BUDDY UP   Y AGAIN: THROW!")
	for c in _under:
		if absf(hero.position.x - c.x * TILE - 8.0) < 34.0 and absf(hero.position.y - (c.y + 2) * TILE) < 6.0:
			hint_once("crawl", "LOW GAP!", "HOLD DOWN TO CRAWL")
	if hero.party.size() > 1 or not hero.is_on_floor():
		return
	_help_t -= delta
	if _help_t > 0.0:
		return
	_help_t = 1.0
	var near := false
	for s in _spots:
		near = near or hero.position.distance_to(s) < 70.0
	for d in [_fire_walls, _vine_walls]:
		for c in d:
			near = near or hero.position.distance_to(Vector2(c.x * TILE + 8, (c.y + 1) * TILE)) < 60.0
	if not near:
		return
	for c in crates:
		if is_instance_valid(c) and c.kind == "crate" and c.position.distance_to(hero.position) < 120.0:
			return
	for dx in [28.0, -28.0, 44.0, -44.0]:
		var at: Vector2 = hero.position + Vector2(dx, 0)
		if at.x > 12.0 and at.x < level_w * TILE - 12.0 and is_solid_at(at + Vector2(0, 2)) and not is_box_solid(Rect2(at + Vector2(-7, -40), Vector2(14, 39))):
			_spawn_throwable(at + Vector2(0, -24), "crate", "drop_in")
			play_sfx("pick_up")
			_help_t = 4.0
			return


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
	if not is_instance_valid(_music_player):
		_music_player = AudioStreamPlayer.new()
		_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().root.add_child.call_deferred(_music_player)
	_music = _music_player
	pause_music(false)
	for i in SFX_VOICES:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_voices.append(p)


func slot_path(n: int) -> String:
	return "user://save_%d.cfg" % n


## Empty when the file is not there yet; anything else that goes wrong is reported.
func _read_cfg(path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path):
		var err := cfg.load(path)
		if err != OK:
			push_error("Could not read %s (error %d) - starting with defaults" % [path, err])
	return cfg


## What the FILES screen shows: {} for an unused file, else {friends: [...], cleared: n, hearts: n}
func slot_info(n: int) -> Dictionary:
	if not FileAccess.file_exists(slot_path(n)):
		return {}
	var cfg := _read_cfg(slot_path(n))
	var info := {"name": str(cfg.get_value("file", "name", "")), "friends": STARTERS.duplicate(), "cleared": 0, "hearts": 0}
	for who in HeroScript.SHORT_RANGE + HeroScript.LONG_RANGE:
		if cfg.get_value("friends", who, false):
			info.friends.append(who)
	for i in LEVEL_COUNT:
		info.cleared += 1 if cfg.get_value("world1", "cleared_%d" % i, false) else 0
		info.hearts += heart_bits(int(cfg.get_value("hearts", "level_%d" % i, 0)))
	return info


## What to call a file on screen.
func slot_label(n: int) -> String:
	var called := file_name if n == slot else str(_read_cfg(slot_path(n)).get_value("file", "name", ""))
	return called if called != "" else "FILE %d" % n


func set_slot_name(n: int, called: String) -> void:
	var cfg := _read_cfg(slot_path(n))
	cfg.set_value("file", "name", called)
	var err := cfg.save(slot_path(n))
	if err != OK:
		push_error("Could not save %s (error %d)" % [slot_path(n), err])
	if n == slot:
		file_name = called


func _clear_progress() -> void:
	resume = {}
	cleared_levels.clear()
	hearts.clear()
	secrets.clear()
	friends.clear()
	checkpoint = {}
	selected_short = "tigey"
	selected_long = "ellie"
	upgrades.clear()
	bones = 0
	current_level = 0
	boss_checkpoint = false


## Change to another save file: everything (friends, hearts, levels, bones, checkpoint) belongs to the file. Back to the title.
func use_slot(n: int) -> void:
	if FileAccess.file_exists(slot_path(slot)) or n == slot:
		save_progress()
	_clear_progress()
	slot = n
	_save_settings()
	_load_progress()
	title_shown = false
	get_tree().paused = false
	get_tree().reload_current_scene()


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "sound_on", sound_on)
	cfg.set_value("saves", "slot", slot)
	var err := cfg.save(SETTINGS_PATH)
	if err != OK:
		push_error("Could not save %s (error %d)" % [SETTINGS_PATH, err])


func _load_progress() -> void:
	var set_ := _read_cfg(SETTINGS_PATH)
	sound_on = set_.get_value("audio", "sound_on", true)
	slot = clampi(int(set_.get_value("saves", "slot", 1)), 1, SLOTS)
	if set_.has_section("progress") and not FileAccess.file_exists(slot_path(1)):      # the one save from before there were files becomes FILE 1
		var err := set_.save(slot_path(1))
		if err != OK:
			push_error("Could not move the old save to %s (error %d)" % [slot_path(1), err])
	var cfg := _read_cfg(slot_path(slot))
	file_name = str(cfg.get_value("file", "name", "")).left(NAME_MAX)
	bones = int(cfg.get_value("progress", "bones", 0))
	selected_short = str(cfg.get_value("progress", "selected_short", "tigey"))
	selected_long = str(cfg.get_value("progress", "selected_long", "ellie"))
	var run = cfg.get_value("run", "resume", {})
	resume = run if run is Dictionary and int(run.get("level", -1)) in range(LEVEL_COUNT) and (run.get("boss", false) or (run.has("x") and run.has("y"))) else {}
	for i in LEVEL_COUNT:
		if int(cfg.get_value("hearts", "level_%d" % i, 0)) > 0:
			hearts[i] = int(cfg.get_value("hearts", "level_%d" % i, 0))
		if cfg.get_value("secrets", "level_%d" % i, false):
			secrets[i] = true
	for who in HeroScript.SHORT_RANGE + HeroScript.LONG_RANGE:
		if cfg.get_value("friends", who, false):
			friends[who] = true
	if not selected_short in HeroScript.SHORT_RANGE or not is_friend(selected_short):
		selected_short = "tigey"
	if not selected_long in HeroScript.LONG_RANGE or not is_friend(selected_long):
		selected_long = "ellie"
	for i in LEVEL_COUNT:
		if cfg.get_value("world1", "cleared_%d" % i, false) and (i < MAIN_COUNT or i == PARK or cfg.get_value("secrets", "level_%d" % i, false)):
			cleared_levels[i] = true
	for id in UPGRADE_IDS:
		if cfg.get_value("upgrades", id, false):
			upgrades[id] = true


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("file", "name", file_name)
	cfg.set_value("progress", "bones", bones)
	cfg.set_value("progress", "selected_short", selected_short)
	cfg.set_value("progress", "selected_long", selected_long)
	for i in LEVEL_COUNT:
		cfg.set_value("world1", "cleared_%d" % i, cleared_levels.has(i))
	for i in LEVEL_COUNT:
		cfg.set_value("hearts", "level_%d" % i, hearts.get(i, 0))
		cfg.set_value("secrets", "level_%d" % i, secrets.has(i))
	for who in HeroScript.SHORT_RANGE + HeroScript.LONG_RANGE:
		cfg.set_value("friends", who, friends.has(who))
	for id in UPGRADE_IDS:
		cfg.set_value("upgrades", id, upgrades.has(id))
	cfg.set_value("run", "resume", resume)
	var err := cfg.save(slot_path(slot))
	if err != OK:
		push_error("Could not save %s (error %d)" % [slot_path(slot), err])


func wipe_run() -> void:
	bones = 0
	upgrades.clear()
	hero.refresh_upgrades()
	save_progress()
	_hud.queue_redraw()


func restart_level() -> void:
	resume = {}
	boss_checkpoint = false
	checkpoint = {}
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
	_save_settings()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.tigeyUnlockAudio && window.tigeyUnlockAudio()", true)
	_hud.queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return      # the touch itself already came
	if event is InputEventJoypadButton and event.pressed:
		_use_pad(true)
	elif event is InputEventScreenTouch and event.pressed:
		_use_pad(false)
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
		pressed_at.x -= ui_dx
		pressed_at.x -= edge_r if pressed_at.x > VIEW.x / 2.0 else -edge_l
	if pressed_at != null and (not _has_touch() or _pad) and PAUSE_RECT.has_point(pressed_at):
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


## Only touch the player when something changes: on the web every "unpause" starts the song again as a new sound.
func pause_music(on: bool) -> void:
	if _music.stream_paused != on:
		_music.stream_paused = on


func play_music(stream: AudioStreamOggVorbis, loop: bool, extra_db := 0.0) -> void:
	_music_extra_db = extra_db
	if _music_fade:
		_music_fade.kill()
	_music.volume_db = MUSIC_DB + extra_db
	if _music.stream == stream and _music.playing:
		return      # same song after a restart: let it play on
	stream.loop = loop
	_music.stream = stream
	if _music.is_inside_tree():
		_music.play()
	else:
		_music.play.call_deferred()


var _music_fade: Tween = null


func stop_music(fade := 0.6, stop := true) -> void:
	if _music_fade:
		_music_fade.kill()
	_music_fade = create_tween()
	_music_fade.tween_property(_music, "volume_db", -60.0, fade)
	if stop:
		_music_fade.tween_callback(_music.stop)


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
	checkpoint = {}
	resume = {}
	cleared_levels[current_level] = true
	save_progress()
	spawn_fx("spark", _finish_sign_rect.get_center())
	if bonus != "":
		_meet_friend()
		return
	play_sfx("win")
	var left_ := 0 if current_level == PARK else 3 - heart_count()
	_show_banner("LEVEL CLEAR!", "WHAT A DAY AT THE PARK!" if current_level == PARK else "NEXT STAGE UNLOCKED!" if left_ == 0 else ("%d HEART%s STILL HIDDEN" % [left_, "" if left_ == 1 else "S"]), 4.0)
	_after(3.2, func():
		if current_level != PARK:
			current_level = mini(current_level + 1, MAIN_COUNT - 1)
		overlay.open("map"))


func _after(secs: float, what: Callable) -> void:
	get_tree().create_timer(secs).timeout.connect(func():
		if not ("--autotest" in OS.get_cmdline_user_args()):
			what.call())


## Secret level: the black silhouette by the sign turns out to be a new buddy.
func _meet_friend() -> void:
	var fresh := not is_friend(bonus)
	var home: int = SECRET_OF.find_key(current_level)
	if fresh:
		friends[bonus] = true
		if bonus in HeroScript.SHORT_RANGE:
			selected_short = bonus
		else:
			selected_long = bonus
		save_progress()
		_show_banner("WHO IS IT?", "", 1.2)
		stop_music(0.4)
	get_tree().create_timer(1.2 if fresh else 0.1).timeout.connect(func():
		for k in 3:
			spawn_fx("poof", _friend.position + Vector2(-8 + k * 8, -14))
		_friend.modulate = Color.WHITE
		_friend_puppet.kick(6.0)
		play_sfx("win")
		_show_banner(bonus + (" JOINED YOU!" if fresh else " SAYS HI!"), "PICK YOUR NEW BUDDY!" if fresh else "", 4.0))
	_after(4.6, func():
		current_level = home
		overlay.open("select" if fresh else "map"))


## Walking into the open heart gate = the alternate exit: clears the level AND opens its secret level.
func _enter_gate() -> void:
	_won = true
	hero.controls_locked = true
	checkpoint = {}
	resume = {}
	cleared_levels[current_level] = true
	secrets[SECRET_OF[current_level]] = true
	save_progress()
	play_sfx("world_enter")
	for k in 3:
		spawn_fx("spark", _gate + Vector2(-10 + k * 10, -16))
	_show_banner("SECRET EXIT!", "A BONUS LEVEL APPEARED!", 3.0)
	_after(2.4, func():
		current_level = SECRET_OF[current_level]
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
	_spawn_throwable(Vector2(roundf(x), maxf(-16.0, level_h - 210.0)), "barrel", "drop_in")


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
	resume = {}
	cleared_levels[current_level] = true
	save_progress()
	if _cage:
		_cage.visible = false
	spawn_fx("poof", _cage_pos + Vector2(0, -16))
	_spawn_debris("debris", _cage_pos + Vector2(0, -16), -1, 5)
	_won = true
	hero.controls_locked = true
	_show_banner("WORLD 2 CLEAR!" if pond else "WORLD 1 CLEAR!", "JESSICA IS SAVED!", 99.0)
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
	stop_music(0.3, false)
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
	_cloud_t += _delta
	_move_clouds()
	if hero.dead or _won:
		return
	var pr: Rect2 = hero.body_rect()
	if hero.is_on_ceiling():   # Mario-style head bonk
		if not break_block_at(Vector2(pr.position.x + 2.0, hero.head_y() - 3.0)):
			break_block_at(Vector2(pr.end.x - 2.0, hero.head_y() - 3.0))
	_help_lonely_hero(_delta)
	if not _decor.is_empty():
		_use_slides()
	_update_toys(_delta, pr)
	if _gate != Vector2.INF and heart_count() == 3 and absf(hero.position.x - _gate.x) < 7.0 and absf(hero.position.y - _gate.y) < 10.0:
		_enter_gate()
		return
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


## Checkpoints are safe spots: patrolling enemies turn around before they reach one.
func nears_flag(at: Vector2, dir: int) -> bool:
	for f in _flags:
		if absf(at.y - f.y) < 26.0 and (f.x - at.x) * dir > 0.0 and absf(f.x - at.x) < 52.0:
			return true
	return false


## Springs, checkpoint flags and false walls.
func _update_toys(delta: float, pr: Rect2) -> void:
	for k in _spring_t.keys():
		_spring_t[k] -= delta
		if _spring_t[k] <= 0.0:
			_spring_t.erase(k)
	if hero.is_on_floor():
		for dx in [0.0, -4.5, 4.5]:
			var cell := Vector2i(floori((hero.position.x + dx) / TILE), floori((hero.position.y + 2.0) / TILE))
			if _springs.has(cell):
				hero.bounce(-412.0)
				_spring_t[_springs[cell]] = 0.35
				play_sfx("frog_hop")
				break
	for f in _flags:
		if checkpoint.get("pos", Vector2.INF) != f and pr.intersects(Rect2(f + Vector2(-6, -28), Vector2(12, 28))):
			checkpoint = {"level": current_level, "pos": f}
			resume = {"level": current_level, "x": f.x, "y": f.y}
			save_progress()
			spawn_fx("spark", f + Vector2(4, -18))
			play_sfx("pick_up")
			_show_banner("CHECKPOINT!", "", 1.2)
	if not _false.is_empty():
		var inside := false
		for dy in [-12.0, -3.0]:
			for dx in [-10.0, 0.0, 10.0]:
				inside = inside or _false.has(Vector2i(floori((hero.position.x + dx) / TILE), floori((hero.position.y + dy) / TILE)))
		_front_a = move_toward(_front_a, 0.25 if inside else 1.0, delta * 4.0)
		_front.modulate.a = _front_a


var _park: Node2D = null
var rows_h: int:
	get: return level_h / TILE
const BoardToys := preload("res://scripts/board.gd").TOYS
const ROPE := 64.0


## A playground swing: the seat is a platform that really swings.
func _spawn_swing(at: Vector2) -> void:
	var b := _add_one_way(Rect2(at + Vector2(-15, ROPE), Vector2(30, 4)), true)
	var s := Sprite2D.new()
	Woolly.prop(s, "bd_seat")
	s.scale = Vector2.ONE * 34.0 / s.texture.get_width()
	s.position = Vector2(15, 3)
	s.z_index = 1
	b.add_child(s)
	_swings.append([b, at, at.x * 0.012, s])


func _swing_angle(s: Array) -> float:
	return 0.62 * sin(_cloud_t * 1.9 + s[2])


## Playground slides: [name, top and bottom of the chute from the middle of the piece, in px at size 1]
const SLIDES := {"slide": [Vector2(3.6, -19.0), Vector2(-13.0, 0.0)], "treehouse": [Vector2(-7.7, -20.0), Vector2(-25.0, 0.0)]}


func _use_slides() -> void:
	for d in _decor:
		if not SLIDES.has(d[0]) or not hero.is_on_floor():
			continue
		var foot := Vector2(d[1] * TILE, (rows_h - d[2]) * TILE)
		var top: Vector2 = foot + SLIDES[d[0]][0] * float(d[3])
		if absf(hero.position.x - top.x) < 26.0 and absf(hero.position.y - top.y) < 16.0:
			hint_once("slide", "WHEE, A SLIDE!", "PRESS DOWN")
			if hero.crouching:
				hero.ride_slide(hero.position, foot + SLIDES[d[0]][1] * float(d[3]))


## The big pieces behind everything (they never move, so drawn once).
func _draw_park() -> void:
	_park.texture_filter = Woolly.LINEAR
	for d in _decor:
		if BoardToys.has(d[0]):
			continue
		var t := Woolly.tex("bd_" + d[0])
		var s := t.get_size() * (16.0 / 1.37 / (260.0 if d[0] == "swingframe" else 135.0)) * float(d[3])
		_park.draw_texture_rect(t, Rect2(d[1] * TILE - s.x / 2.0, (rows_h - d[2]) * TILE + 2.0 - s.y, s.x, s.y), false, Color(0.93, 0.95, 1.0))


## The toys from the drawings stand around and cheer. In every other level one of them waits at the first flag.
func _draw_toys() -> void:
	for s in _swings:
		var p: Vector2 = s[1]
		var seat: Vector2 = s[0].position + Vector2(15, 2)
		for k in [-12.0, 12.0]:
			_deco.draw_line(p + Vector2(k * 0.8, 0), seat + Vector2(k, 0), Color(0.55, 0.42, 0.30), 2.0, true)
			_deco.draw_line(p + Vector2(k * 0.8, 0), seat + Vector2(k, 0), Color(1.0, 0.94, 0.80), 1.1, true)
	for d in _decor:
		if BoardToys.has(d[0]):
			_draw_toy_friend(d[0], Vector2(d[1] * TILE, (rows_h - d[2]) * TILE), 23.0 * float(d[3]))
	if _decor.is_empty() and current_level < LEVEL_COUNT and not _flags.is_empty():
		_draw_toy_friend(BoardToys.keys()[current_level % BoardToys.size()], _flags[0] + Vector2(-13, 0), 19.0)


func _draw_toy_friend(who: String, foot: Vector2, h: float) -> void:
	var t := Woolly.tex("bd_" + who)
	var happy := clampf(1.6 - hero.position.distance_to(foot) / 50.0, 0.0, 1.0)      # jumps for joy when you come close
	var sq := 1.0 + 0.03 * sin(_time * 4.0 + foot.x)
	var s := Vector2(h * t.get_width() / t.get_height() / sq, h * sq)
	_deco.draw_texture_rect(t, Rect2(foot.x - s.x / 2.0, foot.y - s.y - happy * absf(sin(_time * 7.0)) * 5.0, s.x, s.y), false)


func _move_clouds() -> void:
	for s in _swings:
		var a := _swing_angle(s)
		s[0].position = s[1] + Vector2(sin(a), cos(a)) * ROPE + Vector2(-15, -2)
		s[3].rotation = -a * 0.35
	for c in _clouds:
		var k := sin(_cloud_t * 0.85 + c[3])
		c[0].position = c[1] + (Vector2(48.0 * k, 0) if c[2] == "M" else Vector2(0, 48.0 * k))
		c[4].scale.y = c[4].scale.x * (1.0 + 0.03 * sin(_cloud_t * 3.0 + c[3]))


var _cloud_t := 0.0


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
	if dir == 0 or not hero.is_on_floor() or hero.carrying or hero.is_attacking() or hero.stacked or hero.waiting:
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
	Woolly.prop(s, "bubble")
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
	resume = {"level": current_level, "boss": true}
	save_progress()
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
	_alive_t -= delta
	if _alive_t <= 0.0 and OS.has_feature("web") and not overlay.is_open():
		_alive_t = 2.0
		JavaScriptBridge.eval("window.tigeyAlive && window.tigeyAlive('L%d %d,%d%s')" % [current_level + 1, int(hero.position.x / TILE), int(hero.position.y / TILE), " BOSS" if _arena_locked else ""], true)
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


## Zoomed-in camera (DKC / Yoshi feel): heroes fill ~18% of the screen height, with room to see the next ledge.
const CAM_ZOOM := 1.12


func _update_camera() -> void:
	if hero == null:
		return
	_camera.zoom = Vector2(CAM_ZOOM, CAM_ZOOM)
	var hw := (VIEW.x + ui_dx * 2.0) / (2.0 * CAM_ZOOM)
	var play_h := VIEW.y / CAM_ZOOM            # visible gameplay height (panel sits below on phones)
	_update_woolly_camera(hw, play_h)


## Knitted level: smooth camera that looks ahead and only follows jumps loosely.
var _cam := Vector2.INF


func _update_woolly_camera(hw: float, play_h: float) -> void:
	var want := Vector2(hero.position.x + hero.facing * 14.0, hero.position.y - 24.0)
	if is_instance_valid(_flying):
		want = _flying.position + Vector2(0, -10)
	var look := 0.0      # hold Up / Down while standing still to look around
	if hero.is_on_floor() and absf(hero.velocity.x) < 4.0 and not overlay.is_open():
		look = Input.get_axis("move_up", "move_down")
	_peek = move_toward(_peek, look, get_process_delta_time() * (2.0 if look != 0.0 else 5.0))
	if absf(_peek) > 0.5:
		want.y += signf(_peek) * (absf(_peek) - 0.5) * 2.0 * 38.0
	if _cam == Vector2.INF:
		_cam = want
	var dt := get_process_delta_time()
	_cam.x = lerpf(_cam.x, want.x, 1.0 - exp(-4.5 * dt))
	_cam.y = lerpf(_cam.y, want.y, 1.0 - exp(-(6.0 if hero.is_on_floor() or absf(want.y - _cam.y) > 34.0 else 1.5) * dt))
	var room := 58.0 if ui_dx > 0.0 and _touch_wide else 0.0      # sideways phone: scroll past the edges, so the hero is never under the buttons
	var lo := hw - room if not _arena_locked else _arena_left + hw - room
	var hi := maxf(hw, level_w * TILE - hw + room)
	var cx := clampf(_cam.x, minf(lo, hi), hi)
	var ty := clampf(_cam.y - play_h * 0.5, 0.0, maxf(0.0, level_h - play_h))
	var pos := Vector2(cx, ty + view_h / (2.0 * CAM_ZOOM))
	if _shake > 0.0:
		_shake -= dt
		pos += Vector2(randf_range(-1.5, 1.5), randf_range(-1, 1))
	_camera.position = pos
	var left := cx - hw
	var deep := ty / maxf(1.0, level_h - play_h)      # 0 = top of the level, 1 = bottom: hills sink away as you climb
	_bg_sky.position = Vector2(left * 0.94, ty - 8.0 * deep)
	_bg_mountains.position = Vector2(left * 0.84, ty + lerpf(34.0, -6.0, deep))
	_bg_far.position = Vector2(left * 0.60, ty + lerpf(62.0, -8.0, deep))
	_bg_clouds.position = Vector2(left, ty + lerpf(16.0, -30.0, deep))
	_bg_clouds.queue_redraw()
	if _weather_draw:
		_weather_draw.position = Vector2(left, ty)


func _update_weather(delta: float) -> void:
	for b in _birds:
		b.x += b.spd * delta
		if b.x > 320.0:
			b.x = -20.0
			b.y = randf_range(14, 48)
	_deco.queue_redraw()
	var sw := (VIEW.x + ui_dx * 2.0) / CAM_ZOOM
	for p in _particles:
		var sway := sin(_time * 2.5 + p.phase) * (16.0 if weather == "jungle" else (10.0 if weather == "snow" else 0.0))
		p.x += (p.vx + sway) * delta
		p.y += p.vy * delta
		if p.y > VIEW.y + 4.0:
			p.y = -4.0
			p.x = randf_range(0, sw)
		if p.x < -8.0:
			p.x = sw + 4.0
		elif p.x > sw + 8.0:
			p.x = -4.0
	_weather_draw.queue_redraw()


func _update_follower(delta: float) -> void:
	var who: String = hero.follower()
	_follower.visible = who != "" and not hero.dead and _flying == null
	if not _follower.visible:
		return
	_follower.z_index = 4 if hero.stacked else 2
	if hero.stacked:      # riding on the leader's head
		var on_head: Vector2 = hero.position + Vector2(0, -21.0 + sin(_time * 14.0) * (0.8 if absf(hero.velocity.x) > 6.0 else 0.2))
		_follower_pos = on_head if _follower_pos.distance_to(on_head) < 8.0 else _follower_pos.lerp(on_head, 1.0 - exp(-22.0 * delta))
		_follower.position = _follower_pos
		_follower_puppet.set_who(who)
		_follower_puppet.update(delta, Vector2.ZERO, true, "ride")
		_follower.flip_h = hero.facing < 0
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
		_follower_puppet.update(delta, moved / maxf(delta, 0.001), not air, "cheer" if _won else ("duck" if not air and (hero.crouching or is_box_solid(Rect2(_follower_pos + Vector2(-4, -19), Vector2(8, 9)))) else ""))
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
	if _friend:
		_friend_puppet.springs(delta, 0.0)
		_friend_puppet.show("cheer" if _won and _friend.modulate.r > 0.5 else "idle", int(_time * (13.0 if _won else 8.0)))
	if _jessica == null:
		return
	_jessica_t += delta
	_jessica_puppet.springs(delta, 0.0)
	if not jessica_free:
		_jessica_puppet.show("sad", int(_jessica_t * 3.0))
		return
	var dx: float = hero.position.x + 24.0 - _jessica.position.x
	if absf(dx) > 2.0:
		_jessica.position.x += signf(dx) * minf(absf(dx), 40.0 * delta)
		_jessica.flip_h = dx > 0.0      # rendered facing left
	else:
		_jessica.flip_h = false
		hero.facing = 1
	_jessica_puppet.show("happy", int(_jessica_t * 11.0))


# ------------------------------------------------------------------ drawing (4-layer SNES parallax + weather)

## Seamless knitted backdrop strips, drawn at the art's own scale.
func _draw_strip(node: Node2D, n: String) -> void:
	node.texture_filter = Woolly.LINEAR
	var t := Woolly.tex(n if theme == "jungle" else n + "_" + theme)
	var w := 256.934
	for i in range(-1, ceili(level_w * TILE / w) + 1):
		node.draw_texture_rect(t, Rect2(i * w, 0, w + 0.05, w * t.get_height() / t.get_width()), false)


func _draw_sky() -> void:
	_draw_strip(_bg_sky, "sky")


func _draw_mountains() -> void:
	_draw_strip(_bg_mountains, "far")


func _draw_hills() -> void:
	_draw_strip(_bg_far, "mid")


## Cotton-wool clouds, drifting slowly.
func _draw_clouds() -> void:
	_bg_clouds.texture_filter = Woolly.LINEAR
	var sw := (VIEW.x + ui_dx * 2.0) / CAM_ZOOM
	var col: Color = {"rain": Color(0.70, 0.75, 0.84), "ember": Color(1.0, 0.86, 0.78), "cloud": Color(1, 0.96, 0.99)}.get(theme, Color.WHITE)
	var span := sw + 180.0
	for i in 8:
		var t := Woolly.tex("cloud%d" % (i % 3))
		var k: float = [1.35, 0.9, 1.1, 0.75][i % 4]
		var size := t.get_size() * Woolly.PX * k
		var x := fposmod(i * 71.0 + _time * (2.0 + k * 3.0) - _bg_clouds.position.x * (0.06 + 0.10 * k), span) - 90.0
		_bg_clouds.draw_texture_rect(t, Rect2(Vector2(x, 8.0 + fposmod(i * 37.0, 74.0)) - size / 2.0, size), false, col)


## Yarn rain, crochet snowflakes, drifting felt leaves and petals.
func _draw_weather() -> void:
	for p in _particles:
		var at := Vector2(p.x, p.y)
		if weather == "rain":
			_weather_draw.draw_line(at, at + Vector2(-1.6, 6.5), Color(0.25, 0.48, 0.78, 0.55), 1.3, true)
			_weather_draw.draw_line(at + Vector2(0.2, 0), at + Vector2(-1.4, 6.5), Color(0.80, 0.93, 1.0, 0.85), 0.6, true)
		elif weather == "snow":
			for k in 3:
				var v := Vector2.from_angle(_time * 0.8 + p.phase + k * PI / 3.0) * (1.5 + fmod(p.phase, 0.9))
				_weather_draw.draw_line(at - v, at + v, Color(1, 1, 1, 0.95), 0.6, true)
			_weather_draw.draw_circle(at, 0.7, Color.WHITE, true, -1.0, true)
		else:
			var odd := int(p.phase * 10) % 2 == 0
			var col := Color(0.98, 0.62, 0.75) if pond else (Color(0.90, 0.45, 0.18) if theme == "ember" else (Color(0.42, 0.72, 0.28) if odd else Color(0.62, 0.80, 0.34)))
			_weather_draw.draw_set_transform(at, sin(_time * 1.7 + p.phase) * 1.2 + p.phase, Vector2(1.0, 0.5 + 0.3 * sin(_time * 3.0 + p.phase)))
			_weather_draw.draw_colored_polygon(PackedVector2Array([Vector2(-2.6, 0), Vector2(-1.0, -1.5), Vector2(0.8, -1.4), Vector2(2.6, 0), Vector2(0.8, 1.4), Vector2(-1.0, 1.5)]), col)
			_weather_draw.draw_line(Vector2(-1.1, 0), Vector2(1.1, 0), Color(1, 1, 1, 0.6), 0.35, true)
	_weather_draw.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _solid_tile(x: int, y: int) -> bool:
	if x < 0 or x >= level_w or y >= level_h / TILE:
		x = clampi(x, 0, level_w - 1)
		y = mini(y, level_h / TILE - 1)
	return _cells.has(Vector2i(x, y)) or _false.has(Vector2i(x, y))


## Plush ground: tufted fleece, rolled edges, and a shaggy faux-fur top that hangs over the sides.
func _draw_cells(ci: CanvasItem, cells: Dictionary) -> void:
	var fill := Woolly.tex("fl_%s_fill" % theme)
	for c in cells:
		ci.draw_texture_rect_region(fill, Rect2(c.x * TILE, c.y * TILE, 16.05, 16.05), Rect2(posmod(c.x, 16) * 112, (c.y % 4) * 112, 112, 112))
	for c in cells:      # sewn-on patches and buttons
		var h := posmod(c.x * 7919 + c.y * 104729 + c.x * c.y * 31, 97)
		if h < 6 and _solid_tile(c.x, c.y - 1) and _solid_tile(c.x, c.y - 2) and _solid_tile(c.x, c.y + 1) and _solid_tile(c.x - 1, c.y) and _solid_tile(c.x + 1, c.y):
			var dt := Woolly.tex("sbutton" if h < 3 else "patch%d" % (h - 3))
			var ds := dt.get_size() * Woolly.PX * 0.95
			ci.draw_texture_rect(dt, Rect2(Vector2(c.x * TILE + 8, c.y * TILE + 8) - ds / 2.0, ds), false, Color(0.94, 0.92, 0.92))
	var bottom := Woolly.tex("fl_%s_bottom" % theme)
	var side_l := Woolly.tex("fl_%s_side" % theme)
	var side_r := Woolly.tex("fl_%s_sider" % theme)
	for c in cells:
		if not _solid_tile(c.x, c.y + 1):
			ci.draw_texture_rect_region(bottom, Rect2(c.x * TILE, c.y * TILE + 10.6, 16.05, 9.6), Rect2(posmod(c.x, 16) * 112, 0, 112, bottom.get_height()))
		if not _solid_tile(c.x - 1, c.y):
			ci.draw_texture_rect_region(side_l, Rect2(c.x * TILE - 4.8, c.y * TILE, 12, 16.05), Rect2(0, (c.y % 4) * 112, 84, 112))
		if not _solid_tile(c.x + 1, c.y):
			ci.draw_texture_rect_region(side_r, Rect2(c.x * TILE + 8.8, c.y * TILE, 12, 16.05), Rect2(0, (c.y % 4) * 112, 84, 112))
	var top := Woolly.tex("fl_%s_top" % theme)
	var cap := Woolly.tex("fl_%s_cap" % theme)
	var th := top.get_height()
	for c in cells:
		if _solid_tile(c.x, c.y - 1):
			continue
		var y: float = c.y * TILE - 9.6
		var l := _solid_tile(c.x - 1, c.y)
		var rr := _solid_tile(c.x + 1, c.y)
		if l and rr:
			ci.draw_texture_rect_region(top, Rect2(c.x * TILE, y, 16.05, 25.6), Rect2(posmod(c.x, 16) * 112, 0, 112, th))
		elif rr:
			ci.draw_texture_rect_region(cap, Rect2(c.x * TILE - 8, y, 24.05, 25.6), Rect2(0, 0, 168, th))
		elif l:
			ci.draw_texture_rect_region(cap, Rect2(c.x * TILE, y, 24, 25.6), Rect2(168, 0, 168, th))
		else:
			ci.draw_texture_rect_region(cap, Rect2(c.x * TILE - 8, y, 16.05, 25.6), Rect2(0, 0, 112, th))
			ci.draw_texture_rect_region(cap, Rect2(c.x * TILE + 8, y, 16, 25.6), Rect2(224, 0, 112, th))


func _draw_tiles() -> void:
	_world_draw.texture_filter = Woolly.LINEAR
	_draw_trees()
	_draw_cells(_world_draw, _cells)
	var ledge := Woolly.tex("fl_%s_ledge" % theme)
	var lh := ledge.get_height()
	for c in _ledges:
		var l := _ledges.has(c - Vector2i(1, 0))
		var rr := _ledges.has(c + Vector2i(1, 0))
		var i: int = (1 + c.x % 3) if l and rr else (0 if rr else 4)
		_world_draw.draw_texture_rect_region(ledge, Rect2(c.x * TILE, c.y * TILE - 6.4, 16.05, lh / 7.0), Rect2(i * 112, 0, 112, lh))
	for c in _under:
		var k: String = _under[c]
		var ut := Woolly.tex("log" if k == "l" else "bridge")
		var ul: bool = _under.get(c - Vector2i(1, 0), "") == k
		var ur: bool = _under.get(c + Vector2i(1, 0), "") == k
		var ui: int = (1 + c.x % 3) if ul and ur else (0 if ur else 4)
		var uh := ut.get_height()
		_world_draw.draw_texture_rect_region(ut, Rect2(c.x * TILE, c.y * TILE - (6.4 if k == "l" else 16.0), 16.05, uh / 7.0), Rect2(ui * 112, 0, 112, uh))
	var bt := Woolly.tex("block")
	for cell in _blocks:
		_world_draw.draw_texture_rect(bt, Rect2(cell.x * TILE - 2.4, cell.y * TILE - 2.4, 20.8, 20.8), false)


## Scenery behind the path, placed from a fixed seed so every visit looks the same.
func _draw_trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + current_level
	for y in range(3, level_h / TILE):
		var next := 1
		for x in range(1, level_w - 1):
			if x < next or not _cells.has(Vector2i(x, y)) or _solid_tile(x, y - 1) or not _solid_tile(x - 1, y) or not _solid_tile(x + 1, y):
				continue
			var room := 0
			while room < 7 and y - room - 1 >= 0 and not _solid_tile(x, y - room - 1) and not _solid_tile(x - 1, y - room - 1) and not _solid_tile(x + 1, y - room - 1):
				room += 1
			var foot := Vector2(x * TILE + 8, y * TILE + 1)
			var free_ := true      # no trees in front of the playground
			for d in _decor:
				free_ = free_ and (BoardToys.has(d[0]) or absf(d[1] - x) > 6.5)
			if room >= 3 and rng.randf() < 0.6 and free_:
				Woolly.draw_prop(_world_draw, "tree_" + theme, foot, minf(room / 5.6, 1.0) * rng.randf_range(0.85, 1.0), Color(0.86, 0.90, 0.95))
				next = x + rng.randi_range(6, 11)
			elif rng.randf() < 0.3:
				Woolly.draw_prop(_world_draw, "yarnball", foot, rng.randf_range(0.8, 1.2), [Color.WHITE, Color(0.45, 0.9, 1.6), Color(1.1, 2.2, 0.8)][rng.randi() % 3])
				next = x + rng.randi_range(4, 8)


## Flowers, hazards and the finish sign: redrawn each frame so they sway and flicker.
func _draw_deco() -> void:
	var cam_x := _camera.position.x
	_draw_toys()
	for k in _springs:
		if _springs[k] == k:
			var sq: float = _spring_t.get(k, 0.0) / 0.35
			var w := 1.0 + 0.30 * sin(sq * PI * 3.0) * sq
			var pt := Woolly.tex("pillow")
			var ps := pt.get_size() * Woolly.PX * Vector2(w, 1.0 / w)
			_deco.draw_texture_rect(pt, Rect2(k.x * TILE + 16 - ps.x / 2.0, k.y * TILE + 17.0 - ps.y, ps.x, ps.y), false)
	for f in _flags:
		var on: bool = checkpoint.get("pos", Vector2.INF) == f
		Woolly.draw_prop(_deco, "flag", f, 1.25, Color.WHITE if on else Color(0.72, 0.72, 0.78), sin(_time * 2.4) * (0.06 if on else 0.02))
	for f in _spots:
		Woolly.draw_prop(_deco, "spot", f + Vector2(0, sin(_time * 4.0) * 1.2 - 1.2), 1.0)
	if _gate != Vector2.INF:
		var n := heart_count()
		var open_ := n == 3
		var glow := 0.5 + 0.5 * sin(_time * 4.0)
		var c := Color(0.27, 0.16, 0.38) if not open_ else Color(1.0, 0.86, 0.45).lerp(Color(1.0, 0.62, 0.80), glow)
		_deco.draw_circle(_gate + Vector2(0, -19.5), 9.5, c, true, -1.0, true)
		_deco.draw_rect(Rect2(_gate + Vector2(-9.5, -19.5), Vector2(19, 19.5)), c)
		if open_:
			for k in 6:
				var a := _time * 1.5 + k * TAU / 6.0
				_deco.draw_circle(_gate + Vector2(cos(a) * 6.0, -15.0 + sin(a) * 9.0), 1.0 + glow * 0.5, Color(1, 1, 1, 0.9), true, -1.0, true)
		Woolly.draw_prop(_deco, "arch", _gate, 1.0)
		for k in 3:
			var hs := 7.5 + (glow if open_ else 0.0)
			_deco.draw_texture_rect(Woolly.tex("heart"), Rect2(_gate + Vector2([-6.5, 6.5, 0.0][k] - hs / 2.0, [-21.0, -21.0, -11.0][k] - hs / 2.0), Vector2(hs, hs)), false, Color.WHITE if k < n else Color(0.12, 0.05, 0.18, 0.75))
	for entry in _tiles:
		var cell: Vector2i = entry[0]
		var t: int = entry[1]
		if t == T_GRASS or t == T_DIRT or t == T_BLOCK or absf(cell.x * TILE - cam_x) > 200.0 or absf(cell.y * TILE - _camera.position.y) > 260.0:
			continue
		var foot := Vector2(cell.x * TILE + 8, (cell.y + 1) * TILE)
		var ph := cell.x * 1.7 + cell.y * 2.3
		match t:
			T_FLOWER:
				Woolly.draw_prop(_deco, "flower%d" % (cell.x % 3), foot, 1.35, Color.WHITE, sin(_time * 2.0 + ph) * 0.08)
			T_TUFT:
				Woolly.draw_prop(_deco, "leaves", foot, 0.9, Color.WHITE, sin(_time * 1.6 + ph) * 0.06)
			T_SPIKES:
				Woolly.draw_prop(_deco, "spikes", foot, 1.0)
			T_SIGN:
				Woolly.draw_prop(_deco, "sign", foot, 1.2, Color.WHITE, sin(_time * 1.5) * 0.03)
			T_FIREWALL:
				var top := not _fire_walls.has(cell - Vector2i(0, 1))
				if top and not _solid_tile(cell.x, cell.y - 1):
					Woolly.draw_prop(_deco, "fire_top", foot - Vector2(0, 15), 1.0 + sin(_time * 11.0 + ph) * 0.10, Color(1.05, 1.05, 1.0), sin(_time * 7.0 + ph) * 0.14)
				_deco.draw_texture_rect(Woolly.tex("fire"), Rect2(foot.x - 9.57 + sin(_time * 8.0 + ph) * 0.5, foot.y - 17.2, 19.14, 18.4), false, Color(1, 1, 1).lerp(Color(1.25, 1.15, 1.0), 0.5 + 0.5 * sin(_time * 9.0 + ph)))
			T_VINEWALL:
				_deco.draw_texture_rect(Woolly.tex("vines"), Rect2(foot.x - 9.57, foot.y - 17.2, 19.14, 18.4), false)
				if not _vine_walls.has(cell - Vector2i(0, 1)) and not _solid_tile(cell.x, cell.y - 1):
					Woolly.draw_prop(_deco, "leaves", foot - Vector2(0, 14), 0.8, Color.WHITE, sin(_time * 1.6 + ph) * 0.05)


func _icon(ci: CanvasItem, n: String, r: Rect2) -> void:
	ci.texture_filter = Woolly.LINEAR
	ci.draw_texture_rect(Woolly.tex("ui_" + n), r, false)


func _draw_hud() -> void:
	_hud.texture_filter = Woolly.LINEAR
	_hud.draw_texture_rect_region(Woolly.tex("bone"), Rect2(1 - edge_l, 0.5, 17, 17), Rect2(0, 0, 96, 96))
	PixelFont.draw_text(_hud, "x%d" % bones, Vector2(18 - edge_l, 5.5), Color.WHITE, true, 9)
	if bonus == "" and current_level < MAIN_COUNT:
		var hm: int = hearts.get(current_level, 0)
		for k in 3:
			_hud.draw_texture_rect(Woolly.tex("heart"), Rect2(44 + k * 13 - edge_l, 2.5, 13, 13), false, Color.WHITE if hm >> k & 1 else Color(0.05, 0.02, 0.10, 0.42))
	_icon(_hud, "sound" if sound_on else "mute", Rect2(142 + edge_r, 1.5, 16, 16))
	if not _has_touch() or _pad:      # phones have the Start button
		_icon(_hud, "pause", Rect2(122 + edge_r, 1.5, 16, 16))
	if _build_label_t > 0.0:
		PixelFont.draw_text(_hud, "BUILD " + build_id, Vector2(3 - edge_l, 136), Color(1, 1, 1, 0.85), true, 5)
	if _banner_t > 0.0 and _banner != "":
		var w := maxf(PixelFont.width(_banner) * 11.0 / 7.0, PixelFont.width(_banner_sub) * 6.0 / 7.0) + 16.0
		var h := 29.0 if _banner_sub != "" else 19.0
		Woolly.panel(_hud, Rect2(VIEW.x / 2.0 - w / 2.0, 22, w, h), Color(0.80, 0.26, 0.24))
		PixelFont.draw_centered(_hud, _banner, VIEW.x / 2.0, 28, Color(1.0, 0.90, 0.45), 11)
		if _banner_sub != "":
			PixelFont.draw_centered(_hud, _banner_sub, VIEW.x / 2.0, 40, Color.WHITE, 6)


func _draw_panel() -> void:
	var top := VIEW.y
	var h := view_h - top
	Woolly.panel(_panel, Rect2(-2, top, VIEW.x + 4, h + 60), Color(0.36, 0.27, 0.48), Color(1, 0.96, 0.86, 0.0), 0.0)
	_panel.draw_rect(Rect2(0, top, VIEW.x, 1.2), Color(0.20, 0.13, 0.28))
	for i in 40:
		_panel.draw_line(Vector2(i * 4 + 0.8, top + 4), Vector2(i * 4 + 3.2, top + 4), Color(1, 0.96, 0.86, 0.8), 0.7, true)
	var dim := Color(0.86, 0.80, 0.95)
	if _pad:
		PixelFont.draw_centered(_panel, "CONTROLLER CONNECTED", 80, top + h * 0.36, Color(1.0, 0.86, 0.36), 9)
		PixelFont.draw_centered(_panel, "TURN YOUR PHONE SIDEWAYS FOR FULL SCREEN", 80, top + h * 0.46, dim, 6)
	elif _has_touch():
		var c := top + h * 0.40
		for l in [["HIT", 120.0, c + 40.0], ["JUMP", 146.0, c + 17.0], ["SWAP", 95.0, c + 17.0], ["BUDDY", 120.0, c - 45.0]]:
			PixelFont.draw_centered(_panel, l[0], l[1], l[2], dim, 6)
	else:
		PixelFont.draw_centered(_panel, "Z JUMP  X HIT  C SWAP  V BUDDY", 80, top + h * 0.4, dim, 6)
	PixelFont.draw_centered(_panel, "TIGEY'S ADVENTURE" + ("  " + build_id if build_id != "" else ""), 80, view_h - 17, dim, 5)
