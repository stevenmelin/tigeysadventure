extends Node2D
## Full-screen overlays that freeze the game:
## - TITLE SCREEN (at game start)
## - CHARACTER SELECT: pick 1 Short-Range + 1 Long-Range buddy
## - WORLD MAP (World 1: 1-1 through 1-4 Finish Signs, 1-5 Boss)
## - PAUSE MENU (II button, Esc/Tab, gamepad Start, or leaving the web app)
## - BONE SHOP (tap the bone counter, P / Enter, or from the pause menu)

const PixelFont := preload("res://scripts/pixel_font.gd")
const HeroScript := preload("res://scripts/player.gd")
const Woolly := preload("res://scripts/woolly.gd")
const Fluffy := preload("res://scripts/fluffy.gd")
const BoardScript := preload("res://scripts/board.gd")

# Order MUST match SHOP_ICONS in tools/make_art.py (icon frame = index)
const ITEMS := [
	{"id": "zap", "name": "ZAP BALL", "who": "LONG RANGE", "desc": "SHOCK SPIT - 2X DAMAGE", "cost": 4},
	{"id": "flame", "name": "FLAME PUNCH", "who": "SHORT RANGE", "desc": "FIRE FIST - 2X DAMAGE", "cost": 4},
	{"id": "shield", "name": "SHIELD", "who": "BOTH", "desc": "EACH BUDDY TAKES 2 HITS", "cost": 6},
]
const CARD_Y := [22, 56, 90]
const CARD_H := 30
const CLOSE_RECT := Rect2(126, 125, 28, 14)
const MENU := ["RESUME", "WORLD MAP", "BONE SHOP", "BOARD GAME", "CHANGE FILE", "SOUND", "RESTART LEVEL"]
const MENU_Y := 26
const MENU_H := 12
const START_RECT := Rect2(42, 122, 76, 18)
const PLAY_RECT := Rect2(102, 121, 54, 19)

const MAP_NODES := [
	{"idx": 0, "code": "1-1", "name": "RAINFOREST", "pos": Vector2(22, 84), "boss": false},
	{"idx": 1, "code": "1-2", "name": "WATERFALL CLIMB", "pos": Vector2(52, 64), "boss": false},
	{"idx": 2, "code": "1-3", "name": "VINE CANOPY", "pos": Vector2(82, 82), "boss": false},
	{"idx": 3, "code": "1-4", "name": "SNOWY RIDGE", "pos": Vector2(110, 58), "boss": false},
	{"idx": 4, "code": "1-5", "name": "BIG TEDDY LAIR", "pos": Vector2(138, 40), "boss": true},
	{"idx": 5, "code": "2-1", "name": "LILY POND", "pos": Vector2(36, 80), "boss": false},
	{"idx": 6, "code": "2-2", "name": "QUACKERS SWAMP", "pos": Vector2(118, 50), "boss": true},
	# secret levels: only on the map once their heart gate has been used
	{"idx": 7, "code": "1-A", "name": "COTTON CLOUD HOP", "pos": Vector2(38, 104), "boss": false, "from": 0},
	{"idx": 8, "code": "1-B", "name": "PILLOW FORT", "pos": Vector2(76, 36), "boss": false, "from": 1},
	{"idx": 9, "code": "1-C", "name": "LEAFY DROP", "pos": Vector2(104, 100), "boss": false, "from": 2},
	{"idx": 10, "code": "1-D", "name": "BUTTON CAVERN", "pos": Vector2(142, 78), "boss": false, "from": 3},
	{"idx": 12, "code": "1-P", "name": "TREEHOUSE PARK", "pos": Vector2(20, 44), "boss": false, "from": 0},
	{"idx": 11, "code": "2-A", "name": "MOONLIT LILIES", "pos": Vector2(72, 104), "boss": false, "from": 5},
]

var main: Node
var mode := "none"     # none / title / files / name / board / select / map / pause / shop
var _sel := 0
var _armed := -1
## Start Screen: CONTINUE keeps cleared levels / bones / upgrades; NEW GAME wipes them (press twice if a save exists).
const TITLE_BTNS := [Rect2(7, 113, 71, 12), Rect2(82, 113, 71, 12), Rect2(7, 127, 71, 12), Rect2(82, 127, 71, 12)]   # Continue, New Game, Files, Board game
var _board: Node2D
var _board_from := "title"
const FILE_Y := 19
const FILE_STEP := 21
const BUDDY_ORDER := ["tigey", "ellie", "tangle", "dozey", "pan", "dino", "froggy"]      # cells of ui_buddies.png
const KEY_ROWS := ["ABCDEFGHIJ", "KLMNOPQRST", "UVWXYZ!?&'", "0123456789"]
const KEY_AT := Vector2(4, 48)
const KEY_SIZE := Vector2(15.2, 17)
const KEY_BIG := [Rect2(4, 119, 60, 17), Rect2(67, 119, 36, 17), Rect2(106, 119, 50, 17)]      # SPACE, ERASE, DONE
var _name := ""
var _name_slot := 1
var _name_new := false      # a new player is naming an empty file: DONE also starts it
var _typed := 0.0           # a real keyboard is typing: its letters are not game buttons
var _files: Array = []
var _files_from := "title"
const HUDDLE := [["dozey", 20, 108, false, 1.45], ["pan", 60, 107, false, 1.42], ["froggy", 100, 107, true, 1.42], ["dino", 141, 108, true, 1.45],
	["tangle", 40, 109.5, false, 1.50], ["tigey", 80, 110, false, 1.62], ["ellie", 121, 109.5, true, 1.50]]


