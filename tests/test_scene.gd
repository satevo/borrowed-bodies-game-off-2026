extends SceneTree

const MainScene = preload("res://main.tscn")
const World = preload("res://scripts/world.gd")

var failures = 0
var checks = 0


func _initialize():
	flow.call_deferred()


func check(value: bool, description: String):
	checks += 1
	if value:
		print("PASS: " + description)
	else:
		failures += 1
		printerr("FAIL: " + description)


func press(scene, key: Key):
	var event = InputEventKey.new()
	event.pressed = true
	event.keycode = key
	scene._unhandled_key_input(event)


func has_samples(stream: AudioStreamWAV) -> bool:
	var frames = stream.data
	if stream.format != AudioStreamWAV.FORMAT_16_BITS:
		return false
	for offset in range(0, frames.size(), 18):
		if frames.decode_s16(offset) != 0:
			return true
	return false


func flow():
	var scene = MainScene.instantiate()
	root.add_child(scene)
	var audio = scene.get_node("GameAudio")
	var world = scene.world
	var music: AudioStreamWAV = audio.music.stream
	check(scene.showing_title and scene.menu_buttons[0].visible and scene.menu_buttons[1].visible, "the launcher starts at the title with both actions")
	check(not audio.music.playing and music.loop_mode == AudioStreamWAV.LOOP_FORWARD and music.loop_end == 576000 and has_samples(music),
		"the non-silent 24-second soundtrack is ready to loop after the title")
	for cue in audio.players:
		check(has_samples(audio.players[cue].stream), "%s loads a non-silent cue" % cue)
	press(scene, KEY_M)
	check(audio.music_muted and audio.music.volume_db <= -75, "M mutes the music without changing cue volumes")
	press(scene, KEY_M)
	check(not audio.music_muted and audio.music.volume_db > -75, "M restores the soundtrack")

	scene.menu_buttons[1].pressed.emit()
	check(not scene.showing_title and scene.lesson_open and world.training and audio.music.playing,
		"the Learn to Play button opens the first lesson and starts the soundtrack")
	var before: float = world.life
	scene._physics_process(0.5)
	press(scene, KEY_E)
	check(world.life == before and world.body == "spirit", "lesson screens freeze the countdown and gameplay inputs")
	for room in World.Training.ROOMS:
		for line in room.lesson:
			check(scene.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x < 775,
				"the %s lesson line fits its panel" % room.name)
	press(scene, KEY_ENTER)
	press(scene, KEY_E)
	check(not scene.lesson_open and world.body == "brute", "Enter starts the drill and E borrows the Brute")
	world.pos = Vector2(901, 340)
	scene._physics_process(1.0 / 60.0)
	check(scene.lesson_open and world.room_index == 1 and world.life == World.SPIRIT_LIFE, "entering the second drill opens its lesson before time runs")
	press(scene, KEY_Q)
	check(scene.showing_title, "Q returns from a lesson to the title")
	press(scene, KEY_T)
	check(scene.lesson_open and world.training, "the title keyboard shortcut also starts training")

	world.room_index = 2
	world.enter_room()
	scene.lesson_open = false
	world.body = "shade"
	world.life = World.BODY_LIFE
	world.pos = Vector2(901, 340)
	press(scene, KEY_SPACE)
	scene._physics_process(1.0 / 60.0)
	check(world.level_cleared, "the last drill displays a completion state")
	press(scene, KEY_ENTER)
	check(not world.training and world.level_index == 0 and world.room.name == "Intake", "Enter after training starts Level 1")
	press(scene, KEY_ESCAPE)
	press(scene, KEY_Q)
	press(scene, KEY_ENTER)
	check(not scene.showing_title and not world.paused and not world.training, "the title Enter shortcut starts the campaign")

	world.level_index = 3
	world.room_index = world.room_count() - 1
	world.enter_room()
	world.body = "brute"
	world.life = World.BODY_LIFE
	world.pos = Vector2(901, 340)
	scene._physics_process(1.0 / 60.0)
	press(scene, KEY_ENTER)
	check(world.level_index == 4 and world.room.name == "Runoff", "the Level 4 clear screen advances the real scene to Level 5")
	await create_timer(1.0).timeout
	audio.stop_all()
	await create_timer(0.2).timeout
	scene.queue_free()
	await process_frame
	await process_frame
	print("RESULT: %d scene checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
