extends Node2D
## THE BOARD GAME: three boards drawn by kids, turned into plush. 1 to 4 players on one phone, or against the toys.
## Tap the wheel (or A) to spin, walk the path, and do what the space says. First at the finish wins 3 bones.

signal closed

const PixelFont := preload("res://scripts/pixel_font.gd")
const HeroScript := preload("res://scripts/player.gd")
const Woolly := preload("res://scripts/woolly.gd")

const CREAM := Color(1.0, 0.96, 0.86)
const GOLD := Color(1.0, 0.86, 0.36)
const PCOL := [Color(0.90, 0.36, 0.26), Color(0.24, 0.52, 0.84), Color(0.30, 0.64, 0.32), Color(0.62, 0.36, 0.78)]
const WHEEL := [Color(0.94, 0.33, 0.30), Color(1.0, 0.70, 0.22), Color(1.0, 0.90, 0.35), Color(0.42, 0.76, 0.36), Color(0.30, 0.62, 0.92), Color(0.68, 0.44, 0.86)]
const TILES := [Color(1.0, 0.95, 0.84), Color(0.99, 0.86, 0.66), Color(0.80, 0.92, 0.74), Color(0.76, 0.88, 0.97)]

## The toys from the drawings, all free to play with.
const TOYS := {"batty": "BATTY", "ghosty": "BOO", "hatty": "HATTY", "snapper": "SNAPPER", "fizz": "FIZZ", "shaggy": "SHAGGY", "robo": "ROBO", "shades": "SHADES"}

## What a space does: [move by, words, "again" / "miss" / "swap" / ""]
const RULES := {
	"arrow": [3, "ZOOM! AHEAD 3", ""], "bloom": [2, "FLOWER POWER! AHEAD 2", ""], "bolt": [-2, "ZAP! BACK 2", ""],
	"spidey": [-3, "EEK, A SPIDER! BACK 3", ""], "hill": [1, "ROLL DOWN! AHEAD 1", ""], "block": [0, "ROAD BLOCK! MISS A TURN", "miss"],
	"clock": [0, "TIME OUT! MISS A TURN", "miss"], "spike": [-2, "OUCH! BACK 2", ""], "ring": [0, "SPIN AGAIN!", "again"],
	"falls": [-2, "SPLASH! BACK 2", ""], "tree": [1, "CLIMB THE TREE! AHEAD 1", ""], "rock": [0, "TRIP! MISS A TURN", "miss"],
	"slide": [3, "WHEEE! SLIDE AHEAD 3", ""], "swings": [0, "SWING! SPIN AGAIN!", "again"],
	"ghosty": [0, "BOO! SWAP WITH THE LEADER", "swap"], "hatty": [3, "HATTY HELPS! AHEAD 3", ""], "snapper": [-2, "SNAP! BACK 2", ""],
	"fizz": [0, "DANCE PARTY! SPIN AGAIN!", "again"], "robo": [2, "BEEP BOOP! AHEAD 2", ""], "shades": [0, "NAP TIME! MISS A TURN", "miss"], "shaggy": [-1, "SHAGGY HUGS YOU! BACK 1", ""],
}

