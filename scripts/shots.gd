extends Node
## Dev tools (never active in the shipped game):
## --menus     screenshots of every menu, with a fresh save and with everything unlocked
## --tour      screenshots along the proven route of a level (tools/levels/paths.json), hearts and gate included
## --overview  one picture of the whole level
## --smoke     runs a level for a few seconds (CI fails on any engine error)
## --replay    replays every jump of the proven route in the real engine (CI)
const PATHS := "res://tools/levels/paths.json"
var main: Node


func _ready() -> void:
	main.test_invuln = true
	process_physics_priority = -10
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	if "--tour" in args:
		_tour()
	elif "--menus" in args:
		_menus()
	elif "--overview" in args:
		_overview()
	elif "--replay" in args:
		_replay()
	elif "--moves" in args:
		_moves()
	elif "--board" in args:
		_board_test()
	elif "--slots" in args:
		_slots()
	elif "--flags" in args:
		_flags()
	elif "--smoke" in args:
		for k in 8:      # pace back and forth near the start (never off an edge), jumping
			var act: String = ["move_right", "move_left"][k % 2]
			Input.action_press(act)
			Input.action_press("jump")
			await get_tree().create_timer(0.45).timeout
			Input.action_release(act)
			Input.action_release("jump")
		_quit()


func _route() -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string(PATHS))[main.current_level]


func _put(p: Vector2) -> void:
	main.hero.position = p
	main.hero.velocity = Vector2.ZERO
	main._follower_pos = p - Vector2(14, 0)
	main._cam = Vector2.INF


func _tour() -> void:
	await get_tree().create_timer(0.4).timeout
	var route := _route()
	var n := 10
	for i in n:
		var q: Array = route[int((route.size() - 1) * i / float(n)) + 1]
		_put(Vector2(q[0], q[1] - 0.5))
		await get_tree().create_timer(0.4).timeout
		await _snap("L%02d_%02d" % [main.current_level, i])
	var k := 0
	for h in main._heart_nodes.duplicate():
		if is_instance_valid(h):
			_put(h.position + Vector2(0, 1))
			await get_tree().create_timer(0.6).timeout
			await _snap("L%02d_heart%d" % [main.current_level, k])
			k += 1
	if main._gate != Vector2.INF:
		_put(main._gate + Vector2(28, -1))
		await get_tree().create_timer(0.5).timeout
		await _snap("L%02d_x_gate" % main.current_level)
		_put(main._gate + Vector2(0, -1))
		await get_tree().create_timer(0.6).timeout
		await _snap("L%02d_x_exit" % main.current_level)
	elif main.bonus != "":
		_put(main._finish_sign_rect.position + Vector2(-30, 15))
		await get_tree().create_timer(0.5).timeout
		await _snap("L%02d_x_who" % main.current_level)
		_put(main._finish_sign_rect.position + Vector2(8, 15))
		await get_tree().create_timer(2.2).timeout
		await _snap("L%02d_x_met" % main.current_level)
	if main.boss:
		_put(Vector2(main._arena_left + 40.0, main.level_h - 33.0))
		for b in 4:
			await get_tree().create_timer(1.0).timeout
			await _snap("L%02d_y_boss%d" % [main.current_level, b])
	_quit()


func _overview() -> void:
	main.set_process(false)
	main._weather_draw.visible = false
	await get_tree().create_timer(0.3).timeout
	var v := get_viewport().get_visible_rect().size
	var z := minf(v.x / (main.level_w * 16.0), v.y / main.level_h)
	main._camera.zoom = Vector2(z, z)
	main._camera.position = Vector2(main.level_w * 8.0, main.level_h / 2.0)
	main._hud.visible = false
	main._deco.queue_redraw()
	await get_tree().create_timer(0.3).timeout
	await _snap("O%02d" % main.current_level)
	_quit()


