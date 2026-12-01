extends Node

const SCORE = preload("res://audio/foundry_ambient.wav")

const STREAMS = {
	&"possess": preload("res://audio/possess.wav"),
	&"smash": preload("res://audio/smash.wav"),
	&"dash": preload("res://audio/dash.wav"),
	&"veil": preload("res://audio/veil.wav"),
	&"hurt": preload("res://audio/hurt.wav"),
	&"decay_warning": preload("res://audio/decay_warning.wav"),
	&"spirit_warning": preload("res://audio/spirit_warning.wav"),
	&"action_failed": preload("res://audio/action_failed.wav"),
	&"body_lost": preload("res://audio/body_lost.wav"),
	&"checkpoint": preload("res://audio/checkpoint.wav"),
	&"retry": preload("res://audio/retry.wav"),
	&"complete": preload("res://audio/complete.wav"),
}
const CUE_LEVELS = {
	&"decay_warning": -2.5, &"spirit_warning": -1.5, &"action_failed": -9.0,
	&"smash": -9.0, &"hurt": -5.0, &"body_lost": -4.5,
}

var players: Dictionary = {}
var music: AudioStreamPlayer
var music_muted = false


func _ready():
	for cue in STREAMS:
		var player = AudioStreamPlayer.new()
		player.stream = STREAMS[cue]
		player.volume_db = CUE_LEVELS.get(cue, -6.5)
		add_child(player)
		players[cue] = player
	var loop: AudioStreamWAV = SCORE.duplicate()
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	music = AudioStreamPlayer.new()
	music.stream = loop
	music.volume_db = -22.0
	add_child(music)


func start_music():
	if not music.playing:
		music.play()


func stop_all():
	music.stop()
	for player in players.values():
		player.stop()


func play_cue(cue: StringName):
	players[cue].play()


func toggle_music():
	music_muted = not music_muted
	music.volume_db = -80.0 if music_muted else -22.0
