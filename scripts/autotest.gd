extends Node
## Automated playtest bot. Run:  godot -- --autotest   (add --shots to also save screenshots)
## Checks: rock breaks, bunny punched out, boulder broken in 3 punches, swap to Ellie,
## Ellie's water defeats a bunny, crate pick-up + throw brings the lost buddy back,
## Big Teddy is defeated and Jessica is freed.
## Prints AUTOTEST PASS / AUTOTEST FAIL and exits with code 0 / 1.

var main: Node
var _phase := "walk_to_rock"
var _f := 0
var _count := 0
var _results := {}
var _order := ["rock_broken", "bunny_punched", "boulder_broken", "swapped_to_ellie",
	"water_defeats_bunny", "crate_picked_up", "crate_brings_buddy_back", "ellie_lifts_rock", "ellie_throws_rock",
	"shop_buys_all", "shop_closes", "shield_absorbs_hit", "zap_ball_fires", "pause_and_resume", "death_wipes_run", "boss_checkpoint_set",
	"barrel_hits_boss", "boss_defeated", "jessica_freed"]
var _barrel_stage := 0
var _shots := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # keeps driving inputs while the shop/pause overlay freezes the game
	main.test_invuln = true   # test the mechanics, not the difficulty
	main.reset_progress()
	_shots = "--shots" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
	print("AUTOTEST start: rocks=%d bunnies=%d crates=%d" % [main.rocks.size(), main.bunnies.size(), main.crates.size()])


func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "attack", "swap", "stack"]:
		Input.action_release(a)


func _tap(action: String) -> void:
	Input.action_press(action)
	get_tree().create_timer(0.05).timeout.connect(func(): Input.action_release(action))


func _goto(p: String) -> void:
	_release_all()
	print("AUTOTEST phase: ", p)
	_phase = p
	_f = 0


func _teleport(x: float) -> void:
	var h = main.hero
	h.position = Vector2(x, 112)
	h.velocity = Vector2.ZERO
	h.history.clear()


func _shot(name: String) -> void:
	if _shots:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("user://shot_%s.png" % name)


func _face(dx: float) -> bool:
	var h = main.hero
	var want := 1 if dx > 0 else -1
	if h.facing != want:
		Input.action_press("move_right" if want > 0 else "move_left")
		return false
	Input.action_release("move_left")
	Input.action_release("move_right")
	return true


