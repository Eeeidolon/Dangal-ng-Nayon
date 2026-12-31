extends SceneTree
## Combat rules shared by duels and team battles.


func _init() -> void:
	var pair := [_fighter("blade", "Blade"), _fighter("staff", "Staff")]
	var teams := [pair[0], _fighter("shield", "Shield"), pair[1], _fighter("spear", "Spear")]
	var failed := false
	for size in [1, 2]:
		var seen := {"combo": false, "counter": false, "clash": false, "linked skill": false}
		for n in 32:
			var sim: BoutSim = BoutSim.new(pair, n) if size == 1 else TeamSim.new(teams, size, n)
			var result := sim.simulate()
			for e: Dictionary in result.events:
				if e.get("step", 1) > 1:
					seen.combo = true
					if e.get("skill", "") == "blade":
						seen["linked skill"] = true
				if e.get("counter", false):
					seen.counter = true
				if e.get("clash", false):
					seen.clash = true
					if e.effect != "block" or e.get("damage", 0) != 0 or e.has("projectile"):
						printerr("Invalid clash in %dv%d, seed %d" % [size, size, n])
						failed = true
		for feature in seen:
			if not seen[feature]:
				printerr("Missing %s in %dv%d" % [feature, size, size])
				failed = true
		print("%dv%d exchanges: %s" % [size, size, seen])
	quit(int(failed))


func _fighter(kind: String, title: String) -> Dictionary:
	return {"type": kind, "name": title, "personality": 1, "stance": "balanced", "attributes": BoutSim.PROFILES[kind]}
