extends SceneTree
## Combat rules shared by duels and team battles.


func _init() -> void:
	var pair := [_fighter("blade", "Blade"), _fighter("staff", "Staff")]
	var teams := [pair[0], _fighter("shield", "Shield"), pair[1], _fighter("spear", "Spear")]
	var failed := false
	for size in [1, 2]:
		var seen := {"combo": false, "counter": false, "clash": false, "linked skill": false, "finish": false, "clash won": false}
		for n in 32:
			var sim: BoutSim = BoutSim.new(pair, n) if size == 1 else TeamSim.new(teams, size, n)
			var result := sim.simulate()
			var told := _look(result.events, size)
			if told:
				printerr("%s in %dv%d, seed %d" % [told, size, size, n])
				failed = true
			var again: BoutSim = BoutSim.new(pair, n) if size == 1 else TeamSim.new(teams, size, n)
			if again.simulate().events.map(func(e): return e.text) != result.events.map(func(e): return e.text):
				printerr("Not the same twice in %dv%d, seed %d" % [size, size, n])
				failed = true
			for e: Dictionary in result.events:
				if e.get("finish", false):
					seen.finish = true
				if e.has("bested"):
					seen["clash won"] = true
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


## A clash counts its beats and its winner strikes next; no string is longer than its class
## allows; in a duel whoever is being struck in a string does not strike in between.
func _look(events: Array, size: int) -> String:
	var beat := {}
	var owed := -1
	for k in events.size():
		var e: Dictionary = events[k]
		if not e.effect in ["hit", "block", "dodge"]:
			continue
		if size == 1 and owed >= 0:
			if e.actor != owed or not e.has("bested") or e.effect != "hit":
				return "The winner of a clash does not get through"
			owed = -1
		if e.has("beat"):
			var last: int = beat.get(e.actor, 0)
			if e.beat != last + 1:
				return "A clash skips from beat %d to %d" % [last, e.beat]
			beat[e.actor] = 0 if e.beat == e.beats else e.beat
			if e.beat == e.beats:
				owed = e.winner
		elif e.get("step", 1) > 5:
			return "A string of %d" % e.step
		if size == 1 and e.get("step", 1) > 1 and k and not e.has("bested") and events[k - 1].actor != e.actor and events[k - 1].effect in ["hit", "block", "dodge"]:
			return "A string is broken into"
	return ""


func _fighter(kind: String, title: String) -> Dictionary:
	return {"type": kind, "name": title, "personality": 1, "stance": "balanced", "attributes": BoutSim.PROFILES[kind]}