func _open_board(from: String) -> void:
	_board_from = from
	mode = "board"
	_msg = ""
	if from == "pause":
		main.pause_music(false)
	_board.open()
	queue_redraw()


func _board_closed() -> void:
	mode = _board_from
	_sel = 3 if mode == "title" else MENU.find("BOARD GAME")
	_opened_t = 0.25
	if mode == "pause":
		main.pause_music(true)
	queue_redraw()


func _open_files(from: String) -> void:
	_files_from = from
	if from == "pause":
		main.save_progress()
	_files = [{}]
	for n in range(1, main.SLOTS + 1):
		_files.append(main.slot_info(n))
	mode = "files"
	_sel = main.slot - 1
	_armed = -1
	_msg = ""
	_opened_t = 0.2
	queue_redraw()


func _files_back() -> void:
	mode = _files_from
	_sel = 2 if mode == "title" else MENU.find("CHANGE FILE")
	_opened_t = 0.2
	queue_redraw()


func _open_name(i: int) -> void:
	_name_slot = i + 1
	_name = _files[i + 1].get("name", "")
	_name_new = _files[i + 1].is_empty()
	mode = "name"
	_sel = 0 if _name == "" else 42
	_opened_t = 0.2
	main.play_sfx("swap")
	queue_redraw()


## Keys 0..39 are the letters, then SPACE, ERASE, DONE.
func _press_key(k: int) -> void:
	_sel = k
	if k == 42:
		_name_done()
		return
	if k == 41:
		main.play_sfx("clink")
		_name = _name.left(-1)
	else:
		_type(" " if k == 40 else KEY_ROWS[k / 10][k % 10])
	queue_redraw()


func _type(c: String) -> void:
	if _name.length() >= main.NAME_MAX or (c == " " and (_name == "" or _name.ends_with(" "))):
		main.play_sfx("clink")
		return
	_name += c
	main.play_sfx("bubble")
	queue_redraw()


func _name_done() -> void:
	main.set_slot_name(_name_slot, _name.strip_edges())
	main.play_sfx("buddy_join")
	if _name_new and _name_slot != main.slot:
		main.use_slot(_name_slot)
		return
	_open_files(_files_from)
	_sel = _name_slot - 1


func _move_key(dx: int, dy: int) -> void:
	var row: int = _sel / 10 if _sel < 40 else 4
	var col: int = _sel % 10 if _sel < 40 else [1, 5, 8][_sel - 40]
	if dy != 0:
		row = posmod(row + dy, 5)
	elif row == 4:
		col = [1, 5, 8][posmod(_sel - 40 + dx, 3)]
	else:
		col = posmod(col + dx, 10)
	_sel = row * 10 + col if row < 4 else 40 + (0 if col < 4 else (1 if col < 7 else 2))
	main.play_sfx("swap")
	queue_redraw()


## A real keyboard can type too (computer, or one connected to a tablet).
func _name_key(event: InputEventKey) -> void:
	get_viewport().set_input_as_handled()
	if not event.pressed:
		return
	if event.keycode == KEY_BACKSPACE:
		_press_key(41)
	elif event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		_name_done()
	elif event.keycode == KEY_ESCAPE:
		_open_files(_files_from)
	elif event.unicode >= 32:
		_typed = 0.12
		var c := char(event.unicode).to_upper()
		if c == " " or Fluffy.CHARS.contains(c):
			_type(c)


func _pick_file(i: int) -> void:
	if _files[i + 1].is_empty() and _files[i + 1].get("name", "") == "" and i + 1 != main.slot:
		_open_name(i)      # new player: first, what is your name?
		return
	main.play_sfx("buddy_join")
	if i + 1 == main.slot:
		_files_back()
	else:
		main.use_slot(i + 1)


func _title_choose(i: int) -> void:
	if i == 2:
		main.play_sfx("swap")
		_open_files("title")
		return
	if i == 3:
		main.play_sfx("swap")
		_open_board("title")
		return
	if i == 1 and (main.cleared_levels.size() > 0 or main.hearts.size() > 0 or main.friends.size() > 0) and _armed != 1:
		_armed = 1
		_flash("AGAIN: ERASE %s?" % main.slot_label(main.slot))
		queue_redraw()
		return
	if i == 1:
		main.new_game()
	elif not main.resume.is_empty():      # back to the last checkpoint
		main.play_sfx("buddy_join")
		main.resume_run()
		close()
		return
	main.play_sfx("buddy_join")
	_armed = -1
	mode = "select"
	_opened_t = 0.2
	queue_redraw()
var _msg := ""
var _msg_t := 0.0
var _opened_t := 0.0
var _short_idx := 0
var _long_idx := 0
var _select_row := 0
var _map_idx := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_board = BoardScript.new()
	_board.main = main
	add_child(_board)
	_board.closed.connect(_board_closed)


