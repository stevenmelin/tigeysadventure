extends Node2D
## Full-screen overlays that freeze the game:
## - TITLE SCREEN (at game start)
## - CHARACTER SELECT: pick 1 Short-Range + 1 Long-Range buddy
## - WORLD MAP (World 1: 1-1 through 1-4 Finish Signs, 1-5 Boss)
## - PAUSE MENU (II button, Esc/Tab, gamepad Start, or leaving the web app)
## - BONE SHOP (tap the bone counter, P / Enter, or from the pause menu)

const PixelFont := preload("res://scripts/pixel_font.gd")
const HeroScript := preload("res://scripts/player.gd")
const ICONS_TEX := preload("res://assets/shop_icons.png")
const BONE_TEX := preload("res://assets/bone.png")

# Order MUST match SHOP_ICONS in tools/make_art.py (icon frame = index)
const ITEMS := [
	{"id": "zap", "name": "ZAP BALL", "who": "LONG RANGE", "desc": "SHOCK SPIT - 2X DAMAGE", "cost": 4},
	{"id": "flame", "name": "FLAME PUNCH", "who": "SHORT RANGE", "desc": "FIRE FIST - 2X DAMAGE", "cost": 4},
	{"id": "shield", "name": "SHIELD", "who": "BOTH", "desc": "EACH BUDDY TAKES 2 HITS", "cost": 6},
]
const CARD_Y := [22, 56, 90]
const CARD_H := 30
const CLOSE_RECT := Rect2(126, 125, 28, 14)
const MENU := ["RESUME", "WORLD MAP", "BONE SHOP", "SOUND", "RESTART LEVEL"]
const MENU_Y := 32
const MENU_H := 16
const START_RECT := Rect2(46, 118, 68, 18)

const MAP_NODES := [
	{"idx": 0, "code": "1-1", "name": "RAINFOREST", "pos": Vector2(22, 84), "boss": false},
	{"idx": 1, "code": "1-2", "name": "WATERFALL CLIMB", "pos": Vector2(52, 64), "boss": false},
	{"idx": 2, "code": "1-3", "name": "VINE CANOPY", "pos": Vector2(82, 82), "boss": false},
	{"idx": 3, "code": "1-4", "name": "EMBER RIDGE", "pos": Vector2(110, 58), "boss": false},
	{"idx": 4, "code": "1-5", "name": "BIG TEDDY LAIR", "pos": Vector2(138, 40), "boss": true},
	{"idx": 5, "code": "2-1", "name": "LILY POND", "pos": Vector2(36, 80), "boss": false},
	{"idx": 6, "code": "2-2", "name": "QUACKERS SWAMP", "pos": Vector2(118, 50), "boss": true},
]

var main: Node
var mode := "none"     # none / title / select / map / pause / shop
var _sel := 0
var _armed := -1
## Start Screen: CONTINUE keeps cleared levels / bones / upgrades; NEW GAME wipes them (press twice if a save exists).
const TITLE_BTNS := [Rect2(10, 111, 68, 13), Rect2(82, 111, 68, 13), Rect2(10, 95, 140, 13)]   # Continue, New Game, Knitted World
const HUDDLE := [["dozey", 34, 74, false], ["pan", 58, 70, false], ["froggy", 94, 70, true], ["dino", 118, 74, true],
	["tangle", 46, 86, false], ["tigey", 70, 88, false], ["ellie", 92, 88, true]]


func _title_choose(i: int) -> void:
	if i == 2:
		main.play_sfx("world_enter")
		main.start_level(main.WOOLLY_LEVEL)
		return
	if i == 1 and main.cleared_levels.size() > 0 and _armed != 1:
		_armed = 1
		_flash("PRESS AGAIN: ERASE SAVE?")
		queue_redraw()
		return
	if i == 1:
		main.new_game()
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
		_map_idx = mini(main.current_level, MAP_NODES.size() - 1)
	visible = true
	get_tree().paused = true
	if m == "pause":
		main._music.stream_paused = true
	queue_redraw()


func close() -> void:
	mode = "none"
	visible = false
	get_tree().paused = false
	main._music.stream_paused = false
	main.on_overlay_closed()


func is_open() -> bool:
	return mode != "none"


func _confirm_select() -> void:
	var s: String = HeroScript.SHORT_RANGE[_short_idx]
	var l: String = HeroScript.LONG_RANGE[_long_idx]
	main.apply_character_selection(s, l)
	mode = "map"
	_map_idx = mini(main.current_level, MAP_NODES.size() - 1)
	_opened_t = 0.2
	queue_redraw()


func _enter_map_level(idx: int) -> void:
	if not main.is_level_unlocked(idx):
		_flash("LOCKED! BEAT PREVIOUS LEVEL")
		return
	main.start_level(idx)
	close()