## The level checker proves the route on paper; this proves the real game agrees, jump by jump.
func _replay() -> void:
	main.set_physics_process(false)
	for b in main.bunnies:
		b.queue_free()
	main.bunnies.clear()
	for r in main.rocks:
		r.queue_free()
	for d in [main._fire_walls, main._vine_walls]:
		for c in d:
			d[c].queue_free()
		d.clear()
	for c in main.crates:
		c.queue_free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var h: CharacterBody2D = main.hero
	var route := _route()
	var tried := 0
	var bad := 0
	for i in range(1, route.size()):
		var a: Array = route[i - 1]
		var b: Array = route[i]
		var act := int(b[2])
		var kind := act >> 8 & 3
		var sw: int = [999, 8, 16, 24, 32][act >> 3 & 7]
		if kind == 3:
			if not _firm(a) or not _firm(b):
				continue
			tried += 1
			if not await _throw(h, a, b, act):
				bad += 1
				print("  throw %d: from %s wanted %s got %s" % [i, str(a), str(b), str(h.position.round())])
			continue
		if kind == 1 and absf(b[1] - a[1]) < 1.0 and _low(b) and not _low(a):      # a log or bridge: crawl all the way through
			var e := i
			while e < route.size() - 1 and _low(route[e]) and absf(route[e + 1][1] - a[1]) < 1.0:
				e += 1
			tried += 1
			var dir := signf(b[0] - a[0])
			h._set_crouch(false)
			h.position = Vector2(a[0], a[1])
			h.velocity = Vector2.ZERO
			h.bot_x = dir
			h.bot_down = true
			for f in 400:
				await get_tree().physics_frame
				if (h.position.x - route[e][0]) * dir > 0.0:
					break
			h.bot_down = false
			h.bot_x = 0
			var through: bool = (h.position.x - route[e][0]) * dir > -4.0 and absf(h.position.y - a[1]) < 2.0
			h._set_crouch(false)
			if not through:
				bad += 1
				print("  crawl %d: from %s to %s got %s" % [i, str(a), str(route[e]), str(h.position.round())])
			continue
		if _low(a):
			continue
		if (kind == 1 and absf(b[1] - a[1]) < 1.0) or not _firm(a) or not _firm(b):
			continue      # plain walking, or a ride on a moving cloud
		tried += 1
		var ok := false
		var near := []
		for nudge in [[0, 0], [-3, 0], [3, 0], [0, -3], [0, 3], [-6, 0], [6, 0], [3, -3], [-3, 3]]:   # a player also adjusts by a few pixels
			await _jump(h, a, act, kind, nudge[0], sw + nudge[1])
			ok = (absf(h.position.y - b[1]) < 2.5 and absf(h.position.x - b[0]) < 14.0) or h.position.y < minf(a[1], b[1]) - 8.0   # caught an even higher ledge: fine too
			if ok:
				break
			near.append(h.position.round())
		if not ok:
			bad += 1
			print("  jump %d: from %s wanted %s got %s" % [i, str(a), str(b), str(near)])
	print("REPLAY %s level %d: %d of %d jumps land" % ["PASS" if bad == 0 else "FAIL", main.current_level, tried - bad, tried])
	_quit()


func _low(p: Array) -> bool:
	return main.is_box_solid(Rect2(p[0] - 5.0, p[1] - 20.0, 10.0, 19.0))


func _throw(h: CharacterBody2D, a: Array, b: Array, act: int) -> bool:
	for dx in [0.0, -3.0, 3.0, -6.0, 6.0]:
		h.position = Vector2(a[0] + dx, a[1])
		h.velocity = Vector2.ZERO
		h.bot_x = 0
		h.facing = (act & 3) - 1
		h.bot_up = act >> 2 & 1 == 1
		if h.party.size() < 2:
			h.party = ["tigey", "ellie"]
		await get_tree().physics_frame
		await get_tree().physics_frame
		h.stacked = true
		h._throw_buddy()
		for f in 300:
			await get_tree().physics_frame
			if not h.waiting and h.leap.is_empty():
				break
		h.bot_up = false
		if absf(h.position.y - b[1]) < 2.5 and absf(h.position.x - b[0]) < 14.0:
			return true
	return false


