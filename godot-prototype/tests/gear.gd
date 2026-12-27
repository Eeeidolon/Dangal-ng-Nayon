extends SceneTree
## Better weapons, shields, armor and training yards: every tier has its picture, hands find
## the same place on it, and whoever owns it carries it in the arena.
## godot --headless --path . --script tests/gear.gd

var wrong := 0

func check(ok: bool, words: String) -> void:
	if not ok:
		wrong += 1
		print("PROBLEM ", words)


func _init() -> void:
	Tribe.saving = false
	Fighter.open()
	var pieces := 0
	for who: String in Fighter.data.parts:
		check(Wardrobe.dress(who).parts == Fighter.data.parts[who], who + " changed without better gear")
		var plain: Dictionary = Fighter.data.parts[who]
		for tier in [1, 2, 3]:
			var worn: Dictionary = Wardrobe.dress(who, [tier, tier]).parts
			check(worn.keys() == plain.keys(), who + " has other parts")
			var better := worn.keys().filter(func(p): return worn[p].has("sheet"))
			var wanted := []
			if who.begins_with("olive"):
				wanted = ["weapon", "shield"].filter(func(p): return plain.has(p))
				if not plain.has("shield"):
					wanted += ["chest", "near_upper", "near_fore", "far_upper", "far_fore"]
			better.sort()
			wanted.sort()
			check(better == wanted, "%s tier %d wears %s" % [who, tier, better])
			for p in better:
				pieces += 1
				var a: Dictionary = plain[p]
				var b: Dictionary = worn[p]
				var bone := func(m): return Vector2(m.b[0] - m.a[0], m.b[1] - m.a[1])
				check(bone.call(a).distance_to(bone.call(b)) < 1, "%s %s %d has other joints" % [who, p, tier])
				var im: Image = b.sheet.get_image()
				for layer in ["ink", "fill"]:
					check(Rect2i(Vector2i.ZERO, im.get_size()).encloses(Rect2i(int(b[layer][0]), int(b[layer][1]), int(b.size[0]), int(b.size[1]))), "%s %s off the sheet" % [who, p])
				if p == "weapon": # something to hold where the hand is
					var at: Vector2 = Vector2(b.fill[0] + b.a[0], b.fill[1] + b.a[1]) + bone.call(b) * (0.3 if Fighter.data.bodies[who].style in ["spear", "staff", "heavy", "javelin"] else 0.0)
					check(im.get_pixelv(Vector2i(at)).a > 0.5, "%s %d holds air" % [who, tier])
	print("checked %d pieces" % pieces)

	var main = load("res://game.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame
	var team := ["olive-rattan-blade-a", "olive-rattan-shield-b", "olive-rattan-brawler-a"]
	Season.begin(0, team)
	var village = main.village
	village.enter(0)
	main.picked = [team[0], "rust-sand-spear-a"]
	main.new_fight(5)
	check(main.fighters[0].arms == [0, 0], "starts with better gear")
	Tribe.of(team[0]).gear = {"weapon": 1, "guard": 0}
	Tribe.of(team[0]).level = 9
	for k in 3: # the points that open Fine work
		for node in Tribe.nodes():
			if Tribe.spent(team[0]) < Tribe.GATES[1]:
				Tribe.learn(team[0], node)
	main.new_fight(5, true)
	check(main.fighters[0].arms == [0, 0], "a replay shows gear of later")
	main.new_fight(6)
	check(main.fighters[0].arms == [1, 0], "does not carry what they own")
	for level in [1, 2]:
		Care.gold = 500
		if level == 2: # bought while the Datu is indoors
			village._step_in("requests")
		check(Season.improve(), "cannot improve the yard")
		village.better_yard()
		if village.inside:
			check(village.yard_due, "nothing waits outside")
			village._step_out()
		for i in 3:
			await process_frame
		var targets: Array = village.layout.pieces.filter(func(p): return p.target)
		check(targets.size() == 2 and targets.all(func(p): return p.has("sheet")), "yard %d has the wrong targets" % level)
		check(not village.yard_due, "yard %d still waits" % level)
		check(village.things.size() == village.actors.get_children().filter(func(c): return c is Sprite2D).size(), "old pieces stand about")
		for place in village.layout.places: # everyone still finds the way there
			var way: Array = village.grid.get_id_path(village._near_tile(village._vec(village.layout.spawn)), village._near_tile(village._vec(village.layout.places[place].at)))
			check(not way.is_empty(), "no way to %s" % place)
	Season.on = false
	village.enter(0)
	check(village._yard() == 0, "the Free Village has the yard of the campaign")
	print("gear: %d problems" % wrong)
	quit(int(wrong > 0))
