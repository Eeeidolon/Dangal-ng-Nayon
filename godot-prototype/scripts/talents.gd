class_name Talents
extends RefCounted
## A talent tree for each class, and one for the Datus: three paths of four skills.
## A skill is [Filipino name, English name, icon, what it does]. BoutSim reads the
## last part directly and describe() turns it into words, so they always agree.
##
## "on" says when it counts: atk (your attack), land (your hit), def (an attack on
## you), block and dodge (just after you did), self (always).
## Limits: with (kind of move), step (later combo strikes), after (what happened to
## you last), first, every (that many hits), low and high (your health), weak (theirs).

const MOVES := {
	"bash": ["shield bashes", ["shieldBash"]], "swordcut": ["sword cuts", ["shieldCut"]],
	"lunge": ["lunges", ["knifeLunge"]], "knife": ["jabs and cuts", ["knifeJab", "knifeCut"]],
	"thrust": ["long thrusts", ["spearThrust"]], "close": ["sweeps and close jabs", ["spearSweep", "spearJab", "spearCloseJab"]],
	"cut": ["cuts and sweeps", ["bladeCut", "bladeSweep"]],
	"chop": ["chops", ["chop"]], "haft": ["haft strikes", ["haft"]],
	"punch": ["punches", ["punch"]], "body": ["body blows", ["body"]], "elbow": ["elbows", ["elbow"]], "kick": ["kicks", ["kick"]],
	"swing": ["swings", ["staffSwing"]], "sweep": ["low sweeps", ["staffSweep"]], "poke": ["jabs and butt strikes", ["staffJab", "butt"]],
	"aimed": ["aimed shots", ["aim"]], "quick": ["quick shots", ["quickShot"]], "shove": ["bow shoves", ["shove"]],
	"cast": ["throws", ["cast"]], "handheld": ["thrusts and sidearm cuts", ["shortThrust", "sidearm"]],
}

const BREATH := ["Huling Hininga", "Last Breath", "hininga", {"on": "self", "breath": true}]
const MASTER := ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.3, "mighty": 0.35}]
const HIDE := ["Balat Kalabaw", "Carabao Hide", "kalabaw", {"on": "def", "less": 0.08}]