## Every checkpoint of this level (and the boss arena after it): touch it, walk on both ways, and check it is saved on the phone.
func _flags() -> void:
	var h: CharacterBody2D = main.hero
	var bad := 0
	for f in main._flags:      # standing still at a checkpoint is safe
		h.party = ["tigey", "ellie"]
		h.dead = false
		_put(f)
		h._invuln_t = 0.0
		await _wait(10.0)
		if h.party.size() < 2 or h.dead:
			bad += 1
			print("  hit while resting at checkpoint %s" % f)
			break
	main.test_invuln = true
	for f in main._flags:
		for dir in ["move_right", "move_left"]:
			_put(f)
			await _wait(0.4)
			Input.action_press(dir)
			await _wait(1.2)
			Input.action_release(dir)
			main.resume = {}
			main._load_progress()
			if int(main.resume.get("level", -1)) != main.current_level or Vector2(main.resume.get("x", 0), main.resume.get("y", 0)) != f:
				bad += 1
				print("  checkpoint %s not saved: %s" % [f, main.resume])
	if main._has_boss_arena:
		_put(Vector2(main._arena_left + 30.0, main.level_h - 32))
		await _wait(4.0)
		main.resume = {}
		main._load_progress()
		if not main.resume.get("boss", false) or not main._arena_locked:
			bad += 1
			print("  boss checkpoint not saved: %s" % main.resume)
	if main.current_level == main.PARK:      # both slides carry you down, the swings carry you along
		for d in main._decor:
			if main.SLIDES.has(d[0]):
				var foot := Vector2(d[1] * 16.0, (main.rows_h - d[2]) * 16.0)
				_put(foot + main.SLIDES[d[0]][0] * float(d[3]) + Vector2(4, -12))
				h.velocity = Vector2.ZERO
				await _wait(0.7)
				var from: Vector2 = h.position
				Input.action_press("move_down")
				await _wait(0.3)
				Input.action_release("move_down")
				await _snap_if("park_" + d[0])
				await _wait(1.2)
				if h.position.y < foot.y - 6.0 or h.position.x > from.x - 20.0:
					bad += 1
					print("  %s: from %s to %s" % [d[0], from, h.position])
		var sw: Array = main._swings[0]
		_put(sw[0].position + Vector2(15, -4))
		h.velocity = Vector2.ZERO
		await _wait(1.0)
		await _snap_if("park_swing")
		if absf(h.position.x - sw[0].position.x - 15.0) > 14.0 or absf(h.position.y - sw[0].position.y) > 5.0:
			bad += 1
			print("  fell off the swing: hero %s seat %s" % [h.position, sw[0].position])
	print("FLAGS PASS level %d" % main.current_level if bad == 0 and h == main.hero else "FLAGS FAIL level %d" % main.current_level)
	if not "--hang" in OS.get_cmdline_user_args():
		_quit()