func open(m: String) -> void:
	if mode == "shop" and m == "pause":
		return
	mode = m
	_sel = 0
	_armed = -1
	_msg = ""
	_opened_t = 0.25
	if m == "select":
		_short_idx = maxi(HeroScript.SHORT_RANGE.find(main.selected_short), 0)
		_long_idx = maxi(HeroScript.LONG_RANGE.find(main.selected_long), 0)
		_select_row = 0
	elif m == "map":
		_map_idx = _node_for(main.current_level)
	visible = true
	get_tree().paused = true
	if m == "pause":
		main.pause_music(true)
	queue_redraw()


func close() -> void:
	mode = "none"
	visible = false
	get_tree().paused = false
	main.pause_music(false)
	main.on_overlay_closed()


func is_open() -> bool:
	return mode != "none"


func _confirm_select() -> void:
	var s: String = HeroScript.SHORT_RANGE[_short_idx]
	var l: String = HeroScript.LONG_RANGE[_long_idx]
	if not main.is_friend(s) or not main.is_friend(l):
		_flash("FIND THIS FRIEND FIRST!")
		main.play_sfx("clink")
		return
	main.apply_character_selection(s, l)
	mode = "map"
	_map_idx = _node_for(main.current_level)
	_opened_t = 0.2
	queue_redraw()


func _node_for(level: int) -> int:
	return level if level < MAP_NODES.size() and _on_map(level) else 0


func _on_map(i: int) -> bool:
	return i < main.MAIN_COUNT or main.is_level_unlocked(i)


func _step_map(d: int) -> void:
	_map_idx = posmod(_map_idx + d, MAP_NODES.size())
	while not _on_map(_map_idx):
		_map_idx = posmod(_map_idx + d, MAP_NODES.size())


func _enter_map_level(idx: int) -> void:
	if not main.is_level_unlocked(idx):
		main.play_sfx("clink")
		_flash("BEAT THE LAST LEVEL FIRST")
		return
	main.start_level(idx)
	close()


func _next() -> bool:
	return Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("move_down")


func _prev() -> bool:
	return Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_up")


func _process(delta: float) -> void:
	main._sync_buttons()
	if mode == "none" or mode == "board":
		return
	_opened_t = maxf(_opened_t - delta, 0.0)
	if mode == "map":
		_update_walk(delta)
	if mode in ["title", "select", "map", "name"]:
		queue_redraw()   # the toys keep moving
	if _msg_t > 0.0:
		_msg_t -= delta
		if _msg_t <= 0.0:
			_msg = ""
			queue_redraw()
	if _opened_t > 0.0:
		return
	if mode == "title":
		if _next() or _prev():
			_sel = posmod(_sel + (1 if _next() else -1), 4)
			_armed = -1
			main.play_sfx("swap")
			queue_redraw()
		elif Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("pause"):
			_title_choose(_sel)
		return
	if mode == "name":
		_typed = maxf(_typed - delta, 0.0)
		if _typed > 0.0:
			return
		var dx := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
		var dy := int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up"))
		if dx != 0 or dy != 0:
			_move_key(dx, dy)
		elif Input.is_action_just_pressed("jump"):
			_press_key(_sel)
		elif Input.is_action_just_pressed("attack"):
			_press_key(41)
		elif Input.is_action_just_pressed("pause"):
			_name_done()
		return
	if mode == "files":
		if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("swap"):
			_open_name(_sel)
		elif _next() or _prev():
			_select(posmod(_sel + (1 if _next() else -1), main.SLOTS))
			main.play_sfx("swap")
		elif Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("pause"):
			_pick_file(_sel)
		elif Input.is_action_just_pressed("attack"):
			_files_back()
		return
	if mode == "select":
		if Input.is_action_just_pressed("move_right"):
			if _select_row == 0:
				_short_idx = (_short_idx + 1) % HeroScript.SHORT_RANGE.size()
			else:
				_long_idx = (_long_idx + 1) % HeroScript.LONG_RANGE.size()
			queue_redraw()
		elif Input.is_action_just_pressed("move_left"):
			if _select_row == 0:
				_short_idx = (_short_idx + HeroScript.SHORT_RANGE.size() - 1) % HeroScript.SHORT_RANGE.size()
			else:
				_long_idx = (_long_idx + HeroScript.LONG_RANGE.size() - 1) % HeroScript.LONG_RANGE.size()
			queue_redraw()
		elif Input.is_action_just_pressed("swap") or Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down"):
			_select_row = 1 - _select_row
			queue_redraw()
		elif Input.is_action_just_pressed("jump"):
			if _select_row == 0:
				_select_row = 1
				queue_redraw()
			else:
				_confirm_select()
		elif Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("pause"):
			_confirm_select()
		return
	if mode == "map":
		if _next():
			_step_map(1)
			queue_redraw()
		elif _prev():
			_step_map(-1)
			queue_redraw()
		elif Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("pause"):
			_enter_map_level(_map_idx)
		elif Input.is_action_just_pressed("swap"):      # X / Select: pick other buddies
			mode = "select"
			_opened_t = 0.2
			queue_redraw()
		return
	if mode == "pause":
		if _next():
			_select((_sel + 1) % MENU.size())
		elif _prev():
			_select((_sel + MENU.size() - 1) % MENU.size())
		elif Input.is_action_just_pressed("jump"):
			_menu_pick(_sel, false)
		elif Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("pause"):
			close()
		return
	if _next():
		_select((_sel + 1) % ITEMS.size())
	elif _prev():
		_select((_sel + ITEMS.size() - 1) % ITEMS.size())
	elif Input.is_action_just_pressed("jump"):
		_buy(_sel)
	elif Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("shop") or Input.is_action_just_pressed("pause"):
		close()


