extends Node
## Automated playtest bot. Run:  godot -- --autotest   (add --shots to also save screenshots)
## Drives Tigey through the demo and checks: rock breaks, bunny is defeated, boulder is cleared.
## Prints AUTOTEST PASS / AUTOTEST FAIL and exits with code 0 / 1.

var main: Node
var _frame := 0
var _phase := "walk_to_rock"
var _phase_frames := 0
var _rocks_at_start := 0
var _bunnies_at_start := 0
var _results := {}
var _shots := false


func _ready() -> void:
	_rocks_at_start = main.rocks.size()
	_bunnies_at_start = main.bunnies.size()
	main.player.health = 99   # test the mechanics, not the difficulty (avoids flaky reloads)
	_shots = "--shots" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
	print("AUTOTEST start: rocks=%d bunnies=%d" % [_rocks_at_start, _bunnies_at_start])


func _release_all() -> void:
	for a in ["move_left", "move_right", "jump", "punch"]:
		Input.action_release(a)


func _tap(action: String) -> void:
	Input.action_press(action)
	get_tree().create_timer(0.05).timeout.connect(func(): Input.action_release(action))


func _goto(p: String) -> void:
	_release_all()
	_phase = p
	_phase_frames = 0


func _shot(name: String) -> void:
	if _shots:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("user://shot_%s.png" % name)
		print("AUTOTEST shot saved: ", ProjectSettings.globalize_path("user://shot_%s.png" % name))


func _physics_process(_d: float) -> void:
	_frame += 1
	_phase_frames += 1
	var p = main.player
	match _phase:
		"walk_to_rock":
			if _phase_frames == 20:
				_shot("01_start")
			Input.action_press("move_right")
			if p.position.x >= 136.0 or _phase_frames > 300:
				_goto("punch_rock")
		"punch_rock":
			if _phase_frames == 5:
				_tap("punch")
			if _phase_frames == 10:
				_shot("02_punch")
			if _phase_frames == 40:
				_results["rock_broken"] = main.rocks.size() == _rocks_at_start - 1
				_goto("hunt_bunny")
		"hunt_bunny":
			var near := _nearest_bunny(p)
			if near == null:
				_results["bunny_defeated"] = main.bunnies.size() < _bunnies_at_start
				_goto("clear_boulder")
			elif _phase_frames > 900:
				_results["bunny_defeated"] = false
				_goto("clear_boulder")
			else:
				var dx: float = near.position.x - p.position.x
				if absf(dx) > 18.0:
					Input.action_release("move_left" if dx > 0 else "move_right")
					Input.action_press("move_right" if dx > 0 else "move_left")
				else:
					_release_all()
					if p.facing != (1 if dx > 0 else -1):
						Input.action_press("move_right" if dx > 0 else "move_left")
					elif _phase_frames % 20 == 0:
						_tap("punch")
						if _phase_frames % 60 == 0:
							_shot("03_bunny")
		"clear_boulder":
			Input.action_press("move_right")
			if _phase_frames % 50 == 1:
				Input.action_press("jump")
			if _phase_frames % 50 == 30:
				Input.action_release("jump")
			if _phase_frames == 60:
				_shot("04_boulder")
			if p.position.x > 16 * 16 + 40 or _phase_frames > 600:
				_results["boulder_cleared"] = p.position.x > 16 * 16 + 40
				_goto("done")
		"done":
			_shot("05_end")
			_finish()
			_phase = "finished"


func _nearest_bunny(p) -> Node:
	var best: Node = null
	for b in main.bunnies:
		if is_instance_valid(b) and b.alive and b.position.x < 300.0:
			if best == null or absf(b.position.x - p.position.x) < absf(best.position.x - p.position.x):
				best = b
	return best


func _finish() -> void:
	var ok := true
	for k in ["rock_broken", "bunny_defeated", "boulder_cleared"]:
		var v: bool = _results.get(k, false)
		print("AUTOTEST %s: %s" % [k, "ok" if v else "FAILED"])
		ok = ok and v
	print("AUTOTEST hits taken: %d" % (99 - main.player.health))
	print("AUTOTEST PASS" if ok else "AUTOTEST FAIL")
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(0 if ok else 1)