const BOARDS := [
	{"name": "BATTY'S TRACK", "bg": Color(0.45, 0.70, 0.62), "size": Vector2(19, 17), "wheel": Vector2(56, 96), "msg": Vector2(103, 109),
		"path": [[146, 22], [124, 22], [102, 22], [80, 22], [58, 22], [36, 22], [14, 22], [14, 44], [14, 66], [14, 88], [14, 110], [14, 132], [36, 132], [58, 132], [80, 132], [102, 132], [124, 132], [146, 132], [146, 110], [146, 88], [146, 66], [146, 44]],
		"kinds": ["", "", "arrow", "", "bloom", "bolt", "", "", "arrow", "", "spidey", "", "hill", "block", "", "clock", "", "ring", "spike", "", "bloom", ""],
		"art": [["arrow", 57, 60, 58], ["batty", 112, 95, 50]]},
	{"name": "TREEHOUSE PARK", "bg": Color(0.52, 0.76, 0.40), "size": Vector2(18, 16), "wheel": Vector2(138, 121), "msg": Vector2(88, 41),
		"path": [[14, 22], [36, 22], [58, 22], [80, 22], [102, 22], [124, 22], [146, 22], [147, 43], [147, 64], [146, 85], [127, 94], [108, 101], [106, 121], [87, 127], [68, 131], [48, 133], [28, 134]],
		"kinds": ["", "", "tree", "", "falls", "", "rock", "", "slide", "", "swings", "", "bloom", "", "falls", "", ""],
		"art": [["treehouse", 32, 124, 62], ["swings", 78, 90, 34], ["slide", 114, 86, 30]]},
	{"name": "TOY TOWN LOOP", "bg": Color(0.86, 0.60, 0.52), "size": Vector2(17, 17), "wheel": Vector2(52, 76), "msg": Vector2(80, 109),
		"path": [[12, 22], [31.4, 22], [50.8, 22], [70.2, 22], [89.6, 22], [109, 22], [128.4, 22], [147.8, 22], [147.8, 40.5], [147.8, 59], [147.8, 77.5], [147.8, 96], [147.8, 114.5], [147.8, 133], [128.4, 133], [109, 133], [89.6, 133], [70.2, 133], [50.8, 133], [31.4, 133], [12, 133], [12, 114.5], [12, 96], [12, 77.5], [12, 59], [12, 40.5]],
		"kinds": ["", "", "bolt", "", "", "ghosty", "", "bloom", "", "hatty", "", "snapper", "", "ring", "", "robo", "", "clock", "", "fizz", "", "", "shades", "", "shaggy", ""],
		"art": []},
]

var main: Node
var state := "boards"      # boards / players / ready / spin / walk / words / over
var board := 0
var sel := 0
var seats: Array = []      # [{who, role: "PLAYER" / "TOY" / "NOBODY"}] x 4
var pawns: Array = []      # [{who, role, seat, at, miss, pos}]
var turn := 0
var rolled := 0
var words := ""
var winner := -1
var fast := false          # self test: everything at once
var _spin_from := 0.0
var _spin_to := 0.0
var _angle := 0.0
var _t := 0.0
var _clock := 0.0
var _steps: Array = []     # spaces still to walk
var _after := ""           # what happens after the words / walk
var _hop := Vector2.ZERO
var _quit_armed := 0.0
var _open_t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = Woolly.LINEAR
	visible = false
	_rng.randomize()


func open() -> void:
	visible = true
	state = "boards"
	sel = board
	_open_t = 0.25
	if seats.is_empty():
		seats = [{"who": "tigey", "role": "PLAYER"}, {"who": "ghosty", "role": "TOY"}, {"who": "hatty", "role": "NOBODY"}, {"who": "fizz", "role": "NOBODY"}]
	queue_redraw()


func leave() -> void:
	visible = false
	closed.emit()


func _names() -> Array:
	var out := []
	for w in HeroScript.SHORT_RANGE + HeroScript.LONG_RANGE:
		if main.is_friend(w):
			out.append(w)
	return out + TOYS.keys()


func toy_name(who: String) -> String:
	return TOYS.get(who, who.to_upper())


# ---------------------------------------------------------------- playing

func start() -> void:
	pawns = []
	for i in 4:
		if seats[i].role != "NOBODY":
			pawns.append({"who": seats[i].who, "role": seats[i].role, "seat": i, "at": 0, "miss": false, "pos": _space(0)})
	if pawns.size() < 2:
		return
	turn = 0
	winner = -1
	_begin_turn()


func _space(i: int) -> Vector2:
	var p: Array = BOARDS[board].path[i]
	return Vector2(p[0], p[1])


func _last() -> int:
	return BOARDS[board].path.size() - 1