func _input(event: InputEvent) -> void:
	if mode == "name" and event is InputEventKey and not event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		_name_key(event)
		return
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return      # every touch also arrives as a pretend mouse click: one tap, one press
	if mode == "none" or _opened_t > 0.0:
		return
	var at = null
	if event is InputEventScreenTouch and event.pressed:
		at = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		at = event.position
	if at == null:
		return
	if at.y > main.VIEW.y:
		return      # the phone's button panel: let the D-pad drive the menus
	at.x -= main.ui_dx
	get_viewport().set_input_as_handled()
	if mode == "board":
		_board.tap(at)
		return
	if mode == "title":
		for i in 4:
			if TITLE_BTNS[i].has_point(at):
				_sel = i
				_title_choose(i)
				return
		return
	if mode == "name":
		for k in 3:
			if KEY_BIG[k].grow(1.5).has_point(at):
				_press_key(40 + k)
				return
		var c := Vector2i(((at - KEY_AT) / KEY_SIZE).floor())
		if at.x >= KEY_AT.x and at.y >= KEY_AT.y and c.x < 10 and c.y < 4:
			_press_key(c.y * 10 + c.x)
		return
	if mode == "files":
		for i in main.SLOTS:
			if Rect2(131, FILE_Y + i * FILE_STEP, 25, FILE_STEP).has_point(at):
				_open_name(i)
				return
			if Rect2(4, FILE_Y + i * FILE_STEP, 152, FILE_STEP).has_point(at):
				_pick_file(i)
				return
		if Rect2(110, 124, 50, 20).has_point(at):
			_files_back()
		return
	if mode == "select":
		for i in HeroScript.SHORT_RANGE.size():
			if Rect2(6 + i * 37, 27, 35, 39).has_point(at):
				_short_idx = i
				_select_row = 0
				queue_redraw()
				return
		for i in HeroScript.LONG_RANGE.size():
			if Rect2(6 + i * 50, 78, 47, 39).has_point(at):
				_long_idx = i
				_select_row = 1
				queue_redraw()
				return
		if START_RECT.has_point(at):
			_confirm_select()
		return
	if mode == "map":
		if Rect2(112, 0, 48, 18).has_point(at):   # world switch tab
			_map_idx = 5 if MAP_NODES[_map_idx].code.begins_with("1") else 0
			queue_redraw()
			return
		for n in MAP_NODES:
			if n.code.substr(0, 1) != MAP_NODES[_map_idx].code.substr(0, 1) or not _on_map(n.idx):
				continue
			if Rect2(n.pos - Vector2(14, 14), Vector2(28, 28)).has_point(at):
				if _map_idx == n.idx:
					_enter_map_level(n.idx)
				else:
					_map_idx = n.idx
					queue_redraw()
				return
		if PLAY_RECT.has_point(at):
			_enter_map_level(_map_idx)
		return
	if mode == "pause":
		for i in MENU.size():
			if Rect2(24, MENU_Y - 1 + i * (MENU_H + 3), 112, MENU_H + 3).has_point(at):
				_select(i)
				_menu_pick(i, true)
				return
		return
	if CLOSE_RECT.grow(3).has_point(at):
		close()
		return
	for i in ITEMS.size():
		if Rect2(8, CARD_Y[i], 144, CARD_H).has_point(at):
			if _armed == i:
				_buy(i)
			else:
				_select(i)
				_armed = i
				_flash("TAP AGAIN TO BUY")
			return


func _menu_pick(i: int, _touch: bool) -> void:
	match MENU[i]:
		"RESUME":
			close()
		"WORLD MAP":
			mode = "map"
			_map_idx = _node_for(main.current_level)
			_armed = -1
			_msg = ""
			main.pause_music(false)
			queue_redraw()
		"BONE SHOP":
			mode = "shop"
			_sel = 0
			_armed = -1
			_msg = ""
			main.pause_music(false)
			queue_redraw()
		"BOARD GAME":
			_open_board("pause")
		"CHANGE FILE":
			_open_files("pause")
		"SOUND":
			main.toggle_sound()
			queue_redraw()
		"RESTART LEVEL":
			if _armed == i:
				main.restart_level()
			else:
				_armed = i
				_flash("PRESS AGAIN TO RESTART - BONES RESET")


func _select(i: int) -> void:
	_sel = i
	queue_redraw()


func _flash(text: String) -> void:
	_msg = text
	_msg_t = 1.6
	queue_redraw()


func _buy(i: int) -> void:
	var item: Dictionary = ITEMS[i]
	var result: String = main.shop_buy(item.id, item.cost)
	match result:
		"ok":
			_flash("GOT " + item.name + "!")
			_armed = -1
		"owned":
			_flash("ALREADY OWNED")
		"poor":
			_flash("NEED %d BONES" % item.cost)
		_:
			push_error("shop_buy returned '%s' for %s" % [result, item.id])
	queue_redraw()


