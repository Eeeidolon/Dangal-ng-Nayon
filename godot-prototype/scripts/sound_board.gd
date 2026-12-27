class_name SoundBoard
extends Control
## How loud the music and everything else are, each from 0 to 10, kept on this machine.
## One button in the corner opens it from every screen.

const KEY := "dangal-prototype-sound"
const MOST := 10
const USUAL := {"Music": 7, "Effects": 10}
const NAMES := {"Music": "Music", "Effects": "Sound effects"}
const CORNER := Vector2(1166, 666)
const HALL := Vector2(1014, 16) ## beside "Close", where the village hall fills the corner
const BOX := Rect2(390, 230, 500, 260)

static var levels := USUAL.duplicate()

var lodge: Lodge
var opener: Button
var blow: Callable ## something to hear the new loudness by
var body := Control.new()


func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	opener = lodge._press(self, Rect2(CORNER, Vector2(100, 44)), "Sound", func():
		if body.visible:
			body.hide()
		else:
			open())
	opener.focus_mode = FOCUS_NONE
	body.size = size
	body.mouse_filter = MOUSE_FILTER_STOP
	body.gui_input.connect(func(e: InputEvent): # beside the board closes it
		if e is InputEventMouseButton and e.pressed and not BOX.has_point(e.position):
			body.hide())
	add_child(body)
	body.hide()
	lodge.visibility_changed.connect(func(): opener.position = HALL if lodge.visible else CORNER)
	restore()


func open() -> void:
	draw_()
	body.show()


func draw_() -> void:
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	lodge._board(body, BOX).mouse_filter = MOUSE_FILTER_IGNORE
	lodge._text(body, Rect2(BOX.position + Vector2(0, 22), Vector2(BOX.size.x, 40)), "Sound", 28, Lodge.GOLD, Lodge.BOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var y := BOX.position.y + 78
	for bus: String in NAMES:
		lodge._text(body, Rect2(BOX.position.x + 34, y + 8, 130, 30), NAMES[bus], 19, Lodge.IVORY)
		var less := _step(bus, "-", BOX.position.x + 170, y, -1)
		less.name = bus + "Less"
		less.disabled = levels[bus] == 0
		var more := _step(bus, "+", BOX.position.x + 422, y, 1)
		more.name = bus + "More"
		more.disabled = levels[bus] == MOST
		for k in MOST: # tapped, or dragged across
			var pip := ColorRect.new()
			pip.color = Lodge.GOLD if k < levels[bus] else Color("150a06")
			pip.position = Vector2(BOX.position.x + 222 + k * 19.5, y + 10)
			pip.size = Vector2(15, 24)
			pip.mouse_filter = MOUSE_FILTER_IGNORE
			body.add_child(pip)
		var bar := Control.new()
		bar.name = bus + "Bar"
		bar.position = Vector2(BOX.position.x + 219, y)
		bar.size = Vector2(195, 44)
		bar.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT or e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
				put(bus, int(ceil(e.position.x / 19.5))))
		body.add_child(bar)
		y += 54
	lodge._press(body, Rect2(BOX.position + Vector2(180, 194), Vector2(140, 44)), "Done", body.hide, "button_on").name = "done"


func _step(bus: String, sign_: String, x: float, y: float, by: int) -> Button:
	var b := lodge._press(body, Rect2(x, y, 44, 44), sign_, func(): put(bus, levels[bus] + by))
	b.focus_mode = FOCUS_NONE
	return b


func put(bus: String, value: int) -> void:
	value = clampi(value, 0, MOST)
	if value == levels[bus]:
		return
	levels[bus] = value
	apply()
	Tribe.put(KEY, JSON.stringify(levels))
	_show_level(bus)
	if bus == "Effects" and value and blow:
		blow.call()


## Only what changed, so that a finger can go on across the bar.
func _show_level(bus: String) -> void:
	var pips := body.get_children().filter(func(c): return c is ColorRect)
	for k in MOST:
		pips[NAMES.keys().find(bus) * MOST + k].color = Lodge.GOLD if k < levels[bus] else Color("150a06")
	body.get_node(bus + "Less").disabled = levels[bus] == 0
	body.get_node(bus + "More").disabled = levels[bus] == MOST


static func restore() -> void:
	levels = USUAL.duplicate()
	var words = Tribe.take(KEY)
	var plain = JSON.parse_string(words) if words else null
	if plain is Dictionary:
		for bus in USUAL:
			if plain.get(bus) is float:
				levels[bus] = clampi(int(plain[bus]), 0, MOST)
	apply()


static func apply() -> void:
	for bus in levels:
		var i := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_mute(i, levels[bus] == 0)
		AudioServer.set_bus_volume_db(i, linear_to_db(pow(maxf(levels[bus], 1) / MOST, 1.6))) # each step as much louder to the ear
