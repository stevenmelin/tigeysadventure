extends Node
## Dev tool: "-- --shots" plays the knitted level with a scripted run and saves screenshots to /tmp/shots.
## Also "-- --bot" checks that the level can be finished (used by CI).
var main: Node
var shots := false
var tour := false
var _t := 0.0
var _n := 0
var _stuck_x := 0.0
var _stuck_t := 0.0
var _jump_t := 0.0
var _back := false


func _ready() -> void:
	main.test_invuln = true
	process_physics_priority = -10
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	tour = "--tour" in args or "--menus" in args or "--smoke" in args
	if "--tour" in args:
		_tour()
	elif "--menus" in args:
		_menus()
	elif "--smoke" in args:
		Input.action_press("move_right")
		await get_tree().create_timer(4.0).timeout
		Input.action_release("move_right")
		_quit()


## "-- --level=N --tour" walks the camera through a level saving pictures; "--menus" does the same for every menu;
## "--smoke" just runs a level for a few seconds (CI fails on any engine error).
func _tour() -> void:
	var h: Node = main.hero
	await get_tree().create_timer(0.4).timeout
	var i := 0
	for x in range(3, main.level_w - 3, 13):
		var y := 0
		while y < main.level_h / 16 and not main._cells.has(Vector2i(x, y)):
			y += 1
		if y >= main.level_h / 16:
			continue
		h.position = Vector2(x * 16 + 8, y * 16 - 1)
		h.velocity = Vector2.ZERO
		main._cam = Vector2.INF
		await get_tree().create_timer(0.35).timeout
		await _snap("L%d_%02d" % [main.current_level, i])
		i += 1
	if main.boss:
		for k in 8:
			await get_tree().create_timer(0.7).timeout
			await _snap("L%d_boss%d" % [main.current_level, k])
		main.boss.hp = 1
		main.boss._invuln = 0.0
		main.boss.hit(1, 1)
		await get_tree().create_timer(1.0).timeout
		await _snap("L%d_dizzy" % main.current_level)
		await get_tree().create_timer(3.0).timeout
		await _snap("L%d_won" % main.current_level)
	_quit()


func _menus() -> void:
	for m in ["title", "select", "map", "pause", "shop"]:
		main.overlay.open(m)
		await get_tree().create_timer(0.5).timeout
		await _snap("menu_" + m)
		if m == "map":
			main.overlay._map_idx = 1
			await get_tree().create_timer(0.25).timeout
			await _snap("menu_map_walk")
			main.overlay._map_idx = 6
			await get_tree().create_timer(0.5).timeout
			await _snap("menu_map2")
	_quit()


func _quit() -> void:
	print("TOUR DONE level ", main.current_level)
	main._music.stop()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(0)


func _physics_process(delta: float) -> void:
	if tour:
		return
	_t += delta
	var h: Node = main.hero
	if main.is_won():
		if shots:
			_snap("win")
		if _jump_t > -50.0:
			_jump_t = -100.0
			print("WOOLLY BOT PASS: finished in %.1f s, %d bones" % [_t, main.bones])
			for a in ["move_right", "jump", "attack"]:
				Input.action_release(a)
			await get_tree().create_timer(1.2).timeout
			main.stop_music(0.0)
			main._music.stop()
			await get_tree().create_timer(0.3).timeout
			get_tree().quit(0)
		return
	if _t > 90.0:
		push_error("WOOLLY BOT FAIL: stuck at x=%.0f y=%.0f" % [h.position.x / 16.0, h.position.y / 16.0])
		get_tree().quit(1)
		return
	# the last climb goes up the hanging ledges: if we ran underneath them, walk back first
	if h.position.x > 82.6 * 16.0 and h.position.y > 10.5 * 16.0 and h.is_on_floor():
		_back = true
	if h.position.x < 77.6 * 16.0:
		_back = false
	if _back:
		Input.action_release("move_right")
		Input.action_press("move_left")
	else:
		Input.action_release("move_left")
		Input.action_press("move_right")
	_jump_t -= delta
	var ahead: Vector2 = h.position + Vector2(13, -4)
	var gap: bool = not main.is_solid_at(h.position + Vector2(9, 8)) and not main.is_solid_at(h.position + Vector2(9, 24))
	var wall: bool = main.is_solid_at(ahead)
	var hop: bool = not _back and h.position.x > 78.0 * 16.0 and h.position.x < 78.7 * 16.0
	if h.is_on_floor() and _jump_t <= 0.0 and (gap or hop or (wall and not _back)):
		Input.action_press("jump")
		_jump_t = 0.5
	elif _jump_t < 0.08:
		Input.action_release("jump")
	if absf(h.position.x - _stuck_x) > 6.0:
		_stuck_x = h.position.x
		_stuck_t = 0.0
	_stuck_t += delta
	if int(_t * 60.0) % 50 == 0:
		Input.action_press("attack")
	else:
		Input.action_release("attack")
	if _stuck_t > 2.0 and int(_stuck_t * 60.0) % 100 == 0:
		Input.action_press("swap")
	else:
		Input.action_release("swap")
	if shots and int(_t * 60.0) % 45 == 0:
		_snap("%03d" % _n)
		_n += 1


func _snap(n: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % n)
