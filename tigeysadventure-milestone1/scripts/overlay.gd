extends Node2D
## Full-screen overlays that freeze the game:
## - CHARACTER SELECT (at game start): pick 1 Short-Range + 1 Long-Range buddy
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
const CLOSE_RECT := Rect2(144, 2, 14, 12)
const MENU := ["RESUME", "BONE SHOP", "SOUND", "RESTART LEVEL"]
const MENU_Y := 40
const MENU_H := 18
const START_RECT := Rect2(46, 118, 68, 18)

var main: Node
var mode := "none"     # none / select / pause / shop
var _sel := 0
var _armed := -1
var _msg := ""
var _msg_t := 0.0
var _opened_t := 0.0
var _short_idx := 0
var _long_idx := 0
var _select_row := 0   # 0 = short-range row, 1 = long-range row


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
	close()


func _process(delta: float) -> void:
	if mode == "none":
		return
	_opened_t = maxf(_opened_t - delta, 0.0)
	if _msg_t > 0.0:
		_msg_t -= delta
		if _msg_t <= 0.0:
			_msg = ""
			queue_redraw()
	if _opened_t > 0.0:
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
	get_viewport().set_input_as_handled()
	if mode == "select":
		for i in HeroScript.SHORT_RANGE.size():
			if Rect2(10 + i * 48, 28, 44, 34).has_point(at):
				_short_idx = i
				_select_row = 0
				queue_redraw()
				return
		for i in HeroScript.LONG_RANGE.size():
			if Rect2(32 + i * 52, 78, 46, 34).has_point(at):
				_long_idx = i
				_select_row = 1
				queue_redraw()
				return
		if START_RECT.has_point(at):
			_confirm_select()
		return
	if mode == "pause":
		for i in MENU.size():
			if Rect2(24, MENU_Y + i * (MENU_H + 4), 112, MENU_H).has_point(at):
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
	draw_rect(Rect2(0, 0, main.VIEW.x, h), Color(0.094, 0.063, 0.125, 0.92))
	var yellow := Color(0.973, 0.847, 0.251)
	var dim := Color(0.62, 0.6, 0.72)
	if mode == "select":
		PixelFont.draw_centered(self, "CHOOSE 2 BUDDIES", 80, 6, yellow)
		PixelFont.draw_centered(self, "1 SHORT RANGE (PUNCH)", 80, 19, yellow if _select_row == 0 else dim)
		for i in HeroScript.SHORT_RANGE.size():
			var cid: String = HeroScript.SHORT_RANGE[i]
			var r := Rect2(10 + i * 48, 28, 44, 34)
			draw_rect(r, Color(0.22, 0.2, 0.3))
			draw_rect(r, yellow if i == _short_idx else Color(0.4, 0.38, 0.5), false)
			draw_texture_rect_region(HeroScript.TEXTURES[cid], Rect2(r.position.x + 8, r.position.y + 1, 28, 28), Rect2(0, 0, 28, 28))
			PixelFont.draw_centered(self, cid.to_upper(), r.position.x + 22, r.position.y + 27, yellow if i == _short_idx else Color.WHITE)
		PixelFont.draw_centered(self, "1 LONG RANGE (SPIT)", 80, 69, yellow if _select_row == 1 else dim)
		for i in HeroScript.LONG_RANGE.size():
			var cid: String = HeroScript.LONG_RANGE[i]
			var r := Rect2(32 + i * 52, 78, 46, 34)
			draw_rect(r, Color(0.22, 0.2, 0.3))
			draw_rect(r, yellow if i == _long_idx else Color(0.4, 0.38, 0.5), false)
			draw_texture_rect_region(HeroScript.TEXTURES[cid], Rect2(r.position.x + 9, r.position.y + 1, 28, 28), Rect2(0, 0, 28, 28))
			PixelFont.draw_centered(self, cid.to_upper(), r.position.x + 23, r.position.y + 27, yellow if i == _long_idx else Color.WHITE)
		draw_rect(START_RECT, Color(0.2, 0.55, 0.3))
		draw_rect(START_RECT, yellow, false)
		PixelFont.draw_centered(self, "START!", 80, 124, Color.WHITE)
		return
	if mode == "pause":
		PixelFont.draw_centered(self, "PAUSED", 80, 20, yellow)
		for i in MENU.size():
			var y: float = MENU_Y + i * (MENU_H + 4)
			var label: String = MENU[i]
			if label == "SOUND":
				label = "SOUND: " + ("ON" if main.sound_on else "OFF")
			draw_rect(Rect2(24, y, 112, MENU_H), Color(0.22, 0.2, 0.3))
			draw_rect(Rect2(24, y, 112, MENU_H), yellow if i == _sel else Color(0.4, 0.38, 0.5), false)
			var col := Color(1, 0.55, 0.55) if MENU[i] == "RESTART LEVEL" else Color.WHITE
			PixelFont.draw_centered(self, label, 80, y + 7, col)
		var phint := "TAP TO CHOOSE" if DisplayServer.is_touchscreen_available() or main._force_touch() else "LEFT/RIGHT  A CHOOSE  B RESUME"
		PixelFont.draw_centered(self, _msg if _msg != "" else phint, 80, 132, yellow if _msg != "" else dim)
		return
	PixelFont.draw_text(self, "BONE SHOP", Vector2(8, 7), yellow)
	draw_texture(BONE_TEX, Vector2(92, 3))
	PixelFont.draw_text(self, "X%d" % main.bones, Vector2(107, 7))
	PixelFont.draw_text(self, "X", Vector2(149, 5), Color(1, 0.45, 0.45))
	draw_rect(CLOSE_RECT, Color(1, 0.45, 0.45), false)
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
	PixelFont.draw_centered(self, _msg if _msg != "" else hint, 80, 128, yellow if _msg != "" else dim)
