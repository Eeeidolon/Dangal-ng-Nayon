class_name Music
extends Node
## One loop at a time, faded into the next, and the two short tunes a fight ends with.
## main._music() says every frame what fits; asking for what is already playing changes
## nothing. The files and how they repeat: sound/music/README.md.

const PATH := "res://sound/music/"
## File and how loud it is played. The loops lie under the blows, the tunes stand alone.
const LOOPS := {"menu": ["loops/menu_loop.ogg", -5.0], "village": ["loops/village_loop.ogg", -5.0], "arena": ["loops/arena_loop.ogg", -7.0]}
const CUES := {"victory": ["Pride of the Village.mp3", 2.0], "defeat": ["The Final Pitch.mp3", 2.0]}
const FADE := 1.4 ## seconds from one loop to the next
const HUSH := 0.5 ## and to silence, or for a tune that is cut short

var now := "" ## the loop that should be heard, or none
var next_cue := "" ## a tune that waits until the loops are silent
var level := {} ## how far each loop is faded in, 0 to 1
var log_: Array = [] ## what started, for the tests
var _loops := {}
var _cue := AudioStreamPlayer.new()
var _cue_level := 0.0
var _cue_db := 0.0
var _left_at := {} ## the menu and the village go on where they were
var _pace := FADE


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for id in LOOPS:
		var p := _player(AudioStreamPlayer.new())
		p.stream = load(PATH + LOOPS[id][0])
		p.stream.loop = true
		_loops[id] = p
		level[id] = 0.0
	_player(_cue)


## Streamed also in the browser, where short sounds are otherwise decoded whole at once:
## for two minutes of music that would hold the game up.
func _player(p: AudioStreamPlayer) -> AudioStreamPlayer:
	p.bus = &"Music"
	p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(p)
	return p


## The loop for where the player is, or "" for silence.
func want(track: String) -> void:
	if track == now:
		return
	now = track
	_pace = FADE if track else HUSH
	if track:
		next_cue = ""


## A tune for the end of a fight, once, as soon as the arena's loop is silent.
func cue(kind: String) -> void:
	want("")
	next_cue = kind


func cue_playing() -> bool:
	return _cue.playing


## The loops that can be heard right now, two of them only while one gives way.
func heard() -> Array:
	return _loops.keys().filter(func(id): return _loops[id].playing)


func _process(delta: float) -> void:
	delta = minf(delta, 0.1)
	for id in _loops:
		var p: AudioStreamPlayer = _loops[id]
		if id == now and not p.playing and heard().size() > 1:
			continue # through several screens in a hurry: never three at once
		level[id] = move_toward(level[id], 1.0 if id == now else 0.0, delta / _pace)
		if level[id] > 0:
			p.volume_db = LOOPS[id][1] + linear_to_db(sin(level[id] * PI / 2)) # as loud together as alone
			if not p.playing:
				p.play(_left_at.get(id, 0.0))
				log_.append(id)
		elif p.playing:
			if id != "arena": # every fight begins with its first bar
				_left_at[id] = p.get_playback_position()
			p.stop()
	if _cue.playing and now: # left before it was over
		_cue_level = move_toward(_cue_level, 0.0, delta / HUSH)
		_cue.volume_db = _cue_db + linear_to_db(maxf(_cue_level, 0.0001))
		if _cue_level == 0:
			_cue.stop()
	if next_cue and heard().is_empty():
		_cue.stream = load(PATH + CUES[next_cue][0])
		_cue.stream.loop = false
		_cue_db = CUES[next_cue][1]
		_cue.volume_db = _cue_db
		_cue_level = 1.0
		_cue.play()
		log_.append(next_cue)
		next_cue = ""
