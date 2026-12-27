extends SceneTree
## Which music plays where: menu, village, campaign fight, quick battle, rematch, replay and
## back to the menu. Nothing starts anew between screens that share a loop, two loops are
## only heard while one gives way, and every fight has one tune at its end.
## godot --headless --path . --script tests/music.gd -- village|quick|campaign|loudness|all [folder for pictures]
## Two or more at once need a folder of their own each: XDG_DATA_HOME=/tmp/a godot ...

var main
var failed := 0
var most := 0 ## loops at once
var over_tune := 0 ## frames in which a loop played under a tune


func _check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		print("FAILED ", what)


func _wait(seconds: float) -> void:
	var until := Time.get_ticks_msec() + seconds * 1000
	while Time.get_ticks_msec() < until:
		await process_frame
		_look()


func _look() -> void:
	var heard: Array = main.music.heard()
	most = maxi(most, heard.size())
	if main.music.cue_playing() and heard and main.music.now == "":
		over_tune += 1


func _expect(where: String, log_: Array, playing: Array) -> void:
	await _wait(2.0)
	_check(main.music.log_ == log_, "%s: started %s, not %s" % [where, main.music.log_, log_])
	_check(main.music.heard() == playing, "%s: hears %s, not %s" % [where, main.music.heard(), playing])
	main.music.log_.clear()


## Runs the fight on to its end, the last seconds as fast as they are played.
func _finish() -> void:
	while main.time < main.ending.t - 700:
		main.step(0.05)
	for i in 1500:
		if main.ended:
			break
		await process_frame
		_look()
	_check(main.ended, "the fight ends")


func _shot(what: String) -> void:
	if OS.get_cmdline_user_args().size() > 1:
		for i in 4:
			await process_frame
		root.get_texture().get_image().save_png("%s/music_%s.png" % [OS.get_cmdline_user_args()[1], what])


## The button for the loudness lies on nothing else.
func _clear(where: String) -> void:
	await process_frame
	var here: Rect2 = main.loudness.opener.get_global_rect()
	_check(Rect2(0, 0, 1280, 720).encloses(here), "%s: on the screen" % where)
	for c in main.find_children("*", "Control", true, false):
		if c != main.loudness.opener and c.is_visible_in_tree() and (c is Button or c is Label and c.text or c is Panel) \
				and c.size.x < 1280 and not (main.lodge.visible and main.village.ui.is_ancestor_of(c)) and c.get_global_rect().intersects(here): # the hall hides the village
			_check(false, "%s: the Sound button on %s %s" % [where, c, c.get_global_rect()])


func _tune() -> String:
	return "victory" if main.ending.winner == 0 else "defeat"