func _process(delta: float) -> void:
	if mode == "none":
		return
	_opened_t = maxf(_opened_t - delta, 0.0)
	if mode == "title":
		queue_redraw()   # huddle bob
	if _msg_t > 0.0:
		_msg_t -= delta
		if _msg_t <= 0.0:
			_msg = ""
			queue_redraw()
	if _opened_t > 0.0:
		return
	if mode == "title":
		if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			_sel = posmod(_sel + (1 if Input.is_action_just_pressed("move_right") else -1), 3)
			_armed = -1
			main.play_sfx("swap")
			queue_redraw()
		elif Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("pause"):
			_title_choose(_sel)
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
		elif Input.is_action_just_pressed("swap"):
			_select_row = 1 - _select_row
			queue_redraw()
		elif Input.is_action_just_pressed("jump"):
			if _select_row == 0:
				_select_row = 1
				queue_redraw()
			else:
				_confirm_select()
		elif Input.is_action_just_pressed("attack"):
			_confirm_select()
		return
	if mode == "map":
		if Input.is_action_just_pressed("move_right"):
			_map_idx = (_map_idx + 1) % MAP_NODES.size()
			queue_redraw()
		elif Input.is_action_just_pressed("move_left"):
			_map_idx = (_map_idx + MAP_NODES.size() - 1) % MAP_NODES.size()
			queue_redraw()
		elif Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack"):
			_enter_map_level(_map_idx)
		return
	if mode == "pause":
		if Input.is_action_just_pressed("move_right"):
			_select((_sel + 1) % MENU.size())
		elif Input.is_action_just_pressed("move_left"):
			_select((_sel + MENU.size() - 1) % MENU.size())
		elif Input.is_action_just_pressed("jump"):
			_menu_pick(_sel, false)
		elif Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("pause"):
			close()
		return
	if Input.is_action_just_pressed("move_right"):
		_select((_sel + 1) % ITEMS.size())
	elif Input.is_action_just_pressed("move_left"):
		_select((_sel + ITEMS.size() - 1) % ITEMS.size())
	elif Input.is_action_just_pressed("jump"):
		_buy(_sel)
	elif Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("shop"):
		close()


func _input(event: InputEvent) -> void:
	if mode == "none" or _opened_t > 0.0:
		return
	var at = null
	if event is InputEventScreenTouch and event.pressed:
		at = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		at = event.position
	if at == null:
		return
	at.x -= main.ui_dx
	get_viewport().set_input_as_handled()
	if mode == "title":
		for i in 3:
			if TITLE_BTNS[i].has_point(at):
				_sel = i
				_title_choose(i)
				return
		return
		return
	if mode == "select":
		for i in HeroScript.SHORT_RANGE.size():
			if Rect2(6 + i * 37, 28, 35, 34).has_point(at):
				_short_idx = i
				_select_row = 0
				queue_redraw()
				return
		for i in HeroScript.LONG_RANGE.size():
			if Rect2(6 + i * 50, 78, 47, 34).has_point(at):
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
			if n.code.substr(0, 1) != MAP_NODES[_map_idx].code.substr(0, 1):
				continue
			if Rect2(n.pos - Vector2(14, 14), Vector2(28, 28)).has_point(at):
				if _map_idx == n.idx:
					_enter_map_level(n.idx)
				else:
					_map_idx = n.idx
					queue_redraw()
				return
		if START_RECT.has_point(at):
			_enter_map_level(_map_idx)
		return
	if mode == "pause":
		for i in MENU.size():
			if Rect2(24, MENU_Y + i * (MENU_H + 3), 112, MENU_H).has_point(at):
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
			_map_idx = mini(main.current_level, MAP_NODES.size() - 1)
			_armed = -1
			_msg = ""
			main._music.stream_paused = false
			queue_redraw()
		"BONE SHOP":
			mode = "shop"
			_sel = 0
			_armed = -1
			_msg = ""
			main._music.stream_paused = false
			queue_redraw()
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


