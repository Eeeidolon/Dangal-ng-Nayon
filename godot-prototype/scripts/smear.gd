class_name Smear
extends Node2D
## What the eye keeps of somebody who moves faster than it can follow: a few pale copies of
## the fighter left behind for a moment. Each is a still of the same puppet, drawn once.

const LASTS := 0.28 ## seconds
const EVERY := 34.0 ## arena pixels between two
const MOST := 10

var _stills: Array = [] ## {view, puppet, sprite, age}
var _next := 0


func clear() -> void:
	for one in _stills:
		one.age = 1.0
		one.sprite.hide()


func _still() -> Dictionary:
	if _stills.size() < MOST:
		var view := SubViewport.new()
		view.size = Fighter.GRID
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		add_child(view)
		var puppet := Puppet.new()
		var pixels := ShaderMaterial.new()
		pixels.shader = load("res://scripts/pixel_part.gdshader")
		puppet.material = pixels
		view.add_child(puppet)
		var show_ := ShaderMaterial.new()
		show_.shader = load("res://scripts/pixel_show.gdshader")
		show_.set_shader_parameter("picture", view.get_texture())
		var sprite := Sprite2D.new()
		sprite.texture = view.get_texture()
		sprite.material = show_
		sprite.centered = false
		add_child(sprite)
		_stills.append({"view": view, "puppet": puppet, "sprite": sprite, "age": 1.0})
	_next = (_next + 1) % MOST
	return _stills[_next % _stills.size()]


func leave(f: Fighter) -> void:
	var one := _still()
	var p: Puppet = one.puppet
	for what in ["type", "body", "parts", "sheet", "held", "pair", "lifting", "carried", "face", "cloth", "clock", "walk", "position", "rotation", "scale"]:
		p.set(what, f.puppet.get(what))
	p.pose = f.pose.duplicate()
	p.ankles = f.puppet.ankles.duplicate()
	p.lifts = f.puppet.lifts.duplicate()
	p.queue_redraw()
	one.view.render_target_update_mode = SubViewport.UPDATE_ONCE
	one.sprite.position = f.position + f.picture.position
	one.sprite.scale = f.picture.scale
	one.sprite.show()
	one.age = 0.0


func advance(delta: float) -> void:
	for one in _stills:
		if one.age < 1.0:
			one.age += delta / LASTS
			one.sprite.visible = one.age < 1.0
			one.sprite.modulate = Color(1.0, 0.9, 0.74, 0.62 * (1.0 - one.age))