func _begin_turn() -> void:
	var p: Dictionary = pawns[turn]
	if p.miss:
		p.miss = false
		_say("%s MISSES A TURN" % toy_name(p.who), "next")
		return
	state = "ready"
	words = "%s: TAP THE WHEEL!" % toy_name(p.who) if p.role == "PLAYER" else "%s'S TURN" % toy_name(p.who)
	_t = 0.0


func _say(text: String, then: String) -> void:
	words = text
	_after = then
	state = "words"
	_t = 0.0


func spin() -> void:
	if state != "ready":
		return
	rolled = _rng.randi_range(1, 6)
	state = "spin"
	_t = 0.0
	_spin_from = fposmod(_angle, TAU)
	# the needle stops well inside the wedge of the number
	_spin_to = TAU * 5.0 + (rolled - 1 + _rng.randf_range(0.2, 0.8)) * TAU / 6.0
	main.play_sfx("tail_spin")


func _walk(by: int, then: String) -> void:
	var p: Dictionary = pawns[turn]
	_steps = []
	var d := signi(by)
	var at: int = p.at
	for k in absi(by):
		at += d
		if at < 0 or at > _last():
			break
		_steps.append(at)
	_after = then
	_hop = p.pos
	state = "walk"
	_t = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_t += delta * (40.0 if fast else 1.0)
	_open_t = maxf(_open_t - delta, 0.0)
	_quit_armed = maxf(_quit_armed - delta, 0.0)
	queue_redraw()
	_play()
	if _open_t > 0.0 or fast:
		return
	_keys()


func _play() -> void:
	match state:
		"ready":
			if pawns[turn].role == "TOY" and _t > 0.9:
				spin()
		"spin":
			var k := minf(_t / 1.7, 1.0)
			_angle = lerpf(_spin_from, _spin_to, 1.0 - pow(1.0 - k, 3.0))
			if k >= 1.0:
				if _t > 2.1:
					_walk(rolled, "land")
		"walk":
			if _steps.is_empty():
				_walked()
				return
			var goal := _space(_steps[0])
			var k := minf(_t / 0.26, 1.0)
			pawns[turn].pos = _hop.lerp(goal, k) - Vector2(0, sin(k * PI) * 7.0)
			if k >= 1.0:
				pawns[turn].at = _steps.pop_front()
				pawns[turn].pos = goal
				_hop = goal
				_t = 0.0
				if not fast:
					main.play_sfx("jump")
		"words":
			if _t > (1.0 if _after == "next" and not words.contains("!") else 1.5):
				_words_done()


func _walked() -> void:
	var p: Dictionary = pawns[turn]
	if p.at >= _last():
		winner = turn
		state = "over"
		_t = 0.0
		main.play_sfx("buddy_join")
		if p.role == "PLAYER":
			main.board_won()
		return
	if _after == "land":
		var kind: String = BOARDS[board].kinds[p.at]
		if kind != "":
			main.play_sfx("splash" if kind == "falls" else ("pick_up" if RULES[kind][0] > 0 or RULES[kind][2] in ["again", "swap"] else "hit"))
			_say(RULES[kind][1], "rule:" + kind)
			return
	_next()


func _words_done() -> void:
	if not _after.begins_with("rule:"):
		_next()
		return
	var rule: Array = RULES[_after.substr(5)]
	var p: Dictionary = pawns[turn]
	match rule[2]:
		"again":
			_begin_turn()
		"miss":
			p.miss = true
			_next()
		"swap":
			var best := turn
			for i in pawns.size():
				if pawns[i].at > pawns[best].at:
					best = i
			if best != turn:
				var a: int = p.at
				p.at = pawns[best].at
				pawns[best].at = a
				p.pos = _space(p.at)
				pawns[best].pos = _space(a)
			_next()
		_:
			_walk(rule[0], "done")      # the second space does nothing, so nobody bounces for ever


func _next() -> void:
	turn = (turn + 1) % pawns.size()
	_begin_turn()


# ---------------------------------------------------------------- buttons and taps