## The new moves with the real buttons: swap (X), stack / throw (Y), crouch, low hit on Inchy, buddy crate at a throw sign.
func _moves() -> void:
	var h: CharacterBody2D = main.hero
	h.party = ["tigey", "ellie"]
	var res := {}
	await _wait(0.5)
	h.party = ["tigey", "ellie"]
	var who: String = h.leader()
	await _tap("swap")
	res["X swaps"] = h.leader() != who
	if h.leader() != "tigey":
		await _wait(0.4)
		await _tap("swap")
	await _wait(0.4)
	await _tap("stack")
	res["Y stacks"] = h.stacked
	await _wait(0.3)
	await _snap_if("moves_stack")
	await _tap("move_down")
	res["down unstacks"] = not h.stacked
	await _wait(0.3)
	var spot: Vector2 = main._spots[0]
	for e in main.bunnies:
		if is_instance_valid(e) and e.position.distance_to(spot) < 120.0:
			e.queue_free()
	_put(spot)
	h.facing = 1
	await _wait(0.4)
	Input.action_press("move_up")
	await _tap("stack")
	await _wait(0.2)
	await _tap("stack")
	await _wait(0.3)
	await _snap_if("moves_throw")
	Input.action_release("move_up")
	await _wait(1.8)
	res["throw reaches the high ledge"] = h.position.y < spot.y - 80.0 and not h.waiting
	# low attack
	var inch: Node = null
	for e in main.bunnies:
		if is_instance_valid(e) and not e.is_queued_for_deletion() and e.get("kind") == "inch" and not main.is_box_solid(Rect2(e.position + Vector2(-30, -30), Vector2(60, 28))):
			inch = e
			break
	if inch:
		inch.set_physics_process(false)
		_put(inch.position + Vector2(-17, 0))
		h.facing = 1
		await _wait(0.3)
		await _tap("attack")
		await _wait(0.5)
		res["high punch misses Inchy"] = is_instance_valid(inch) and inch.hurt_t <= 0.0
		_put(inch.position + Vector2(-17, 0))
		Input.action_press("move_down")
		await _wait(0.3)
		res["down crouches"] = h.crouching
		await _tap("attack")
		await _snap_if("moves_low")
		await _wait(0.4)
		res["low punch hits Inchy"] = not is_instance_valid(inch) or inch.hurt_t > 0.0
		Input.action_release("move_down")
	# under the log
	for c in main._under:
		if main._under[c] == "l" and main._under.get(c - Vector2i(1, 0), "") == "l" and main._under.get(c + Vector2i(1, 0), "") == "l":
			_put(Vector2(c.x * 16 + 8, (c.y + 2) * 16))
			h._set_crouch(true)
			await _wait(0.5)
			res["stays low under a log"] = h.crouching
			await _snap_if("moves_crawl")
			break
	# alone at a throw sign
	for c in main.crates:
		c.queue_free()
	main.crates.clear()
	_put(spot)
	h.party = ["tigey"]
	var before: int = main.crates.size()
	await _wait(1.6)
	res["buddy crate drops in"] = main.crates.size() > before
	for pair in [[JOY_BUTTON_B, "jump"], [JOY_BUTTON_A, "attack"], [JOY_BUTTON_X, "swap"], [JOY_BUTTON_Y, "stack"], [JOY_BUTTON_START, "pause"], [JOY_BUTTON_BACK, "swap"]]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = pair[0]
		ev.pressed = true
		if not ev.is_action_pressed(pair[1]) or (pair[0] == JOY_BUTTON_A and ev.is_action_pressed("jump")):
			res["controller " + pair[1]] = false
	var ok := true
	for k in res:
		print("MOVES %s: %s" % [k, "ok" if res[k] else "FAILED"])
		ok = ok and res[k]
	print("MOVES PASS" if ok and res.size() == 9 else "MOVES FAIL (%d checks)" % res.size())
	_quit()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _tap(a: String) -> void:
	Input.action_press(a)
	await _wait(0.06)
	Input.action_release(a)
	await _wait(0.03)