## Class -> paths: name, English, aim, the three attributes of its small steps, skills.
const TREES := {
	"shield": [
		["Muog", "Fortress", "Nothing gets past the shield", [5, 3, 4], [
			["Tindig", "Firm Stance", "tindig", {"on": "def", "step": 2, "block": 0.16}], ["Balat Kalabaw", "Carabao Hide", "kalabaw", {"on": "def", "less": 0.09}],
			["Pader", "The Wall", "wall", {"on": "def", "low": true, "block": 0.12}], BREATH]],
		["Ganti", "Payback", "Every caught blow is answered", [3, 4, 5], [
			["Bangga", "Ram", "shield", {"on": "land", "with": "bash", "stun": 470}],
			["Ganti", "Payback", "ganti", {"on": "atk", "after": "block", "dmg": 0.33}],
			["Sagot", "Quick Answer", "bawi", {"on": "block", "hasten": 1050}], ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.35, "mighty": 0.41}]]],
		["Talim", "The Edge", "The sword behind the shield", [4, 0, 2], [
			["Matalas", "Keen Edge", "blade", {"on": "atk", "with": "swordcut", "dmg": 0.19}],
			["Siwang", "The Gap", "target", {"on": "atk", "with": "swordcut", "sure": 0.05}],
			["Sunod", "Follow Through", "bagsik", {"on": "self", "combo": 0.3}],
			["Hatol", "Verdict", "skull", {"on": "atk", "weak": true, "dmg": 0.47}]]],
	],
	"spear": [
		["Layo", "Distance", "Keep them at the point of the spear", [0, 4, 3], [
			["Habang Sibat", "Long Reach", "spear", {"on": "atk", "with": "thrust", "sure": 0.03}],
			["Tuhog", "Skewer", "dugo", {"on": "atk", "with": "thrust", "dmg": 0.08}],
			["Harang", "Bar the Way", "hand", {"on": "land", "with": "thrust", "stun": 380}], MASTER]],
		["Hampas", "The Swing", "Dangerous even up close", [4, 2, 0], [
			["Pihit", "Pivot", "bawi", {"on": "self", "tempo": 0.8}],
			["Hampas", "Hard Swing", "bagsik", {"on": "atk", "with": "close", "dmg": 1.07}],
			["Masikip", "Tight Quarters", "target", {"on": "atk", "with": "close", "sure": 0.3}],
			["Buhawi", "Whirlwind", "bagyo", {"on": "atk", "every": 3, "dmg": 0.39}]]],
		["Tambo", "The Reed", "Bend and do not break", [1, 5, 3], [
			["Yuko", "Bend", "liksi", {"on": "def", "high": true, "dodge": 0.06}],
			["Igkas", "Spring Back", "bolt", {"on": "atk", "after": "dodge", "dmg": 1.11}], HIDE, BREATH]],
	],
	"blade": [
		["Daluyong", "The Surge", "One strike pulls the next behind it", [2, 4, 0], [
			["Sunod-sunod", "One after Another", "bagsik", {"on": "self", "combo": 0.21}],
			["Bugso", "Gust", "bugso", {"on": "atk", "step": 2, "dmg": 0.57}],
			["Walang Tigil", "Relentless", "bawi", {"on": "self", "tempo": 0.83}],
			["Daluyong", "Great Wave", "wave", {"on": "atk", "every": 3, "dmg": 0.75}]]],
		["Hiwa", "The Cut", "Clean work with a sharp edge", [0, 4, 1], [
			["Matalas", "Keen Edge", "blade", {"on": "atk", "with": "cut", "dmg": 0.2}],
			["Basag", "Breaker", "tindig", {"on": "atk", "after": "missed", "sure": 0.3}],
			["Hatol", "Verdict", "skull", {"on": "atk", "weak": true, "dmg": 0.6}], MASTER]],
		["Dangal", "Honour", "Take the blow and stand your ground", [5, 3, 4], [
			["Salag", "Parry", "shield", {"on": "def", "block": 0.06}],
			["Ganti", "Payback", "ganti", {"on": "atk", "after": "block", "dmg": 1.47}],
			["Buong Loob", "Whole Heart", "loob", {"on": "atk", "low": true, "dmg": 0.35}], BREATH]],
	],
	"skirmisher": [
		["Anino", "The Shadow", "Never where the blow lands", [1, 3, 5], [
			["Magaang Paa", "Light Feet", "paa", {"on": "def", "high": true, "dodge": 0.07}],
			["Dulas", "Slip Away", "bolt", {"on": "dodge", "hasten": 1330}],
			["Multo", "Ghost", "moon", {"on": "def", "low": true, "dodge": 0.1}], ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.44, "mighty": 0.52}]]],
		["Kagat", "The Bite", "Small knives, deep wounds", [4, 0, 2], [
			["Unang Kagat", "First Bite", "dugo", {"on": "atk", "first": true, "dmg": 0.89}],
			["Tuklaw", "Snake Strike", "snake", {"on": "atk", "with": "lunge", "dmg": 0.56}],
			["Lason", "Venom", "liksi", {"on": "land", "stun": 250}],
			["Buwaya", "Crocodile", "croc", {"on": "atk", "every": 3, "dmg": 0.65}]]],
		["Kislap", "The Spark", "Too quick to follow", [2, 1, 0], [
			["Mabilis na Kamay", "Quick Hands", "hand", {"on": "self", "tempo": 0.85}],
			["Linlang", "Feint", "talas", {"on": "atk", "with": "knife", "sure": 0.04}],
			["Kislap", "Spark", "star", {"on": "atk", "step": 2, "dmg": 0.89}],
			["Alimpuyo", "Eddy", "bagyo", {"on": "land", "hasten": 330}]]],
	],
	"heavy": [
		["Bagsak", "The Crash", "One blow is enough", [4, 0, 2], [
			["Bigat", "Weight", "blunt", {"on": "atk", "with": "chop", "dmg": 0.17}],
			["Dagok", "Heavy Hand", "brawler", {"on": "land", "with": "haft", "stun": 940}],
			["Lindol", "Earthquake", "quake", {"on": "land", "stun": 680}], MASTER]],
		["Bundok", "The Mountain", "Slow to move, hard to bring down", [5, 3, 4], [
			["Panatag", "Unmoved", "tatag", {"on": "def", "step": 2, "block": 0.25}], HIDE,
			["Galit", "Anger", "loob_", {"on": "atk", "low": true, "dmg": 0.28}], BREATH]],
		["Mangangahoy", "Woodcutter", "Patient strokes until it falls", [0, 2, 5], [
			["Asinta", "Take Aim", "target", {"on": "atk", "after": "missed", "sure": 0.31}],
			["Biyak", "Split", "heavy", {"on": "atk", "with": "chop", "sure": 0.06}],
			["Tagpas", "Lop", "bagsik", {"on": "atk", "step": 2, "dmg": 1.56}],
			["Buwal", "Fell the Tree", "tree", {"on": "atk", "weak": true, "dmg": 0.71}]]],
	],
	"brawler": [
		["Suntukan", "Fistfight", "Keep the hands moving", [2, 4, 0], [
			["Kamao", "Hard Fist", "brawler", {"on": "atk", "with": "punch", "dmg": 0.16}],
			["Sunod-sunod", "One after Another", "bagsik", {"on": "self", "combo": 0.23}],
			["Sikmura", "Gut Shot", "target", {"on": "land", "with": "body", "stun": 420}],
			["Ulan ng Kamao", "Rain of Fists", "rain", {"on": "atk", "every": 3, "dmg": 0.56}]]],
		["Sikaran", "Foot Fighting", "Elbows first, then the kick", [4, 0, 1], [
			["Siko", "Elbow", "bolt", {"on": "atk", "with": "elbow", "dmg": 0.26}],
			["Tadyak", "Stomp", "paa", {"on": "atk", "step": 2, "sure": 0.08}],
			["Biyakid", "Spinning Kick", "bagyo", {"on": "atk", "with": "kick", "dmg": 1.76}], ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.35, "mighty": 0.41}]]],
		["Ilag", "Evasion", "Make them miss, then make them pay", [1, 5, 3], [
			["Ilag", "Slip", "liksi", {"on": "def", "dodge": 0.02}],
			["Ganting Suntok", "Counterpunch", "ganti", {"on": "atk", "after": "dodge", "dmg": 0.67}],
			["Matigas na Panga", "Iron Jaw", "kalabaw", {"on": "def", "less": 0.12}], BREATH]],
	],
	"staff": [
		["Ikot", "The Turn", "The staff never stops", [4, 2, 0], [
			["Ikot", "Full Turn", "bawi", {"on": "atk", "with": "swing", "dmg": 0.15}],
			["Daloy", "Flow", "wave", {"on": "self", "combo": 0.31}],
			["Walis", "Clean Sweep", "staff", {"on": "atk", "step": 2, "dmg": 1.04}], ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.25, "mighty": 0.29}]]],
		["Kawayan", "Bamboo", "Give way and spring back", [5, 3, 4], [
			["Salag", "Parry", "shield", {"on": "def", "block": 0.03}],
			["Igkas", "Spring Back", "ganti", {"on": "atk", "after": "block", "dmg": 0.23}],
			["Ugat", "Deep Roots", "tree", {"on": "def", "less": 0.07}], BREATH]],
		["Pantas", "The Sage", "Watch, wait and learn", [3, 0, 1], [
			["Pitik", "Flick", "target", {"on": "atk", "with": "poke", "sure": 0.03}],
			["Tiyaga", "Patience", "moon", {"on": "atk", "after": "missed", "sure": 0.09}],
			["Aral", "The Lesson", "talas", {"on": "block", "stun": 480}],
			["Hinahon", "Calm", "loob_", {"on": "def", "low": true, "block": 0.08, "dodge": 0.03}]]],
	],
	"archer": [
		["Lawin", "The Hawk", "One arrow, one mark", [0, 4, 1], [
			["Unang Palaso", "First Arrow", "dugo", {"on": "atk", "first": true, "dmg": 0.25}],
			["Matang Lawin", "Hawk Eye", "lawin", {"on": "atk", "with": "aimed", "sure": 0.03}],
			["Tagos", "Pierce", "target", {"on": "atk", "with": "aimed", "dmg": 0.1}], ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.19, "mighty": 0.22}]]],
		["Ambon", "The Drizzle", "Arrows like steady rain", [2, 0, 4], [
			["Mabilis na Kamay", "Quick Hands", "hand", {"on": "self", "tempo": 0.94}],
			["Patak", "Raindrop", "rain", {"on": "atk", "with": "quick", "dmg": 0.38}],
			["Hanging Amihan", "Monsoon Wind", "bugso", {"on": "atk", "with": "quick", "sure": 0.15}],
			["Unos", "Squall", "bagyo", {"on": "atk", "every": 3, "dmg": 0.41}]]],
		["Gubat", "The Forest", "Hard to corner, hard to catch", [5, 1, 3], [
			["Magaang Paa", "Light Feet", "paa", {"on": "def", "high": true, "dodge": 0.04}],
			["Tulak", "Push Off", "archer", {"on": "land", "with": "shove", "stun": 380}],
			["Kubli", "Cover", "tree", {"on": "def", "less": 0.06}], BREATH]],
	],
	"javelin": [
		["Bulusok", "The Plunge", "The throw decides the fight", [0, 4, 3], [
			["Asinta", "Take Aim", "target", {"on": "atk", "with": "cast", "sure": 0.03}],
			["Lakas ng Braso", "Strong Arm", "lakas", {"on": "atk", "with": "cast", "dmg": 0.09}],
			["Mabilis na Hagis", "Quick Throw", "javelin", {"on": "self", "tempo": 0.89}], ["Dalubhasa", "Mastery", "dalubhasa", {"on": "self", "fill": 0.16, "mighty": 0.19}]]],
		["Mangangaso", "The Hunter", "Follow the trail to the end", [2, 0, 1], [
			["Unang Dugo", "First Blood", "dugo", {"on": "atk", "first": true, "dmg": 0.23}],
			["Bakas", "The Trail", "paa", {"on": "atk", "after": "missed", "sure": 0.16}],
			["Hatol", "Verdict", "skull", {"on": "atk", "weak": true, "dmg": 0.27}],
			["Baboy-ramo", "Wild Boar", "bagsik", {"on": "atk", "every": 3, "dmg": 0.43}]]],
		["Sundang", "The Sidearm", "Fights on when the javelins are gone", [4, 5, 3], [
			["Dukot", "Quick Draw", "blade", {"on": "atk", "with": "handheld", "dmg": 0.35}],
			["Sagupa", "Close In", "bolt", {"on": "atk", "with": "handheld", "sure": 0.11}],
			["Buong Loob", "Whole Heart", "loob", {"on": "atk", "low": true, "dmg": 0.23}], BREATH]],
	],
	"datu": [
		["Pamumuno", "Leadership", "Set the pace of the fight", [3, 2, 0], [
			["Utos", "Command", "datu", {"on": "atk", "first": true, "dmg": 1.29}],
			["Tinig", "The Voice", "bugso", {"on": "self", "tempo": 0.77}],
			["Buong Loob", "Whole Heart", "loob", {"on": "atk", "low": true, "dmg": 0.35}],
			["Sanggalang", "Protector", "wall", {"on": "def", "low": true, "block": 0.22}]]],
		["Haligi", "The Pillar", "The village leans on you", [5, 3, 4], [
			["Salag", "Parry", "shield", {"on": "def", "block": 0.06}],
			["Ganti", "Payback", "ganti", {"on": "atk", "after": "block", "dmg": 0.71}], ["Balat Kalabaw", "Carabao Hide", "kalabaw", {"on": "def", "less": 0.12}], BREATH]],
		["Bagani", "War Leader", "First into battle", [4, 2, 1], [
			["Sunod-sunod", "One after Another", "bagsik", {"on": "self", "combo": 0.45}],
			["Matang Lawin", "Hawk Eye", "lawin", {"on": "atk", "after": "missed", "sure": 0.23}],
			["Hatol", "Verdict", "skull", {"on": "atk", "weak": true, "dmg": 0.46}],
			["Kulog", "Thunder", "bolt", {"on": "atk", "every": 3, "dmg": 0.77}]]],
	],
}