const SHADE := Color(0.02, 0.01, 0.05)      # friends you have not met yet
const CREAM := Color(1.0, 0.96, 0.86)
const GOLD := Color(1.0, 0.86, 0.36)
const DIM := Color(0.80, 0.74, 0.86)
const F_GREEN := Color(0.27, 0.58, 0.28)
const F_RED := Color(0.80, 0.27, 0.24)
const F_BLUE := Color(0.24, 0.48, 0.74)
const F_PLUM := Color(0.40, 0.30, 0.52)
const F_GRAY := Color(0.46, 0.43, 0.52)


func _btn(r: Rect2, label: String, on: bool, col := F_BLUE, size := 7) -> void:
	Woolly.panel(self, r.grow(0.8) if on else r, F_GREEN if on else col, GOLD if on else Color(CREAM, 0.7))
	PixelFont.draw_centered(self, label, r.get_center().x, r.get_center().y - 2.7, Color.WHITE, size)


func _t() -> float:
	return Time.get_ticks_msec() / 1000.0


## The knitted jungle, used behind the title and character select.
func _scene(ground_y: float) -> void:
	texture_filter = Woolly.LINEAR
	var x0: float = -main.ui_dx
	var wd: float = main.VIEW.x + main.ui_dx * 2.0
	for l in [["sky", 3.0], ["far", 5.0], ["mid", 9.0]]:
		var t := Woolly.tex(l[0])
		var w := 256.934 * 1.12
		var off := fmod(_t() * l[1], w)
		for i in 3:
			draw_texture_rect(t, Rect2(x0 - off + i * w, -14, w + 0.1, w * t.get_height() / t.get_width()), false)
		if l[0] == "sky":      # cotton clouds
			for i in 7:
				var ct := Woolly.tex("cloud%d" % (i % 3))
				var cs: Vector2 = ct.get_size() * Woolly.PX * [0.9, 0.6, 0.75][i % 3]
				draw_texture_rect(ct, Rect2(Vector2(x0 - 50.0 + fposmod(i * 67.0 + _t() * (2.0 + i % 3), wd + 100.0), 14.0 + fposmod(i * 41.0, 62.0)) - cs / 2.0, cs), false)
	var fill := Woolly.tex("fl_jungle_fill")
	var top := Woolly.tex("fl_jungle_top")
	var gh: float = main.VIEW.y - ground_y      # stop at the edge of the phone's button panel
	for i in ceili(wd / 256.0) + 1:
		draw_texture_rect_region(fill, Rect2(x0 + i * 256.0, ground_y, 256.05, gh), Rect2(0, 0, 1792, gh * 7.0))
	for i in ceili(wd / 256.0) + 1:
		draw_texture_rect(top, Rect2(x0 + i * 256.0, ground_y - 9.6, 256.05, 25.6), false)


func _draw() -> void:
	if mode == "none" or mode == "board":
		return
	texture_filter = Woolly.LINEAR
	var h: float = main.VIEW.y
	if mode == "title" or mode == "select":
		_scene(108 if mode == "title" else 116)
	else:
		draw_rect(Rect2(-main.ui_dx, 0, main.VIEW.x + main.ui_dx * 2.0, h), Color(0.14, 0.08, 0.20, 0.72 if mode != "map" else 1.0))
	match mode:
		"title": _draw_title()
		"select": _draw_select()
		"files": _draw_files()
		"name": _draw_name()
		"map": _draw_map()
		"pause": _draw_pause()
		"shop": _draw_shop()


func _draw_title() -> void:
	var f := int(_t() * 9.0)
	for i in HUDDLE.size():
		var m: Array = HUDDLE[i]
		draw_set_transform(Vector2(m[1], m[2] - 0.5), 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, 7.5 * m[4], Color(0.05, 0.02, 0.12, 0.25))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var known: bool = main.is_friend(m[0])
		var cheer := known and fmod(_t() + i * 1.3, 9.1) < 1.6
		Woolly.draw_toy(self, "pose_" + m[0], "cheer" if cheer else "idle", int(_t() * 13.0) if cheer else f + i * 3, Vector2(m[1], m[2]), m[4], m[3], Color.WHITE if known else SHADE)
	var logo := Woolly.tex("ui_logo")
	var w := 124.0 * (1.0 + 0.012 * sin(_t() * 1.8))
	var lh := w * logo.get_height() / logo.get_width()
	draw_texture_rect(logo, Rect2(80 - w / 2.0, 31 - lh / 2.0, w, lh), false)
	var labels := ["CONTINUE", "NEW GAME", "FILE %d" % main.slot, "BOARD GAME"]
	for i in 4:
		var named: bool = i == 2 and main.file_name != ""
		_btn(TITLE_BTNS[i], "" if named else labels[i], i == _sel, [F_BLUE, F_RED, F_PLUM, Color(0.86, 0.50, 0.16)][i], 8)
		if named:
			Fluffy.draw(self, main.file_name, TITLE_BTNS[i].get_center(), 7.0, 62.0)
	if _msg != "":
		Woolly.panel(self, Rect2(20, 58, 120, 14), F_RED)
		PixelFont.draw_centered(self, _msg, 80, 62.3, Color.WHITE, 7)
	if main.build_id != "":
		PixelFont.draw_text(self, main.build_id + ("  RESTARTED AT " + main.crash_note if main.crash_note != "" else ""), Vector2(3 - main.ui_dx, 139.8), Color(1, 1, 1, 0.7), true, 4)


