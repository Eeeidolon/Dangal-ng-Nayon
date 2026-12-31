extends SceneTree
## How lively the fights are as shown, in numbers that can be laid beside those of another
## game: blows a minute, silences, strings, counters, clashes, how fast somebody closes in.
## godot --headless --path . --script tests/lively.gd -- 1 60   (on each side, fights)

func _init() -> void:
	Tribe.saving = false
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.set_process(false)
	var a := OS.get_cmdline_user_args()
	var size := int(a[0])
	var count := int(a[1])
	var folk: Array = Fighter.data.order.filter(func(id): return not id.begins_with("datu"))
	var n := {"sec": 0.0, "blows": 0, "silent": 0.0, "pause": 0.0, "clash": 0, "beats": 0, "string": 0.0, "long": 0, "strings": 0, "lead": 0, "counter": 0, "dodge": 0, "hit": 0, "block": 0, "rush": 0}
	var links := []
	var answers := []
	var closing := []
	for f in count:
		seed(f)
		var both := []
		for k in size * 2:
			var id: String = folk[(f * 11 + k * 17 + f / 5) % folk.size()]
			while id in both:
				id = folk[(folk.find(id) + 1) % folk.size()]
			both.append(id)
		main.picked = [both[0], both[1]]
		main.teams = [] if size == 1 else [both.slice(0, size), both.slice(size)]
		main.new_fight(f + 1)
		var last := 1600.0
		var gap := 0.0
		var top := 0
		var ahead := 0
		var run := {}
		var dodged := {}
		for s in main.strikes:
			if not s.effect in ["hit", "block", "dodge"]:
				continue
			n.blows += 1
			n[s.effect] += 1
			gap = maxf(gap, s.t - last)
			n.silent += maxf(0.0, s.t - last - 700)
			last = s.t
			if s.get("clash", false):
				n.beats += 1
				n.clash += int(s.get("beat", 1) == 1)
			n.rush += int(s.get("rush", false))
			if s.get("counter", false) or s.get("skill", "") == "skirmisher":
				n.counter += 1
				if dodged.has(s.actor):
					answers.append(s.t - dodged[s.actor])
			if s.effect == "dodge":
				dodged[s.target] = s.t
			if s.get("step", 1) > 1 and run.has(s.actor):
				links.append(s.t - run[s.actor][0])
				run[s.actor] = [s.t, run[s.actor][1] + 1]
			else:
				run[s.actor] = [s.t, 1]
				n.strings += 1
			n.long += int(run[s.actor][1] == 3)
			top = maxi(top, run[s.actor][1])
			if s.has("hp") and size == 1:
				var d: float = float(s.hp[0]) / main.units[0].max_hp - float(s.hp[1]) / main.units[1].max_hp
				if absf(d) > 0.04 and signi(int(signf(d))) != ahead:
					n.lead += int(ahead != 0)
					ahead = int(signf(d))
		n.sec += (main.ending.t - 1600) / 1000.0
		n.pause += gap / 1000.0
		n.string += top
		for i in main.fighters.size(): # the fastest quarter second of everyone
			var best := 0.0
			for ms in range(1600, int(main.ending.t), 125):
				best = maxf(best, main._place(i, ms).distance_to(main._place(i, ms + 250)) * 4)
			closing.append(best)
	links.sort()
	answers.sort()
	closing.sort()
	var mid := func(l): return l[l.size() / 2] if l else 0
	print("LIVELY %dv%d  %.0f s  blows/min %.0f  silent %.0f%%  longest pause %.1f s  strings: longest %.1f, of three or more %.1f a fight, blow to blow %d ms  counters %.1f after %d ms  clashes %.1f of %.1f beats  rushes %.1f  lead changes %.1f  hit %.0f%% block %.0f%% dodge %.0f%%  top speed %d px/s" % [size, size, n.sec / count, n.blows / n.sec * 60, 100 * n.silent / n.sec / 1000, n.pause / count, n.string / count, float(n.long) / count, mid.call(links), float(n.counter) / count, mid.call(answers), float(n.clash) / count, float(n.beats) / maxf(1, n.clash), float(n.rush) / count, float(n.lead) / count, 100.0 * n.hit / n.blows, 100.0 * n.block / n.blows, 100.0 * n.dodge / n.blows, mid.call(closing)])
	quit()