func _keys() -> void:
	var ok := Input.is_action_just_pressed("jump")
	var back := Input.is_action_just_pressed("attack")
	var dx := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
	var dy := int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up"))
	match state:
		"boards":
			if dx + dy != 0:
				sel = posmod(sel + signi(dx + dy), BOARDS.size())
				main.play_sfx("swap")
			elif ok or Input.is_action_just_pressed("pause"):
				_pick_board(sel)
			elif back:
				leave()
		"players":
			if dx != 0:
				sel = posmod(sel + dx, 4)
				main.play_sfx("swap")
			elif dy != 0:
				_change_toy(sel, dy)
			elif Input.is_action_just_pressed("swap") or ok:
				_change_role(sel)
			elif Input.is_action_just_pressed("pause"):
				_try_start()
			elif back:
				state = "boards"
				sel = board
		"over":
			if _t > 1.0 and (ok or Input.is_action_just_pressed("pause")):
				start()
			elif _t > 1.0 and back:
				state = "boards"
				sel = board
		_:
			if ok and state == "ready" and pawns[turn].role == "PLAYER":
				spin()
			elif back or Input.is_action_just_pressed("pause"):
				_ask_quit()


func _ask_quit() -> void:
	if _quit_armed > 0.0:
		_quit_armed = 0.0
		state = "boards"
		sel = board
	else:
		_quit_armed = 2.0


func _pick_board(i: int) -> void:
	board = i
	state = "players"
	sel = 0
	_open_t = 0.15
	main.play_sfx("buddy_join")


func _change_toy(i: int, d: int) -> void:
	var names := _names()
	var at: int = names.find(seats[i].who)
	for k in names.size():
		at = posmod(at + d, names.size())
		var taken := false
		for j in 4:
			taken = taken or (j != i and seats[j].who == names[at])
		if not taken:
			break
	seats[i].who = names[at]
	main.play_sfx("swap")


func _change_role(i: int) -> void:
	seats[i].role = {"PLAYER": "TOY", "TOY": "NOBODY", "NOBODY": "PLAYER"}[seats[i].role]
	main.play_sfx("swap")


func _try_start() -> void:
	var n := 0
	for s in seats:
		n += int(s.role != "NOBODY")
	if n < 2:
		main.play_sfx("clink")
		return
	main.play_sfx("buddy_join")
	start()


const BACK_RECT := Rect2(2, 126, 40, 14)
const GO_RECT := Rect2(56, 122, 100, 18)
const X_RECT := Rect2(146, 1, 13, 11)


func _seat_rect(i: int) -> Rect2:
	return Rect2(3 + i * 39, 20, 37, 97)


func tap(at: Vector2) -> void:
	if _open_t > 0.0:
		return
	match state:
		"boards":
			for i in BOARDS.size():
				if Rect2(3 + i * 52, 20, 50, 98).has_point(at):
					_pick_board(i)
					return
			if BACK_RECT.grow(4).has_point(at):
				leave()
		"players":
			for i in 4:
				if _seat_rect(i).has_point(at):
					sel = i
					if at.y > 92.0:
						_change_role(i)
					else:
						_change_toy(i, -1 if at.x < _seat_rect(i).get_center().x - 9.0 else 1)
					return
			if GO_RECT.grow(2).has_point(at):
				_try_start()
			elif BACK_RECT.grow(3).has_point(at):
				state = "boards"
				sel = board
		"over":
			if _t > 1.0:
				if at.x < 80.0:
					start()
				else:
					state = "boards"
					sel = board
		_:
			if X_RECT.grow(4).has_point(at):
				_ask_quit()
			elif state == "ready" and pawns[turn].role == "PLAYER":
				spin()      # anywhere on the board: small fingers


# ---------------------------------------------------------------- drawing

