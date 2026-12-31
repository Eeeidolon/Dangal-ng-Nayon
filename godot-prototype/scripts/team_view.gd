class_name TeamView
extends Node2D
## What a battle of many needs besides the arena of a duel: how each blow of TeamSim looks,
## a ring under everyone's feet, a small health bar over their heads, and both teams along
## the top. Everything else is played by main.gd exactly like a duel.

const LEFT_ := Color("ffd166") ## the ring and the bar of each side
const RIGHT_ := Color("7fc4ff")
const TILE := 88.0

var main: Node
var sim: TeamSim
var camps := [0, 1] ## the village of each side
var over := Node2D.new() ## the bars, above the fighters
var hud := Control.new()
var tiles: Array = []
var _spans := {}


func _ready() -> void:
	draw.connect(_rings)
	over.draw.connect(_bars)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	over.hide()
	hud.hide()


## Works out a whole battle of the fighters standing ready, and hands it to main.
func plan(sheets: Array, left: int, value: int) -> void:
	_spans = {}
	sim = TeamSim.new(sheets, left, value)
	sim.stage = _dress
	sim.reach = _gap
	for i in sim.many:
		sim.leads[i] = _lead(i)
	main.result = sim.simulate()
	main.units = main.result.units
	main.strikes = sim.strikes
	main.falls = sim.falls
	var last := 0.0
	var loser := -1
	for s in sim.strikes:
		last = maxf(last, s.t)
		var f: Fighter = main.fighters[s.actor]
		if s.has("projectile"):
			var lie: Vector2 = s.get("lie", Vector2.ZERO)
			var from: Vector2 = s.get("from_place", place(s.actor, s.cue))
			var to: Vector2 = s.get("at_place", place(s.target, s.t))
			main._plan_shot(s, from, to, 0)
			if lie:
				s.lie = lie
			s.contact = to + Vector2(-s.side * (22 if s.effect == "block" else 4), -58) * Fighter.ART
		elif s.effect in ["hit", "block", "dodge"]:
			var tip: Vector2 = f.arm_points(Poses.sample(f.way, s.move, 0)).tip
			s.contact = place(s.actor, s.t) + Vector2(s.side * tip.x, tip.y) * Fighter.ART
			if s.has("cross"):
				s.contact = place(s.actor, s.t) + s.cross * Vector2(s.side, 1)
	for i in sim.falls:
		if sim.falls[i].t >= last - 1 and sim.side(i) != main.result.winner:
			loser = i
	main.ending = {"t": last + (0 if loser >= 0 else 600), "winner": main.result.winner, "loser": loser, "how": sim.falls[loser].how if loser >= 0 else "decision"}


## How a blow looks. The rules only said who, with what, and how it went.
func _dress(s: Dictionary) -> void:
	var roll := absi(hash([main.seed_value, int(s.n)])) >> 3
	var f: Fighter = main.fighters[s.actor]
	s.base = main._move_of(s, roll)
	s.move = main._variant(s.base, "", roll)
	s.reaction = main._reaction(s, main.fighters[s.target].type, roll >> 5)
	if s.reaction == "backflip": # no room for that in a crowd
		s.reaction = "dodge"
	s.windup = -Poses.start_of(f.way, s.move)
	if s.reaction == "dodge" and main.fighters[s.target].type in main.PASSES and roll % 5 < 2 and not s.has("projectile"):
		s.reaction = "past"
	if s.effect in ["hit", "block", "dodge"] and not s.has("projectile"):
		main._hurry(s, s.windup, s.lead + 30 if s.get("beat", 1) == 1 else BoutSim.BEAT)
		if s.has("beat"):
			return
	if s.effect in ["hit", "block", "dodge"] and not s.has("projectile"):
		s.gap = maxf(main._elbow_room(s.actor, s.target), _gap(s.actor, s.move) + (0.0 if s.effect == "hit" else 8 * Fighter.ART))


## How far away an opponent stands for the drawn weapon to touch them.
func _gap(i: int, move := "") -> float:
	var f: Fighter = main.fighters[i]
	if move:
		return (f.arm_points(Poses.sample(f.way, move, 0)).tip.x + 7) * Fighter.ART
	if not _spans.has(i): # the usual one
		var moves: Array = main.DATU_ATTACKS[f.type] if sim.datu[i] else {"archer": ["shove"], "javelin": ["shortThrust"]}.get(f.type, BoutSim.CYCLES[f.type])
		_spans[i] = moves.reduce(func(sum, m): return sum + _gap(i, m), 0.0) / moves.size()
	return _spans[i]


func _lead(i: int) -> float:
	var f: Fighter = main.fighters[i]
	var most := 440.0
	for m in BoutSim.CYCLES[f.type]:
		for v in Poses.VARIANTS.get(m, [m]):
			if Poses.has(f.type, v):
				most = maxf(most, -Poses.start_of(f.way, v) + 20)
	return minf(most, 640)