func _physics_process(_d: float) -> void:
	_f += 1
	var h = main.hero
	match _phase:
		"walk_to_rock":
			if _f == 20:
				_shot("01_start")
			Input.action_press("move_right")
			if h.position.x >= 136.0 or _f > 300:
				_count = main.rocks.size()
				_goto("punch_rock")
		"punch_rock":
			if _f == 5:
				_tap("attack")
			if _f == 12:
				_shot("02_punch")
			if _f == 45:
				_results["rock_broken"] = main.rocks.size() == _count - 1
				_count = main.bunnies.size()
				_goto("hunt_bunny")
		"hunt_bunny":
			var near := _nearest(main.bunnies, h, 300.0)
			if near == null or main.bunnies.size() < _count or _f > 900:
				_results["bunny_punched"] = main.bunnies.size() < _count
				_count = main.rocks.size()
				_goto("break_boulder")
			else:
				var dx: float = near.position.x - h.position.x
				if absf(dx) > 18.0:
					Input.action_release("move_left" if dx > 0 else "move_right")
					Input.action_press("move_right" if dx > 0 else "move_left")
				elif _face(dx) and _f % 20 == 0:
					_tap("attack")
					_shot("03_bunny")
		"break_boulder":
			if h.position.x < 226.0 and _f < 300:
				Input.action_press("move_right")
			else:
				Input.action_release("move_right")
				if _f % 25 == 0:
					_tap("attack")
				if main.rocks.size() < _count or _f > 500:
					_results["boulder_broken"] = main.rocks.size() < _count
					_goto("swap")
		"swap":
			if _f == 30:
				_tap("swap")
			if _f == 45:
				_results["swapped_to_ellie"] = h.leader() == "ellie"
				_shot("04_swapped")
				_teleport(800.0)   # past the rock at column 46 (water splashes off rocks)
				_count = main.bunnies.size()
				_goto("water")
		"water":
			var near := _nearest(main.bunnies, h, 400.0)
			if near != null and _face(near.position.x - h.position.x) and _f % 20 == 0:
				_tap("attack")
			if _f == 50:
				_shot("05_water")
			if main.bunnies.size() < _count or _f > 900:
				_results["water_defeats_bunny"] = main.bunnies.size() < _count
				h.party.resize(1)          # simulate losing the buddy
				_teleport(560.0)
				_goto("crate")
		"crate":
			if _f < 120 and main.crate_touching(h.body_rect()) == null and h.carrying == null:
				Input.action_press("move_right")
			elif _f < 200 and h.carrying == null:
				Input.action_release("move_right")
				if _f % 10 == 0:
					_tap("attack")
			if h.carrying != null and not _results.has("crate_picked_up"):
				_results["crate_picked_up"] = true
				_shot("06_carry")
				_f = 200
			if _f == 215 and h.carrying != null:
				h.facing = -1
				_tap("attack")
			if _f == 290:
				_results["crate_brings_buddy_back"] = h.party.size() == 2
				if h.leader() != "ellie":
					h.party.reverse()
					h._refresh_texture()
				_teleport(890.0)
				_count = main.rocks.size()
				_goto("ellie_rock")
		"ellie_rock":
			if h.carrying == null and not _results.has("ellie_lifts_rock"):
				if main.rock_touching(h.body_rect()) == null and _f < 200:
					Input.action_press("move_right")
				else:
					_release_all()
					if _f % 10 == 0:
						_tap("attack")
				if _f > 260:
					_results["ellie_lifts_rock"] = false
					_goto("shop")
			elif h.carrying != null and not _results.has("ellie_lifts_rock"):
				_results["ellie_lifts_rock"] = h.carrying.kind == "rock" and main.rocks.size() == _count - 1
				_shot("06b_rock_lift")
				_f = 0
				_release_all()
				h.facing = 1
			elif _results.has("ellie_lifts_rock") and not _results.has("ellie_throws_rock"):
				if _f == 10:
					_tap("attack")
				if _f == 70:
					var rocks_left := 0
					for c in main.crates:
						if is_instance_valid(c) and c.kind == "rock":
							rocks_left += 1
					_results["ellie_throws_rock"] = h.carrying == null and rocks_left == 0
					_goto("shop")
		"shop":
			if _f == 2:
				main.bones = 20
				main.open_shop()
			if _f == 10:
				_shot("06c_shop")
			if _f in [20, 50, 80]:
				_tap("jump")              # buy the selected item
			if _f in [35, 65]:
				_tap("move_right")        # next item
			if _f == 110:
				_results["shop_buys_all"] = main.has_upgrade("zap") and main.has_upgrade("flame") and main.has_upgrade("shield") and main.bones == 6
				_tap("attack")            # close
			if _f == 130:
				_results["shop_closes"] = not get_tree().paused and not main.overlay.is_open()
				main.test_invuln = false
				var before: int = h.party.size()
				h.take_hit(h.position.x + 10.0)
				_results["shield_absorbs_hit"] = h.party.size() == before and h.member_hp[h.leader()] == 1
				main.test_invuln = true
			if _f == 230 and h.leader() == "ellie":
				_tap("attack")
			if _f == 242:
				var zaps := 0
				for c in main.get_children():
					if c.get("kind") == "zap":
						zaps += 1
				_results["zap_ball_fires"] = zaps > 0
				_shot("06d_zap")
				main.overlay.open("pause")
			if _f == 260:
				_shot("06e_paused")
				_tap("jump")
			if _f == 285:
				_results["pause_and_resume"] = not get_tree().paused and not main.overlay.is_open()
				var saved_bones: int = main.bones
				var saved_up: Dictionary = main.upgrades.duplicate()
				main.wipe_run()        # what dying does
				_results["death_wipes_run"] = main.bones == 0 and main.upgrades.is_empty() and h.max_hp == 1
				main.bones = saved_bones   # put them back so the boss test still uses the upgrades
				main.upgrades = saved_up
				h.refresh_upgrades()
				_teleport(main._arena_left - 30.0)
				_goto("boss")
		"boss":
			var b = main.boss
			if not main._arena_locked:
				Input.action_press("move_right")
			elif _barrel_stage < 3 and b != null and is_instance_valid(b):
				_results["boss_checkpoint_set"] = main.boss_checkpoint
				_barrel_test(h, b)
			elif _f > 30 and b != null and is_instance_valid(b):
				Input.action_release("move_right")
				if h.leader() != "ellie" and h.party.size() == 2:
					if _f % 30 == 0:
						_tap("swap")
				elif _face(b.position.x - h.position.x) and _f % 18 == 0:
					_tap("attack")
				if _f % 240 == 0:
					_shot("07_boss_%d" % (_f / 240))
			if main.jessica_free:
				_results["boss_defeated"] = true
				_results["jessica_freed"] = true
				_goto("rescued")
			elif _f > 2700:
				_results["boss_defeated"] = main.boss == null
				_results["jessica_freed"] = false
				_goto("done")
		"rescued":
			if _f == 90:
				_shot("08_rescued")
				_goto("done")
		"done":
			_finish()
			_phase = "finished"


## Pick up the arena barrel, wait for Big Teddy to wake up, throw it at him.
func _barrel_test(h, b) -> void:
	match _barrel_stage:
		0:
			var c: Node = null
			for t in main.crates:
				if is_instance_valid(t) and t.kind == "barrel" and t.state == "idle":
					c = t
					break
			if h.carrying != null:
				_release_all()
				_barrel_stage = 1
			elif c == null or _f > 400:
				_barrel_stage = 3
			elif main.crate_touching(h.body_rect()) != null and h.is_on_floor():
				_release_all()
				if _f % 10 == 0:
					_tap("attack")
			else:
				var dx: float = c.position.x - h.position.x
				Input.action_release("move_left" if dx > 0 else "move_right")
				Input.action_press("move_right" if dx > 0 else "move_left")
		1:
			if b.active and b.is_on_floor() and _face(b.position.x - h.position.x):
				_count = b.hp
				_tap("attack")
				_barrel_stage = 2
				_f = 0
		2:
			if b.hp < _count or _f > 150:
				_results["barrel_hits_boss"] = b.hp < _count
				_shot("07_barrel")
				_barrel_stage = 3
				_f = 31


func _nearest(list: Array, h, max_dx: float) -> Node:
	var best: Node = null
	for b in list:
		if is_instance_valid(b) and b.alive and absf(b.position.x - h.position.x) < max_dx:
			if best == null or absf(b.position.x - h.position.x) < absf(best.position.x - h.position.x):
				best = b
	return best


func _finish() -> void:
	var ok := true
	for k in _order:
		var v: bool = _results.get(k, false)
		print("AUTOTEST %s: %s" % [k, "ok" if v else "FAILED"])
		ok = ok and v
	print("AUTOTEST bones collected: %d" % main.bones)
	print("AUTOTEST PASS" if ok else "AUTOTEST FAIL")
	main.boss_checkpoint = false
	main._music.stop()   # a stream still playing at quit makes Godot log a (harmless) leak ERROR
	for v in main._voices:
		v.stop()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(0 if ok else 1)