func toy(who: String, foot: Vector2, h: float, flip := false, bob := 0.0) -> void:
	if not TOYS.has(who) and who != "spidey":      # one of our heroes
		var d: Dictionary = Woolly.Data.CHARS["pose_" + who]
		var n: int = d.anims["cheer" if bob > 0.5 else "idle"][1]
		Woolly.draw_toy(self, "pose_" + who, "cheer" if bob > 0.5 else "idle", int(_clock * 11.0) % n, foot, h / 29.0, flip)
		return
	var t := Woolly.tex("bd_" + who)
	var sq := 1.0 + 0.035 * sin(_clock * 4.0 + foot.x) + bob * 0.08 * sin(_clock * 14.0)
	var s := Vector2(h * t.get_width() / t.get_height() / sq, h * sq)
	draw_texture_rect(t, Rect2(foot.x - (-s.x if flip else s.x) / 2.0, foot.y - s.y - bob * absf(sin(_clock * 7.0)) * 3.0, -s.x if flip else s.x, s.y), false)


func _pic(n: String, mid: Vector2, w: float) -> void:
	var t := Woolly.tex("tree_jungle" if n == "tree" else "bd_" + n)
	var k := w / maxf(t.get_width(), t.get_height())
	draw_texture_rect(t, Rect2(mid - t.get_size() * k / 2.0, t.get_size() * k), false)


func _draw() -> void:
	var dx: float = main.ui_dx
	var b: Dictionary = BOARDS[sel if state == "boards" else board]
	draw_rect(Rect2(-dx, 0, 160 + dx * 2.0, 144), b.bg.darkened(0.12))
	for x in range(int(-dx / 16.0) - 1, int((160.0 + dx) / 16.0) + 1):      # quilt
		for y in 9:
			if (x + y) % 2 == 0:
				draw_rect(Rect2(x * 16, y * 16, 16, 16), Color(b.bg.lightened(0.10), 0.6))
	match state:
		"boards": _draw_boards()
		"players": _draw_players()
		_: _draw_game()


func _title(text: String) -> void:
	Woolly.panel(self, Rect2(20, 2, 120, 14), Color(0.80, 0.27, 0.24))
	PixelFont.draw_centered(self, text, 80, 5.8, Color.WHITE, 8)


func _button(r: Rect2, text: String, col: Color, size := 8) -> void:
	Woolly.panel(self, r, col, Color(CREAM, 0.8))
	PixelFont.draw_centered(self, text, r.get_center().x, r.get_center().y - 2.9, Color.WHITE, size)


func _draw_boards() -> void:
	_title("PICK A BOARD GAME")
	for i in BOARDS.size():
		var r := Rect2(3 + i * 52, 20, 50, 98)
		Woolly.panel(self, r.grow(1.0) if i == sel else r, BOARDS[i].bg.darkened(0.05), GOLD if i == sel else Color(CREAM, 0.6))
		var two: PackedStringArray = BOARDS[i].name.split(" ")
		PixelFont.draw_centered(self, two[0], r.get_center().x, 24, Color.WHITE, 7)
		PixelFont.draw_centered(self, " ".join(two.slice(1)), r.get_center().x, 31, Color.WHITE, 7)
		for p in BOARDS[i].path:      # tiny map of the path
			draw_rect(Rect2(r.position + Vector2(4.5, 20) + Vector2(p[0], p[1] - 14) * 0.25 - Vector2(2, 2), Vector2(4, 4)), CREAM)
		if i == 0:
			toy("batty", Vector2(r.get_center().x, 113), 46.0, false, 1.0 if i == sel else 0.0)
		elif i == 1:
			_pic("treehouse", Vector2(r.get_center().x, 92), 44.0)
		else:
			toy("ghosty", Vector2(r.position.x + 14, 100), 28.0)
			toy("fizz", Vector2(r.position.x + 36, 100), 28.0)
			toy("robo", Vector2(r.get_center().x, 114), 28.0, false, 1.0 if i == sel else 0.0)
	_button(BACK_RECT, "BACK", Color(0.46, 0.43, 0.52), 7)
	PixelFont.draw_text(self, "MADE FROM THE KIDS' DRAWINGS!", Vector2(50, 130), CREAM, true, 6)