func _init() -> void:
	var keys := [Tribe.KEY, Care.KEY, Season.KEY, SoundBoard.KEY]
	var were := keys.map(Tribe.take)
	for key in keys:
		Tribe.put(key, "")
	seed(4)
	main = load("res://game.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var board = main.village.season
	_check(board.first_page, "the first page is the menu")
	_check(SoundBoard.levels == SoundBoard.USUAL, "the usual loudness")
	await _expect("menu", ["menu"], ["menu"])

	for part in [_village, _quick, _campaign, _loudness]:
		if OS.get_cmdline_user_args().is_empty() or OS.get_cmdline_user_args()[0] in ["all", String(part.get_method()).trim_prefix("_")]:
			await part.call()
	_check(most <= 2, "%d loops at once" % most)
	_check(over_tune == 0, "a loop under a tune for %d frames" % over_tune)

	for i in keys.size():
		Tribe.put(keys[i], were[i] if were[i] else "")
	print("failures ", failed)
	quit()


func _village() -> void:
	# The free village and its screens share one loop.
	main._play(false)
	await _expect("free village", ["village"], ["village"])
	for door in ["enter", "leave"]:
		if door == "enter":
			main.lodge.open("olive-rattan-blade-a")
		else:
			main.lodge.hide()
		await _wait(0.4)
	main._leave_village("")
	await _expect("village hall and face to face", [], ["village"])
	_check(main.matchup.visible, "face to face before the fight")
	main.matchup.body.get_node("begin").pressed.emit()
	await _expect("free fight", ["arena"], ["arena"])
	await _finish()
	await _expect("its end", [_tune()], [])
	main._open_lodge()
	await _expect("the hall over the result", ["village"], ["village"])
	main.lodge.hide()
	await _expect("and the result again", [], ["village"])
	main.buttons.replay.pressed.emit()
	await _expect("a replay", ["arena"], ["arena"])
	await _finish()
	await _expect("a replay ends without a tune", [], [])
	main._open_village()
	await _expect("home", ["village"], ["village"])
	main.village.season.start()
	await _expect("back to the menu", ["menu"], ["menu"])


func _quick() -> void:
	# Quick battles, one against one and many against many.
	for many in [1, 3]:
		main.quick_battle()
		main.quick._size_to(many)
		await _expect("quick battle board", [], ["menu"])
		main.quick.hide()
		main.quick_start()
		if many == 1:
			await _expect("quick battle face to face", [], ["menu"])
			main.matchup.body.get_node("begin").pressed.emit()
		await _expect("quick battle", ["arena"], ["arena"])
		await _finish()
		await _expect("quick battle ends", [_tune()], [])
		main.buttons.fight.pressed.emit()
		await _expect("rematch", ["arena"], ["arena"])
		await _finish()
		await _expect("rematch ends", [_tune()], [])
		for twice in 2:
			main.buttons.replay.pressed.emit()
			await _expect("quick replay", ["arena"], ["arena"])
			await _finish()
			await _expect("quick replay ends", [], [])
		main.buttons.village.pressed.emit()
		await _expect("quick battle to the menu", ["menu"], ["menu"])

	# A rematch at once, while the tune still waits or plays.
	main.quick_battle()
	main.quick.hide()
	main.quick_start()
	await _wait(1.0)
	await _finish()
	main.buttons.fight.pressed.emit()
	await _wait(1.0)
	_check(not main.music.cue_playing(), "a tune gives way to the next fight")
	_check(main.music.heard() == ["arena"], "and its loop plays")
	main.leave_quick()
	await _wait(2.0)
	main.music.log_.clear()


func _campaign() -> void:
	# The campaign, from its first page to a fight and home.
	main.village.season.found()
	await _expect("choosing a village", ["village"], ["village"])
	Season.begin(0, Fighter.data.order.slice(0, 3))
	main.village.to_play.emit(true)
	await _expect("the first morning", [], ["village"])
	Season.s.seen = true
	main.village.season.now()
	await _expect("today", [], ["village"])
	if Season.s.offers.is_empty():
		Season.s.offers = [{"from": 1, "foe": Season.s.rivals[1][0], "grade": 0, "days": 3}]
	Season.accept(0, Season.s.team[0])
	main._campaign_fight()
	await _expect("campaign face to face", [], ["village"])
	main.matchup.body.get_node("begin").pressed.emit()
	await _expect("campaign fight", ["arena"], ["arena"])
	await _finish()
	await _expect("campaign fight ends", [_tune()], [])
	main.buttons.replay.pressed.emit()
	await _expect("campaign replay", ["arena"], ["arena"])
	await _finish()
	await _expect("campaign replay ends", [], [])
	main._reply("help" if main.ending.winner == 0 else "")
	await _expect("home from the campaign fight", ["village"], ["village"])
	main.village.season.start()
	await _expect("campaign to the menu", ["menu"], ["menu"])


func _loudness() -> void:
	# The loudness of both, kept, and never on anything else.
	var loud: SoundBoard = main.loudness
	await _clear("menu")
	main.village.season.hide()
	await _clear("village")
	main.village.choice.open()
	await _clear("factions")
	main.village.choice.hide()
	main.village.infirmary.open()
	await _clear("patients")
	main.village.infirmary.hide()
	for page in ["tree", "sheet"]:
		main.lodge.open("olive-rattan-blade-a", page)
		await _clear("hall, %s" % page)
		await _shot("hall_%s" % page)
	main.lodge.hide()
	main._open_picker(0)
	await _clear("picker")
	await _shot("picker")
	main.picker.hide()
	main.village.season.found()
	await _clear("campaign")
	for many in [1, 5]:
		main.quick_battle()
		main.quick._size_to(many)
		await _clear("quick battle board")
		main.quick.hide()
		main.quick_start()
		await process_frame
		await _clear("quick battle")
		main.matchup.hide()
		main.unseen = false
		await _finish()
		await _clear("quick battle ended")
		main.leave_quick()
	main._play(false)
	main._leave_village("olive-rattan-blade-a")
	await process_frame
	main.matchup.hide()
	main.unseen = false
	await _finish()
	await _clear("free fight ended, with every button")
	await _shot("ended")
	main._open_village()
	loud.opener.pressed.emit()
	await _shot("sound")
	for k in 3:
		loud.body.get_node("MusicLess").pressed.emit()
	loud.put("Effects", 0)
	_check(SoundBoard.levels == {"Music": 4, "Effects": 0}, "both changed: %s" % SoundBoard.levels)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")) and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "only the effects are off")
	SoundBoard.levels = {}
	SoundBoard.restore()
	_check(SoundBoard.levels == {"Music": 4, "Effects": 0}, "both kept: %s" % SoundBoard.levels)
	for bad in ["nonsense", "[]", "{\"Music\": 99, \"Effects\": \"x\"}"]:
		Tribe.put(SoundBoard.KEY, bad)
		SoundBoard.restore()
		_check(SoundBoard.levels.Music in [7, 10] and SoundBoard.levels.Effects == 10, "a damaged file: %s" % SoundBoard.levels)
	loud.body.get_node("done").pressed.emit()
	_check(not loud.body.visible, "closed")
	for p in main.find_children("*", "AudioStreamPlayer", true, false):
		_check(p.bus == (&"Music" if p.get_parent() == main.music else &"Crowd" if p.get_parent() == main.crowd else &"Effects"), "%s on its bus" % p)