func place(i: int, ms: float) -> Vector2:
	var track: PackedVector2Array = sim.tracks[i]
	var x := clampf(ms / TeamSim.STEP, 0, track.size() - 1)
	var k := int(x)
	return track[k].lerp(track[mini(k + 1, track.size() - 1)], x - k)


func look(i: int, ms: float) -> float:
	var turns: PackedFloat32Array = sim.turns[i]
	return turns[clampi(int(ms / TeamSim.STEP), 0, turns.size() - 1)]


func up(i: int) -> bool:
	return not sim.falls.has(i) or main.time < sim.falls[i].t


func count(which: int) -> int:
	return range(sim.many).filter(func(i): return sim.side(i) == which and up(i)).size()


func camp(which: int) -> String:
	return main.FACTIONS[camps[which]]


## Both teams along the top, everyone with a face, a name and their health.
func fill(ids: Array) -> void:
	for c in hud.get_children():
		hud.remove_child(c)
		c.queue_free()
	tiles = []
	for which in 2:
		var mine := range(ids.size()).filter(func(i): return sim.side(i) == which)
		var plate := Panel.new()
		plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		plate.size = Vector2(mine.size() * TILE + 26, 116)
		plate.position = Vector2(10 if which == 0 else 1270 - plate.size.x * main.SMALL, 8)
		plate.scale = Vector2(main.SMALL, main.SMALL)
		plate.add_theme_stylebox_override("panel", Lodge.skin("frame", 13))
		hud.add_child(plate)
		for k in mine.size():
			var i: int = mine[k]
			var tile := Control.new()
			tile.position = Vector2(13 + (k if which == 0 else mine.size() - 1 - k) * TILE, 0)
			tile.size = Vector2(TILE, 116)
			plate.add_child(tile)
			for part in [[Lodge.cloth(Lodge.faction_of(ids[i])), 0], [Lodge.portrait(ids[i]), 0]]:
				var p := TextureRect.new()
				p.texture = part[0]
				p.texture_filter = Lodge.SOFT
				p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				p.position = Vector2((TILE - 56) / 2, 16)
				p.size = Vector2(56, 56)
				p.flip_h = which == 1
				tile.add_child(p)
			var name_: Label = main._label(tile, Rect2(1, 71, TILE - 2, 18), 17, HORIZONTAL_ALIGNMENT_CENTER)
			name_.add_theme_constant_override("outline_size", 4)
			main._fit(name_, main.NAMES[ids[i]], 17)
			var bars := []
			for part in [[Color("150a06"), 89, 13], [Color("f0c987"), 90, 6], [LEFT_ if which == 0 else RIGHT_, 90, 6], [Color.WHITE, 97, 4]]:
				var bar := ColorRect.new()
				bar.color = part[0]
				bar.position = Vector2(7, part[1])
				bar.size = Vector2(TILE - 14, part[2])
				tile.add_child(bar)
				bars.append(bar)
			tiles.append([tile, bars])


func advance() -> void:
	queue_redraw()
	over.queue_redraw()
	for i in tiles.size():
		var full: float = main.units[i].max_hp
		for k in 2:
			tiles[i][1][k + 1].size.x = (TILE - 14) * (main.hp_shown[i] if k == 0 else main.hp[i]) / full
		tiles[i][1][3].size.x = (TILE - 14) * main.earned_shown[i]
		tiles[i][1][3].color = main.skill_tint(main.earned_shown[i], main.time)
		tiles[i][0].modulate = Color.WHITE if up(i) else Color(0.5, 0.45, 0.45, 0.8)


func _rings() -> void:
	for i in main.fighters.size():
		if not up(i):
			continue
		var f: Fighter = main.fighters[i]
		draw_set_transform(f.position, 0, Vector2(1, 0.34))
		var tint := LEFT_ if sim.side(i) == 0 else RIGHT_
		draw_arc(Vector2.ZERO, 45, 0, TAU, 40, Color(0.1, 0.04, 0.02, 0.55), 9)
		draw_arc(Vector2.ZERO, 45, 0, TAU, 40, tint, 5)


func _bars() -> void:
	for i in main.fighters.size():
		if not up(i):
			continue
		var f: Fighter = main.fighters[i]
		var share: float = main.hp[i] / float(main.units[i].max_hp)
		var at := (f.position + Vector2(-27, -172 * f.tall - f.pose.air * Fighter.ART)).round()
		over.draw_rect(Rect2(at - Vector2(2, 2), Vector2(58, 14)), Color("1a0c07"))
		over.draw_rect(Rect2(at, Vector2(54 * share, 6)), LEFT_ if sim.side(i) == 0 else RIGHT_)
		over.draw_rect(Rect2(at + Vector2(0, 7), Vector2(54 * main.earned_shown[i], 3)), main.skill_tint(main.earned_shown[i], main.time))