func _draw_players() -> void:
	_title("WHO IS PLAYING?")
	for i in 4:
		var r := _seat_rect(i)
		var s: Dictionary = seats[i]
		var on: bool = s.role != "NOBODY"
		Woolly.panel(self, r.grow(0.8) if i == sel else r, PCOL[i] if on else Color(0.42, 0.39, 0.46), GOLD if i == sel else Color(CREAM, 0.6))
		if on:
			toy(s.who, Vector2(r.get_center().x, 72), 34.0, false, 1.0 if i == sel else 0.0)
			PixelFont.draw_centered(self, toy_name(s.who), r.get_center().x, 76, GOLD, 6)
			PixelFont.draw_centered(self, "<", r.position.x + 5, 50, CREAM, 8)
			PixelFont.draw_centered(self, ">", r.end.x - 5, 50, CREAM, 8)
		Woolly.panel(self, Rect2(r.position.x + 3, 94, r.size.x - 6, 18), Color(0.22, 0.14, 0.30, 1.0), CREAM)
		PixelFont.draw_centered(self, s.role, r.get_center().x, 100.4, Color.WHITE, 6)
	_button(BACK_RECT, "BACK", Color(0.46, 0.43, 0.52), 7)
	_button(GO_RECT, "START PLAYING!", Color(0.27, 0.58, 0.28), 9)