func _draw() -> void:
	if mode == "none":
		return
	var h: float = main.VIEW.y
	draw_rect(Rect2(-main.ui_dx, 0, main.VIEW.x + main.ui_dx * 2.0, h), Color(0.094, 0.063, 0.125, 0.94))
	var yellow := Color(0.973, 0.847, 0.251)
	var dim := Color(0.62, 0.6, 0.72)
	if mode == "title":
		draw_rect(Rect2(4, 4, 152, 124), Color(0.30, 0.62, 0.48))
		draw_rect(Rect2(4, 92, 152, 36), Color(0.36, 0.26, 0.18))
		draw_rect(Rect2(4, 4, 152, 124), yellow, false)
		PixelFont.draw_centered(self, "TIGEY'S", 80, 10, yellow)
		PixelFont.draw_centered(self, "ADVENTURE", 80, 20, Color.WHITE)
		for m in HUDDLE:
			if not HeroScript.TEXTURES.has(m[0]):
				continue
			var bob := 1.0 if int(Time.get_ticks_msec() / 400 + m[1]) % 2 == 0 else 0.0
			draw_set_transform(Vector2(m[1], m[2] - 28 + bob), 0.0, Vector2(-1, 1) if m[3] else Vector2.ONE)
			draw_texture_rect_region(HeroScript.TEXTURES[m[0]], Rect2(-14, 0, 28, 28), Rect2(0, 0, 28, 28))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var labels := ["CONTINUE", "NEW GAME", "PLAY KNITTED WORLD"]
		for i in 3:
			var r: Rect2 = TITLE_BTNS[i]
			draw_rect(r, Color(0.2, 0.55, 0.3) if i == _sel else Color(0.22, 0.2, 0.3))
			draw_rect(r, yellow if i == _sel else dim, false)
			PixelFont.draw_centered(self, labels[i], r.get_center().x, r.position.y + 4, Color.WHITE)
		if _msg != "":
			PixelFont.draw_centered(self, _msg, 80, 30, yellow)
		if main.build_id != "":
			PixelFont.draw_centered(self, "BUILD " + main.build_id.to_upper(), 80, 124, dim)
		return
	if mode == "select":
		PixelFont.draw_centered(self, "CHOOSE 2 BUDDIES", 80, 6, yellow)
		PixelFont.draw_centered(self, "1 SHORT RANGE (PUNCH)", 80, 19, yellow if _select_row == 0 else dim)
		for i in HeroScript.SHORT_RANGE.size():
			var cid: String = HeroScript.SHORT_RANGE[i]
			var r := Rect2(6 + i * 37, 28, 35, 34)
			draw_rect(r, Color(0.22, 0.2, 0.3))
			draw_rect(r, yellow if i == _short_idx else Color(0.4, 0.38, 0.5), false)
			draw_texture_rect_region(HeroScript.TEXTURES[cid], Rect2(r.position.x + 3, r.position.y + 1, 28, 28), Rect2(0, 0, 28, 28))
			PixelFont.draw_centered(self, cid.to_upper(), r.position.x + 17, r.position.y + 27, yellow if i == _short_idx else Color.WHITE)
		PixelFont.draw_centered(self, "1 LONG RANGE (SPIT)", 80, 69, yellow if _select_row == 1 else dim)
		for i in HeroScript.LONG_RANGE.size():
			var cid: String = HeroScript.LONG_RANGE[i]
			var r := Rect2(6 + i * 50, 78, 47, 34)
			draw_rect(r, Color(0.22, 0.2, 0.3))
			draw_rect(r, yellow if i == _long_idx else Color(0.4, 0.38, 0.5), false)
			draw_texture_rect_region(HeroScript.TEXTURES[cid], Rect2(r.position.x + 9, r.position.y + 1, 28, 28), Rect2(0, 0, 28, 28))
			PixelFont.draw_centered(self, cid.to_upper(), r.position.x + 23, r.position.y + 27, yellow if i == _long_idx else Color.WHITE)
		draw_rect(START_RECT, Color(0.2, 0.55, 0.3))
		draw_rect(START_RECT, yellow, false)
		PixelFont.draw_centered(self, "WORLD MAP", 80, 124, Color.WHITE)
		return
	if mode == "map":
		draw_rect(Rect2(6, 18, 148, 94), Color(0.18, 0.42, 0.58))
		draw_rect(Rect2(12, 24, 136, 80), Color(0.26, 0.58, 0.30))
		draw_rect(Rect2(114, 24, 34, 34), Color(0.45, 0.25, 0.25))  # boss fortress corner
		var wcur: String = MAP_NODES[_map_idx].code.substr(0, 1)
		if wcur == "2":
			draw_rect(Rect2(12, 24, 136, 80), Color(0.30, 0.62, 0.70))
		PixelFont.draw_centered(self, "WORLD %s MAP" % wcur, 80, 6, yellow)
		draw_rect(Rect2(114, 2, 44, 13), Color(0.2, 0.55, 0.3))
		PixelFont.draw_centered(self, "WORLD 2" if wcur == "1" else "WORLD 1", 136, 5, Color.WHITE)
		for i in MAP_NODES.size() - 1:
			if MAP_NODES[i].code.substr(0, 1) != wcur or MAP_NODES[i + 1].code.substr(0, 1) != wcur:
				continue
			draw_line(MAP_NODES[i].pos, MAP_NODES[i + 1].pos, yellow if main.is_level_unlocked(i + 1) else dim, 2.0)
		for n in MAP_NODES:
			if n.code.substr(0, 1) != wcur:
				continue
			var unlocked: bool = main.is_level_unlocked(n.idx)
			var cleared: bool = main.cleared_levels.has(n.idx)
			var col := yellow if cleared else (Color(0.95, 0.3, 0.3) if n.boss and unlocked else (Color(0.9, 0.45, 0.35) if unlocked else Color(0.35, 0.35, 0.45)))
			draw_circle(n.pos, 6.5, Color(0.094, 0.063, 0.125))
			draw_circle(n.pos, 4.5, col)
			if n.idx == _map_idx:
				draw_arc(n.pos, 8.5, 0.0, TAU, 16, Color.WHITE, 1.5)
				draw_texture_rect_region(HeroScript.TEXTURES[main.selected_short], Rect2(n.pos.x - 14, n.pos.y - 26, 28, 28), Rect2(0, 0, 28, 28))
			PixelFont.draw_centered(self, n.code, n.pos.x, n.pos.y + 8, Color.WHITE if unlocked else dim)
		var cur: Dictionary = MAP_NODES[_map_idx]
		var tag := " (BOSS)" if cur.boss else ""
		if not main.is_level_unlocked(cur.idx):
			tag = " (LOCKED)"
		PixelFont.draw_centered(self, cur.name + tag, 80, 104, yellow if main.is_level_unlocked(cur.idx) else dim)
		draw_rect(START_RECT, Color(0.2, 0.55, 0.3) if main.is_level_unlocked(cur.idx) else Color(0.3, 0.3, 0.35))
		draw_rect(START_RECT, yellow, false)
		PixelFont.draw_centered(self, "PLAY!", 80, 124, Color.WHITE)
		if _msg != "":
			PixelFont.draw_centered(self, _msg, 80, 137, yellow)
		return
	if mode == "pause":
		PixelFont.draw_centered(self, "PAUSED", 80, 16, yellow)
		for i in MENU.size():
			var y: float = MENU_Y + i * (MENU_H + 3)
			var label: String = MENU[i]
			if label == "SOUND":
				label = "SOUND: " + ("ON" if main.sound_on else "OFF")
			draw_rect(Rect2(24, y, 112, MENU_H), Color(0.22, 0.2, 0.3))
			draw_rect(Rect2(24, y, 112, MENU_H), yellow if i == _sel else Color(0.4, 0.38, 0.5), false)
			var col := Color(1, 0.55, 0.55) if MENU[i] == "RESTART LEVEL" else Color.WHITE
			PixelFont.draw_centered(self, label, 80, y + 6, col)
		var phint := "TAP TO CHOOSE" if DisplayServer.is_touchscreen_available() or main._force_touch() else "LEFT/RIGHT  A CHOOSE  B RESUME"
		PixelFont.draw_centered(self, _msg if _msg != "" else phint, 80, 134, yellow if _msg != "" else dim)
		return
	PixelFont.draw_text(self, "BONE SHOP", Vector2(8, 7), yellow)
	draw_texture(BONE_TEX, Vector2(92, 3))
	PixelFont.draw_text(self, "X%d" % main.bones, Vector2(107, 7))
	draw_rect(CLOSE_RECT, Color(0.35, 0.16, 0.22))
	draw_rect(CLOSE_RECT, Color(1, 0.45, 0.45), false)
	PixelFont.draw_centered(self, "DONE", 140, 129, Color(1, 0.65, 0.65))
	for i in ITEMS.size():
		var it: Dictionary = ITEMS[i]
		var y: float = CARD_Y[i]
		var owned: bool = main.has_upgrade(it.id)
		draw_rect(Rect2(8, y, 144, CARD_H), Color(0.22, 0.2, 0.3))
		draw_rect(Rect2(8, y, 144, CARD_H), yellow if i == _sel else Color(0.4, 0.38, 0.5), false)
		draw_texture_rect_region(ICONS_TEX, Rect2(12, y + 7, 16, 16), Rect2(i * 16, 0, 16, 16))
		PixelFont.draw_text(self, it.name, Vector2(33, y + 5), Color.WHITE)
		PixelFont.draw_text(self, "FOR " + it.who, Vector2(33, y + 13), dim)
		PixelFont.draw_text(self, it.desc, Vector2(33, y + 21), dim)
		if owned:
			PixelFont.draw_text(self, "OWNED", Vector2(127, y + 5), Color(0.5, 0.9, 0.5))
		else:
			draw_texture(BONE_TEX, Vector2(119, y + 1))
			PixelFont.draw_text(self, "%d" % it.cost, Vector2(135, y + 5), yellow)
	var hint := "TAP TWICE TO BUY" if DisplayServer.is_touchscreen_available() or main._force_touch() else "LEFT/RIGHT  A BUY  B CLOSE"
	PixelFont.draw_text(self, _msg if _msg != "" else hint, Vector2(8, 129), yellow if _msg != "" else dim)