## Five save files, one for each player: number, friends found, levels cleared, hearts.
func _draw_files() -> void:
	Woolly.panel(self, Rect2(34, 2, 92, 14), F_RED)
	PixelFont.draw_centered(self, "WHO IS PLAYING?", 80, 6.0, Color.WHITE, 8)
	var sheet := Woolly.tex("ui_buddies")
	for i in main.SLOTS:
		var r := Rect2(5, FILE_Y + i * FILE_STEP, 150, FILE_STEP - 3)
		var on: bool = i == _sel
		var mid := r.get_center().y
		Woolly.panel(self, r.grow(0.8) if on else r, F_GREEN if on else (F_BLUE if i + 1 == main.slot else F_PLUM), GOLD if on else Color(CREAM, 0.6))
		var info: Dictionary = _files[i + 1]
		var named: String = info.get("name", "")
		_btn(Rect2(133, r.position.y + 2.5, 19, r.size.y - 5), "NAME", false, Color(0.86, 0.50, 0.16), 5)
		if info.is_empty():
			PixelFont.draw_text(self, "FILE %d" % (i + 1), Vector2(11, mid - 3.2), Color.WHITE, true, 8)
			PixelFont.draw_centered(self, "NEW PLAYER", 92, mid - 2.6, CREAM, 6)
			continue
		if named != "":
			Fluffy.draw(self, named, Vector2(10, mid - 4.3), 6.2, 98.0, 0.0)
		else:
			PixelFont.draw_text(self, "FILE %d" % (i + 1), Vector2(10, mid - 7.0), Color.WHITE, true, 8)
		for k in BUDDY_ORDER.size():
			draw_texture_rect_region(sheet, Rect2(9 + k * 10.5, mid - 0.9, 9, 9), Rect2(k * 128, 0, 128, 128), Color.WHITE if BUDDY_ORDER[k] in info.friends else SHADE)
		draw_texture_rect(Woolly.tex("flag"), Rect2(111, mid - 8.4, 8, 8), false)
		draw_texture_rect(Woolly.tex("heart"), Rect2(111, mid + 0.4, 8, 8), false)
		PixelFont.draw_text(self, "%d" % info.cleared, Vector2(120.5, mid - 7.0), CREAM, true, 6)
		PixelFont.draw_text(self, "%d" % info.hearts, Vector2(120.5, mid + 1.6), CREAM, true, 6)
	_btn(Rect2(116, 127, 38, 13), "BACK", false, F_GRAY, 7)
	PixelFont.draw_text(self, "TAP NAME TO CHANGE A NAME", Vector2(7, 131), CREAM, true, 5)


## The fluffy keyboard.
func _draw_name() -> void:
	Woolly.panel(self, Rect2(26, 2, 108, 13), F_RED)
	PixelFont.draw_centered(self, "WHAT IS YOUR NAME?" if _name_new else "NAME FILE %d" % _name_slot, 80, 5.4, Color.WHITE, 8)
	Woolly.panel(self, Rect2(4, 18, 152, 26), Color(0.30, 0.20, 0.42), GOLD)
	var end := 80.0
	if _name == "":
		PixelFont.draw_centered(self, "TAP THE LETTERS", 80, 28, Color(CREAM, 0.45), 8)
	else:
		end = Fluffy.draw(self, _name, Vector2(80, 30), 14.0, 138.0, 0.5, _t() * 3.0 + 0.01) + (2.5 if _name.ends_with(" ") else 0.0)
	if fmod(_t(), 1.0) < 0.6 and _name.length() < main.NAME_MAX and _name != "":
		draw_rect(Rect2(end + 1.0, 24, 1.2, 12), GOLD)
	PixelFont.draw_text(self, "%d/%d" % [_name.length(), main.NAME_MAX], Vector2(136, 38), GOLD if _name.length() < main.NAME_MAX else Color(1.0, 0.5, 0.45), true, 5)
	for k in 40:
		var r := Rect2(KEY_AT + Vector2(k % 10, k / 10) * KEY_SIZE, KEY_SIZE).grow(-0.7)
		var on := k == _sel
		Woolly.panel(self, r, [F_BLUE, F_PLUM][(k + k / 10) % 2] if not on else F_GREEN, GOLD if on else Color(CREAM, 0.35), 1.2)
		Fluffy.glyph(self, KEY_ROWS[k / 10][k % 10], r.get_center(), 9.6 if on else 8.6, Fluffy.RAINBOW[(k + k / 10 * 3) % Fluffy.RAINBOW.size()])
	_btn(KEY_BIG[0], "SPACE", _sel == 40, F_BLUE, 8)
	_btn(KEY_BIG[1], "ERASE", _sel == 41, F_RED, 8)
	_btn(KEY_BIG[2], "DONE!", _sel == 42, Color(0.22, 0.54, 0.26), 9)