func _draw_game() -> void:
	var b: Dictionary = BOARDS[board]
	var size: Vector2 = b.size
	var pts := PackedVector2Array()
	for i in b.path.size():
		pts.append(_space(i))
	draw_polyline(pts, b.bg.darkened(0.38), 9.0, true)
	for a in b.art:      # big toys in the middle
		if TOYS.has(a[0]):
			toy(a[0], Vector2(a[1], a[2]), a[3], false, 0.0)
		else:
			var t := Woolly.tex("bd_" + a[0])
			var h: float = a[3] * t.get_height() / t.get_width()
			draw_texture_rect(t, Rect2(a[1] - a[3] / 2.0, a[2] - h, a[3], h), false)
	for i in b.path.size():
		var r := Rect2(_space(i) - size / 2.0, size)
		var kind: String = b.kinds[i]
		var here: bool = state in ["ready", "spin", "walk", "words"] and pawns[turn].at == i
		Woolly.panel(self, r, Color(0.36, 0.72, 0.38) if i == 0 else (Color(1.0, 0.80, 0.24) if i == _last() else TILES[i % 4]), GOLD if here else Color(0.45, 0.30, 0.40, 0.55), 2.0)
		if i == 0:
			PixelFont.draw_centered(self, "START", r.get_center().x, r.get_center().y - 2.2, Color.WHITE, 5)
		elif i == _last():
			PixelFont.draw_centered(self, "FINISH", r.get_center().x, r.get_center().y - 2.2, Color.WHITE, 5)
		elif TOYS.has(kind) or kind == "spidey":
			toy(kind, Vector2(r.get_center().x, r.end.y - 1.0), size.y * 0.98)
		elif kind != "":
			_pic("hill" if kind == "rock" else kind, r.get_center(), minf(size.x, size.y) - 2.5)
	_draw_wheel(b.wheel)
	if board == 2:      # second circle in the drawing: whose turn it is
		draw_circle(Vector2(108, 76), 25.0, Color(0.62, 0.20, 0.22), true, -1.0, true)
		draw_circle(Vector2(108, 76), 23.0, PCOL[pawns[turn].seat].lightened(0.25), true, -1.0, true)
		toy(pawns[turn].who, Vector2(108, 95), 38.0, false, 1.0 if state == "over" else 0.0)
	var order := range(pawns.size())      # the one whose turn it is on top
	order.erase(turn)
	order.append(turn)
	for i in order:
		var p: Dictionary = pawns[i]
		var same := 0
		var nth := 0
		for j in pawns.size():
			if pawns[j].at == p.at:
				same += 1
				nth += int(j < i)
		var off := Vector2((nth - (same - 1) / 2.0) * 7.0, 5.5 + nth * 0.6)
		var foot: Vector2 = p.pos + off
		draw_set_transform(foot, 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 5.6, Color(0.1, 0.05, 0.1, 0.45), true, -1.0, true)
		draw_circle(Vector2.ZERO, 4.7, PCOL[p.seat], true, -1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		toy(p.who, foot + Vector2(0, 0.6), 15.5, false, 1.0 if i == turn and state == "ready" else 0.0)
	_draw_words(b)


func _draw_wheel(c: Vector2) -> void:
	var r := 17.0
	var live: bool = state == "ready" and pawns[turn].role == "PLAYER"
	if live:
		r += 0.8 + 0.8 * sin(_clock * 7.0)
	draw_circle(c + Vector2(0, 1), r + 2.6, Color(0.15, 0.06, 0.12, 0.5), true, -1.0, true)
	draw_circle(c, r + 2.0, GOLD if live else Color(0.80, 0.27, 0.24), true, -1.0, true)
	for k in 6:
		var pts := PackedVector2Array([c])
		for j in 9:
			pts.append(c + Vector2.UP.rotated((k + j / 8.0) * TAU / 6.0) * r)
		draw_colored_polygon(pts, WHEEL[k])
		PixelFont.draw_centered(self, str(k + 1), c.x + sin((k + 0.5) * TAU / 6.0) * r * 0.70, c.y - cos((k + 0.5) * TAU / 6.0) * r * 0.70 - 3.2, Color.WHITE, 8)
	var d := Vector2.UP.rotated(_angle)
	var n := d.orthogonal()
	draw_colored_polygon(PackedVector2Array([c + d * r * 0.62, c + n * 2.4 - d * 3.0, c - n * 2.4 - d * 3.0]), Color(0.18, 0.10, 0.22))
	draw_circle(c, 3.0, CREAM, true, -1.0, true)


func _draw_words(b: Dictionary) -> void:
	var dx: float = main.ui_dx
	draw_rect(Rect2(-dx, 0, 160 + dx * 2.0, 12.4), Color(0.22, 0.12, 0.30))
	if state == "over":
		var p: Dictionary = pawns[winner]
		Woolly.panel(self, Rect2(18, 28, 124, 92), PCOL[p.seat], GOLD)
		PixelFont.draw_centered(self, "%s WINS!" % toy_name(p.who), 80, 34, Color.WHITE, 12)
		toy(p.who, Vector2(80, 96), 44.0, false, 1.0)
		PixelFont.draw_centered(self, "YOU GET 3 BONES!" if p.role == "PLAYER" else "GOOD GAME!", 80, 98, GOLD, 6)
		_button(Rect2(24, 106, 54, 11), "PLAY AGAIN", Color(0.27, 0.58, 0.28), 7)
		_button(Rect2(82, 106, 54, 11), "BOARDS", Color(0.24, 0.48, 0.74), 7)
		PixelFont.draw_centered(self, b.name, 80, 3.4, GOLD, 8)
		return
	var text := words
	if state == "spin" and _t > 1.7:
		text = "%d!" % rolled
	elif state == "spin":
		text = "ROUND AND ROUND..."
	elif state == "walk":
		text = "%s GOES %d" % [toy_name(pawns[turn].who), rolled] if _after == "land" else words
	if _quit_armed > 0.0:
		text = "PRESS AGAIN TO STOP THE GAME"
	PixelFont.draw_centered(self, text, 74, 3.2, PCOL[pawns[turn].seat].lightened(0.55), 8 if text.length() < 24 else 7)
	Woolly.panel(self, X_RECT, Color(0.80, 0.27, 0.24))
	PixelFont.draw_centered(self, "X", X_RECT.get_center().x, 3.8, Color.WHITE, 7)
	if state == "words":
		var m: Vector2 = b.msg
		var w := minf(text.length() * 4.4 + 10.0, 156.0)
		m.x = clampf(m.x, w / 2.0 + 2.0, 158.0 - w / 2.0)
		Woolly.panel(self, Rect2(m.x - w / 2.0, m.y - 7.0, w, 14), Color(0.80, 0.27, 0.24), GOLD)
		PixelFont.draw_centered(self, text, m.x, m.y - 2.8, Color.WHITE, 7)
