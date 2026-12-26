extends SceneTree
## In team battles nobody may stand about while others fight, as archers once did who could not
## reach a spent arrow. godot --headless --path . --script tests/idle.gd -- [battles]


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var kinds: Array = ["archer", "javelin", "archer", "javelin"] + BoutSim.CLASSES.keys()
	var longest := 0.0
	var idle := 0
	for n in int(a[0]) if a.size() else 120:
		seed(n)
		var all := []
		for k in 8:
			var kind: String = kinds.pick_random()
			all.append({"type": kind, "personality": 1, "stance": "balanced", "skills": [], "name": "%s %d" % [kind, k], "attributes": BoutSim.PROFILES[kind]})
		var sim := TeamSim.new(all, 4, n)
		sim.simulate()
		for i in 8:
			var end: float = sim.falls[i].t if sim.falls.has(i) else sim.clock - 700
			var from := TeamSim.OPENING * 1.0
			for t in range(int(TeamSim.OPENING / 25) + 8, int(end / 25), 8):
				if sim.tracks[i][t].distance_to(sim.tracks[i][t - 1]) > 0.4 or sim.strikes.any(func(s): return (s.actor == i or s.target == i) and absf(s.t - t * 25) < 900):
					from = t * 25.0
				elif t * 25.0 - from > 5000:
					print("battle %d: %s does nothing at %d" % [n, all[i].name, t * 25])
					idle += 1
					break
				longest = maxf(longest, t * 25.0 - from)
	print("nobody idle checked, longest %.1f s, problems %d" % [longest / 1000, idle])
	quit()