func _snap_if(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await _snap(n)


func _jump(h: CharacterBody2D, a: Array, act: int, kind: int, dx: float, sw: int) -> void:
	var d1 := (act & 3) - 1
	var d2 := (act >> 6 & 3) - 1
	var v0 := (act >> 10 & 3) - 1
	h.position = Vector2(a[0] + dx + (d1 * 4.0 if kind == 1 else 0.0), a[1])
	h.velocity = Vector2(v0 * 66.0, -412.0 if kind == 2 else 0.0)
	h._attack_t = -1.0
	Input.action_release("jump")
	h._coyote = 0.0
	h._jump_buffer = 0.0
	if kind == 0:
		Input.action_press("jump")
		h._coyote = 0.2
		h._jump_buffer = 0.2
	h.bot_x = d1
	for f in range(1, 400):
		await get_tree().physics_frame
		if f == sw:
			h.bot_x = d2
		if kind == 0 and act >> 2 & 1 and f == 7:
			Input.action_release("jump")
		if f > 3 and h.is_on_floor():
			break
	h.bot_x = 0
	Input.action_release("jump")


func _firm(p: Array) -> bool:
	for dx in [-4.5, 0.0, 4.5]:
		var c := Vector2i(floori((p[0] + dx) / 16.0), floori((p[1] + 0.5) / 16.0))
		if main._cells.has(c) or main._under.has(c) or main._ledges.has(c) or main._springs.has(c) or main._blocks.has(c):
			return true
	return false


## Save files: each one keeps its own friends, hearts and checkpoint; the old single save becomes FILE 1.
func _slots() -> void:
	var ok := true
	for n in range(1, main.SLOTS + 1):
		if FileAccess.file_exists(main.slot_path(n)):
			DirAccess.remove_absolute(main.slot_path(n))
	var old := ConfigFile.new()      # a save from before there were files
	old.set_value("audio", "sound_on", true)
	old.set_value("progress", "bones", 7)
	old.set_value("friends", "dozey", true)
	old.set_value("hearts", "level_0", 7)
	old.set_value("world1", "cleared_0", true)
	old.save(main.SETTINGS_PATH)
	main._clear_progress()
	main._load_progress()
	ok = _check("old save becomes file 1", main.slot == 1 and main.bones == 7 and main.is_friend("dozey") and FileAccess.file_exists(main.slot_path(1))) and ok
	main.save_progress()
	main._clear_progress()      # what use_slot(3) does, without leaving this scene
	main.slot = 3
	main._save_settings()
	main._load_progress()
	ok = _check("file 3 starts empty", main.slot == 3 and main.bones == 0 and not main.is_friend("dozey") and main.slot_info(3).is_empty()) and ok
	main.friends["pan"] = true
	main.resume = {"level": 2, "x": 72.0, "y": 720.0}
	main.save_progress()
	main._clear_progress()
	main.slot = 1
	main._save_settings()
	main._load_progress()
	ok = _check("file 1 is untouched", main.is_friend("dozey") and not main.is_friend("pan") and main.resume.is_empty() and main.bones == 7) and ok
	var i1: Dictionary = main.slot_info(1)
	var i3: Dictionary = main.slot_info(3)
	ok = _check("the files screen", i1.hearts == 3 and i1.cleared == 1 and "dozey" in i1.friends and "pan" in i3.friends and main.slot_info(5).is_empty()) and ok
	main._clear_progress()
	main.slot = 3
	main._save_settings()
	main._load_progress()
	ok = _check("file 3 keeps its checkpoint", int(main.resume.get("level", -1)) == 2 and main.is_friend("pan")) and ok
	main.overlay.open("title")
	main.overlay._open_files("title")
	await _wait(0.6)
	await _snap_if("files")
	var ov: Node2D = main.overlay      # naming: tap in a name of 20 letters, no more fit, and it stays with its file
	ov._open_name(0)
	for c in "TIGEY KING OF PLUSH 22XX":
		if c == " ":
			ov._press_key(40)
		else:
			for row in 4:
				if ov.KEY_ROWS[row].contains(c):
					ov._press_key(row * 10 + ov.KEY_ROWS[row].find(c))
	ok = _check("20 letters and no more", ov._name == "TIGEY KING OF PLUSH ") and ok
	ov._press_key(41)
	ov._press_key(19)
	ov._press_key(37)
	await _wait(0.4)
	await _snap_if("naming")
	ov._press_key(42)
	ok = _check("name saved with file 1", main.slot_info(1).name == "TIGEY KING OF PLUSHT" and main.slot_info(1).hearts == 3 and main.slot_info(3).name == "") and ok
	ov._open_name(2)
	for k in [18, 0, 12]:
		ov._press_key(k)
	ov._press_key(42)
	main.save_progress()
	main._load_progress()
	ok = _check("name survives playing", main.file_name == "SAM" and main.slot_info(3).name == "SAM" and "pan" in main.slot_info(3).friends) and ok
	main.new_game()
	ok = _check("new game keeps the name", main.slot_info(3).name == "SAM" and main.slot_info(3).friends.size() == 2) and ok
	for ch in ov.Fluffy.CHARS:
		ok = ok and ov.Fluffy.WIDTHS.has(ch)
	ov._open_files("title")
	await _wait(0.4)
	await _snap_if("named")
	ov._files_back()
	await _wait(0.3)
	await _snap_if("named_title")
	ov.open("pause")
	await _wait(0.4)
	await _snap_if("named_pause")
	print("SLOTS PASS" if ok else "SLOTS FAIL")
	_quit()


## The board game: pictures of every screen, then 40 games by the toys on every board. Each one must end, and not take for ever.
func _board_test() -> void:
	var ov: Node2D = main.overlay
	ov.open("title")
	await _wait(0.4)
	ov._open_board("title")
	var g: Node2D = ov._board
	await _wait(0.6)
	await _snap_if("board_pick")
	g.seats = [{"who": "tigey", "role": "PLAYER"}, {"who": "batty", "role": "PLAYER"}, {"who": "ghosty", "role": "TOY"}, {"who": "hatty", "role": "TOY"}]
	g._pick_board(0)
	await _wait(0.5)
	await _snap_if("board_players")
	var ok := true
	for b in g.BOARDS.size():
		var d: Dictionary = g.BOARDS[b]
		if d.path.size() != d.kinds.size():
			ok = false
			print("  board %d: %d spaces but %d kinds" % [b, d.path.size(), d.kinds.size()])
		for k in d.kinds:
			if k != "" and not g.RULES.has(k):
				ok = false
				print("  board %d: no rule for '%s'" % [b, k])
		g.fast = false
		g.board = b
		g.start()
		for i in g.pawns.size():
			g.pawns[i].at = [3, 6, 6, 10][i]
			g.pawns[i].pos = g._space(g.pawns[i].at)
		await _wait(0.5)
		await _snap_if("board_%d" % b)
		var bones: int = main.bones
		g.spin()      # one real turn with the real speed
		await _wait(4.6)
		await _snap_if("board_%d_words" % b)
		g.fast = true
		var most := 0
		var wins := 0
		for n in 40:
			g.start()
			for p in g.pawns:
				p.role = "TOY"
			if n == 0:
				g.pawns[0].role = "PLAYER"
			var turns := 0
			for f in 20000:
				if g.state == "over":
					break
				if g.state == "ready":
					turns += 1
					g.spin()
				g._t += 5.0
				g._play()
			if g.state != "over":
				ok = false
				print("  board %d: game %d never ends" % [b, n])
			most = maxi(most, turns)
			wins += int(g.winner >= 0)
		await _wait(0.2)
		await _snap_if("board_%d_over" % b)
		print("BOARD %d: %d of 40 games finished, longest %d turns, bones %d -> %d" % [b, wins, most, bones, main.bones])
	var had: int = main.bones
	g.fast = false
	g.start()
	g.pawns[0].role = "PLAYER"
	g.pawns[0].at = g._last() - 1
	g.spin()
	await _wait(3.4)
	ok = _check("a player wins 3 bones", g.state == "over" and main.bones == had + 3) and ok
	g.leave()
	ok = _check("back at the title", ov.mode == "title") and ok
	print("BOARD PASS" if ok else "BOARD FAIL")
	_quit()


func _check(what: String, good: bool) -> bool:
	print("SLOTS %s: %s" % [what, "ok" if good else "FAILED"])
	return good


func _menus() -> void:
	for all_ in [false, true]:        # fresh save, then everything found
		main.friends = {}
		main.secrets = {}
		main.hearts = {0: 1}
		if all_:
			for w in ["tangle", "dozey", "dino", "pan", "froggy"]:
				main.friends[w] = true
			for l in [7, 8, 9, 10, 11]:
				main.secrets[l] = true
			main.hearts = {0: 7, 1: 7, 2: 7, 3: 7, 4: 3, 5: 7}
			for l in 7:
				main.cleared_levels[l] = true
		for m in ["title", "select", "map", "pause", "shop"]:
			main.overlay.open(m)
			await get_tree().create_timer(0.6).timeout
			await _snap("menu%d_%s" % [int(all_), m])
			if m == "map" and all_:
				main.overlay._map_idx = 11
				await get_tree().create_timer(0.6).timeout
				await _snap("menu1_map2")
	_quit()


func _quit() -> void:
	print("TOUR DONE level ", main.current_level)
	main._music.stop()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(0)


func _snap(n: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % n)