static func describe(kind: String, t: Dictionary) -> String:
	var pct := func(v: float): return "%d%%" % roundi(v * 100)
	var secs := func(ms: int): return "%.1f seconds" % (ms / 1000.0)
	if t.get("breath"):
		return "Once in a fight, a blow that would bring you down leaves you with 1 health."
	if t.has("fill"):
		var own: String = BoutSim.SKILL_NAMES[kind]
		var harder := "" if kind == "shield" else ", and it deals %s more damage" % pct.call(t.mighty) # the shield's only blocks
		return "The bar for %s fills %s faster%s." % [own, pct.call(t.fill), harder]
	if t.has("tempo"):
		return "You wait %s less between attacks." % pct.call(1 - t.tempo)
	if t.has("combo"):
		return "%s more chance to continue a combo." % pct.call(t.combo)
	if t.has("less"):
		return "Every hit you take deals %s less damage." % pct.call(t.less)
	if t.on == "block" and t.has("stun"):
		return "After you block, the foe's next attack is delayed by %s." % secs.call(t.stun)
	if t.on == "block" or t.on == "dodge":
		return "After you %s, you strike back up to %s sooner." % [t.on, secs.call(t.hasten)]
	var health := " while above half health" if t.has("high") else (" while below half health" if t.has("low") else "")
	if t.on == "def":
		var gains := []
		for way in ["block", "dodge"]:
			if t.has(way):
				gains.append("%s more chance to %s" % [pct.call(t[way]), way])
		return " and ".join(gains) + health + (" the later strikes of a combo" if t.has("step") else "") + "."
	var who := "Your attacks"
	var many := true
	if t.has("with"):
		who = "Your " + MOVES[t.with][0]
	elif t.has("step"):
		who = "The later strikes of your combos"
	elif t.has("weak"):
		who = "Against a foe below half health, your attacks"
	elif t.has("low"):
		who = "Below half health, your attacks"
	elif t.has("first") or t.has("every") or t.has("after"):
		many = false
		who = "The first hit you land" if t.has("first") else "Every third hit you land"
		if t.has("after"):
			who = "After %s, your next attack" % {"block": "you block", "dodge": "you dodge", "missed": "your attack is blocked or dodged"}[t.after]
	if t.has("dmg"):
		return "%s deal%s %s more damage." % [who, "" if many else "s", pct.call(t.dmg)]
	if t.has("sure"):
		return "%s %s %s less likely to be dodged and to be blocked." % [who, "are" if many else "is", pct.call(t.sure)]
	if t.has("stun"):
		return "%s delay%s the foe's next attack by %s." % [who.replace("attacks", "hits"), "" if many else "s", secs.call(t.stun)]
	return "%s let you attack again up to %s sooner." % [who.replace("attacks", "hits"), secs.call(t.hasten)]