func _card(r: Rect2, cid: String, on: bool, row_on: bool) -> void:
	Woolly.panel(self, r.grow(1.0) if on else r, (F_GREEN if row_on else F_BLUE) if on else F_PLUM, GOLD if on else Color(CREAM, 0.45))
	var known: bool = main.is_friend(cid)
	Woolly.draw_toy(self, "pose_" + cid, "cheer" if on and known else "idle", int(_t() * (13.0 if on else 9.0)), Vector2(r.get_center().x, r.end.y - 8.0), 0.92, false, Color.WHITE if known else SHADE)
	PixelFont.draw_centered(self, cid if known else "???", r.get_center().x, r.end.y - 7.6, GOLD if on else CREAM, 6)


func _draw_select() -> void:
	Woolly.panel(self, Rect2(34, 2, 92, 13), F_RED)
	PixelFont.draw_centered(self, "CHOOSE 2 BUDDIES", 80, 5.6, Color.WHITE, 8)
	PixelFont.draw_centered(self, "SHORT RANGE: PUNCH!", 80, 18.5, GOLD if _select_row == 0 else CREAM)
	for i in HeroScript.SHORT_RANGE.size():
		_card(Rect2(6 + i * 37, 27, 35, 39), HeroScript.SHORT_RANGE[i], i == _short_idx, _select_row == 0)
	PixelFont.draw_centered(self, "LONG RANGE: SPIT & THROW!", 80, 69.5, GOLD if _select_row == 1 else CREAM)
	for i in HeroScript.LONG_RANGE.size():
		_card(Rect2(6 + i * 50, 78, 47, 39), HeroScript.LONG_RANGE[i], i == _long_idx, _select_row == 1)
	if _msg != "":
		Woolly.panel(self, Rect2(20, 121, 120, 20), F_RED)
		PixelFont.draw_centered(self, _msg, 80, 128, Color.WHITE, 8)
	else:
		_btn(START_RECT, "WORLD MAP", true, F_GREEN, 8)


## World map: the leader walks between the buttons, seen from the front, side and back.
var _walk := Vector2.INF
var _walk_dir := "front"
var _walk_flip := false


func _update_walk(delta: float) -> void:
	var goal: Vector2 = MAP_NODES[_map_idx].pos
	if _walk == Vector2.INF or _walk_world != MAP_NODES[_map_idx].code[0]:
		_walk = goal
		_walk_world = MAP_NODES[_map_idx].code[0]
	var d := goal - _walk
	if d.length() < 0.6:
		_walk = goal
		_walk_dir = "front"
		return
	_walk += d.normalized() * minf(62.0 * delta, d.length())
	_walk_flip = d.x < 0.0
	_walk_dir = "side" if absf(d.x) > absf(d.y) * 1.15 else ("back" if d.y < 0.0 else "front")


var _walk_world := ""


func _draw_map() -> void:
	var wcur: String = MAP_NODES[_map_idx].code[0]
	var quilt := Woolly.tex("ui_map" + wcur)
	draw_texture_rect(quilt, Rect2(0, 18, 160, 100), false)
	if main.ui_dx > 0.0:   # widescreen: the quilt carries on past both edges
		var dx: float = main.ui_dx
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))      # mirrored, so the squares line up at the seam
		draw_texture_rect_region(quilt, Rect2(0, 18, dx, 100), Rect2(0, 0, dx * 7.0, 700), Color(0.55, 0.52, 0.62))
		draw_set_transform(Vector2(320, 0), 0.0, Vector2(-1, 1))
		draw_texture_rect_region(quilt, Rect2(160 - dx, 18, dx, 100), Rect2(1120 - dx * 7.0, 0, dx * 7.0, 700), Color(0.55, 0.52, 0.62))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for n in MAP_NODES:      # stitched paths to the secret levels
		if n.has("from") and n.code[0] == wcur and _on_map(n.idx):
			var a: Vector2 = MAP_NODES[n.from].pos
			var steps := int(a.distance_to(n.pos) / 4.0)
			for k in range(1, steps):
				if k % 2 == 1:
					draw_line(a.lerp(n.pos, k / float(steps)), a.lerp(n.pos, (k + 0.8) / steps), Color(1.0, 0.95, 0.75), 1.6, true)
			var hz := 15.0 + sin(_t() * 3.0)
			draw_texture_rect(Woolly.tex("heart"), Rect2(n.pos - Vector2(hz, hz) / 2.0, Vector2(hz, hz)), false)
	for n in MAP_NODES:
		if n.code[0] != wcur or not _on_map(n.idx):
			continue
		var unlocked: bool = main.is_level_unlocked(n.idx)
		if not unlocked:
			draw_circle(n.pos, 5.6, Color(0.25, 0.22, 0.32, 0.72), true, -1.0, true)
		elif main.cleared_levels.has(n.idx) and not n.has("from"):
			draw_circle(n.pos, 5.6, Color(0.30, 0.85, 0.35, 0.55), true, -1.0, true)
		if n.idx == _map_idx:
			draw_arc(n.pos, 7.4 + sin(_t() * 5.0) * 0.6, 0.0, TAU, 32, Color.WHITE, 1.1, true)
		PixelFont.draw_centered(self, n.code, n.pos.x, n.pos.y + 7.0, Color.WHITE if unlocked else DIM, 7)
	for n in MAP_NODES:
		if n.code[0] == wcur and n.idx < main.MAIN_COUNT and main.is_level_unlocked(n.idx):
			for k in 3:
				draw_texture_rect(Woolly.tex("heart"), Rect2(n.pos.x - 9.5 + k * 6.3, n.pos.y + 13.0, 6.2, 6.2), false, Color.WHITE if k < main.heart_count(n.idx) else Color(0.05, 0.02, 0.10, 0.45))
	if _walk != Vector2.INF:
		draw_set_transform(_walk + Vector2(0, -0.5), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 5.5, Color(0.05, 0.02, 0.12, 0.3))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		Woolly.draw_toy(self, "map_" + main.selected_short, _walk_dir, int(_t() * 9.0) if _walk_dir != "front" or _walk != MAP_NODES[_map_idx].pos else int(_t() * 2.0) * 2, _walk + Vector2(0, 1), 1.0, _walk_flip)
	var cur: Dictionary = MAP_NODES[_map_idx]
	var open_: bool = main.is_level_unlocked(cur.idx)
	Woolly.panel(self, Rect2(4, 2, 84, 14), F_PLUM)
	PixelFont.draw_centered(self, "WORLD %s" % wcur, 46, 6, GOLD, 8)
	_btn(Rect2(112, 2, 44, 14), "WORLD 2" if wcur == "1" else "WORLD 1", false, F_BLUE)
	Woolly.panel(self, Rect2(4, 121, 92, 19), F_PLUM)
	PixelFont.draw_centered(self, _msg if _msg != "" else cur.name, 50, 125, GOLD if _msg != "" or open_ else DIM, 7 if _msg == "" else 6)
	PixelFont.draw_centered(self, "LOCKED" if not open_ else ("BOSS LEVEL" if cur.boss else ("CLEARED" if main.cleared_levels.has(cur.idx) else (("PLAYGROUND" if cur.idx == main.PARK else "SECRET LEVEL") if cur.has("from") else "NEW!"))), 50, 132.5, CREAM, 5)
	_btn(PLAY_RECT, "PLAY!", open_, F_GRAY, 10)


func _draw_pause() -> void:
	Woolly.panel(self, Rect2(16, 6, 128, 125), F_PLUM)
	if main.file_name != "":
		PixelFont.draw_centered(self, "PAUSED", 80, 8.5, CREAM, 6)
		Fluffy.draw(self, main.file_name, Vector2(80, 19.5), 7.5, 112.0)
	else:
		PixelFont.draw_centered(self, "PAUSED - FILE %d" % main.slot, 80, 14, GOLD, 10)
	for i in MENU.size():
		var y: float = MENU_Y + i * (MENU_H + 3)
		var label: String = MENU[i]
		if label == "SOUND":
			label = "SOUND: " + ("ON" if main.sound_on else "OFF")
		_btn(Rect2(24, y, 112, MENU_H), label, i == _sel, F_RED if MENU[i] == "RESTART LEVEL" else F_BLUE, 8)
	var hint := "TAP TO CHOOSE" if DisplayServer.is_touchscreen_available() or main._force_touch() else "D-PAD  A CHOOSE  B RESUME"
	PixelFont.draw_centered(self, _msg if _msg != "" else hint, 80, 134, GOLD if _msg != "" else CREAM, 6)


func _draw_shop() -> void:
	Woolly.panel(self, Rect2(3, 2, 154, 17), F_RED)
	PixelFont.draw_text(self, "BONE SHOP", Vector2(9, 7.2), GOLD, true, 10)
	draw_texture_rect_region(Woolly.tex("bone"), Rect2(108, 2, 17, 17), Rect2(0, 0, 96, 96))
	PixelFont.draw_text(self, "x%d" % main.bones, Vector2(126, 7.5), Color.WHITE, true, 9)
	_btn(CLOSE_RECT, "DONE", false, F_RED)
	for i in ITEMS.size():
		var it: Dictionary = ITEMS[i]
		var y: float = CARD_Y[i]
		Woolly.panel(self, Rect2(8, y, 144, CARD_H), F_GREEN if i == _sel else F_PLUM, GOLD if i == _sel else Color(CREAM, 0.5))
		var ic := Woolly.tex(["zap", "fire_top", "ui_shield"][i])
		var sz := ic.get_size() * 20.0 / maxf(ic.get_width(), ic.get_height())
		draw_texture_rect(ic, Rect2(Vector2(22, y + 15) - sz / 2.0, sz), false)
		PixelFont.draw_text(self, it.name, Vector2(36, y + 5), Color.WHITE, true, 8)
		PixelFont.draw_text(self, "FOR " + it.who, Vector2(36, y + 13), GOLD, true, 5)
		PixelFont.draw_text(self, it.desc, Vector2(36, y + 20.5), CREAM, true, 5)
		if main.has_upgrade(it.id):
			PixelFont.draw_text(self, "OWNED", Vector2(124, y + 6), Color(0.65, 1.0, 0.6), true, 6)
		else:
			draw_texture_rect_region(Woolly.tex("bone"), Rect2(119, y + 2, 14, 14), Rect2(0, 0, 96, 96))
			PixelFont.draw_text(self, "%d" % it.cost, Vector2(134, y + 6), GOLD, true, 9)
	var hint := "TAP TWICE TO BUY" if DisplayServer.is_touchscreen_available() or main._force_touch() else "D-PAD  A BUY  B CLOSE"
	PixelFont.draw_text(self, _msg if _msg != "" else hint, Vector2(10, 129), GOLD if _msg != "" else CREAM, true, 6)
