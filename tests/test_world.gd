extends SceneTree

const World = preload("res://scripts/world.gd")
const STEP = 1.0 / 60.0

var checks = 0
var failures = 0


func check(value, label):
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: " + label)
	else:
		print("PASS: " + label)


func advance(world, seconds, direction = Vector2.ZERO):
	for i in range(ceili(seconds / STEP)):
		world.step(STEP, direction)


func walk_to(world, destination: Vector2):
	var starting_room = world.room_index
	for i in range(250):
		if world.level_cleared or world.room_index != starting_room or world.pos.distance_to(destination) < 4.5:
			return
		world.step(STEP, world.pos.direction_to(destination))


func cross_trench(world):
	world.ability()
	advance(world, 0.25)


func test_rules():
	var world = World.new()
	world.reset(true)
	check(not world.next_level() and world.level_index == 0, "Enter cannot skip an unfinished level")
	check(world.possess() and world.body == "brute" and world.hosts.size() == world.room.hosts.size() - 1, "possession removes host AI and transfers control")
	check(world.pos == Vector2(160, 340) and world.life == 14, "possession transfers position and starts the 14-second timer")
	check(not world.possess(), "distant host stays out of possession range")

	world.pos = Vector2(288, 340)
	world.hosts.clear()
	world.add_host(Vector2(350, 340), "skitter")
	check(world.target() == -1, "closed gate blocks nearby possession")
	world.cooldown = 0.0
	world.ability()
	check(world.closed_gates.is_empty(), "Brute smash opens the gate")
	check(world.hosts.is_empty(), "Brute smash hits combat targets in range")

	world.pos = Vector2(605, 340)
	world.add_host(Vector2(694, 340), "skitter")
	check(world.target() == -1, "trench blocks nearby possession across banks")
	advance(world, 0.5, Vector2.RIGHT)
	check(world.pos.x < 620.0, "Brute cannot walk over a trench")
	world.body = "skitter"
	world.cooldown = 0.0
	world.ability()
	check(not world.possess(), "possession is disabled mid-dash")
	advance(world, 0.25)
	check(world.pos.x > 692.0 and world.hosts.is_empty(), "Skitter crosses the trench and hits a host in its path")

	world.pos = Vector2(515, 340)
	world.cooldown = 0.0
	world.ability()
	advance(world, 0.25)
	check(world.pos == Vector2(515, 340) and world.message.begins_with("Dash fell short"), "short dash returns to the takeoff bank with feedback")
	world.pos = Vector2(604, 340)
	world.cooldown = 0.0
	world.ability()
	advance(world, 0.08)
	world.life = 0.01
	advance(world, 0.02)
	check(world.body == "spirit" and not world.over_trench(world.pos), "decay mid-dash returns the spirit to safety")

	world.paused = true
	var before = world.life
	var position = world.pos
	advance(world, 2.0, Vector2.LEFT)
	check(world.life == before and world.pos == position, "pause freezes the recovery timer and movement")
	world.paused = false
	advance(world, 0.1, Vector2.UP)
	check(world.life < 3.5 and world.life > 3.0 and world.pos != position, "spirit moves during the 3.5-second recovery window")

	world.room_index = 2
	world.enter_room()
	advance(world, World.SPIRIT_LIFE)
	check(world.room_index == 2 and world.pos == world.room.spawn and world.target() >= 0, "spirit timeout restores the current checkpoint")
	world.closed_gates.clear()
	world.hosts.clear()
	world.invulnerable = 0.0
	world.hurt()
	check(world.room_index == 2 and world.closed_gates.size() == 1 and world.hosts.size() == world.room.hosts.size(), "spirit damage restores gates and hosts")
	world.retry_room()
	check(world.room_index == 2 and world.target() >= 0, "manual room retry offers a fresh host")
	world.reset(true)
	check(world.room_index == 0 and world.resets == 0 and world.target() >= 0, "full restart returns to Intake")
	world.pos = Vector2(902, 340)
	world.step(STEP, Vector2.ZERO)
	check(world.room_index == 0, "the spirit cannot finish a room alone")


func test_route(upper: bool, use_shade = false):
	var world = World.new()
	var cues: Array[StringName] = []
	world.sound_requested.connect(func(cue): cues.append(cue))
	world.reset(true)
	world.possess()
	walk_to(world, Vector2(295, 340))
	world.ability()
	walk_to(world, Vector2(382, 340))
	check(world.possess() and world.body == "skitter", "Intake teaches Brute smash then Skitter possession")
	walk_to(world, Vector2(603, 340))
	cross_trench(world)
	walk_to(world, Vector2(905, 340))
	check(world.room_index == 1 and world.body == "skitter" and world.life < World.BODY_LIFE, "Intake exit preserves the body and its decay timer")
	if world.room_index != 1:
		return world

	if upper:
		walk_to(world, Vector2(95, 195))
		walk_to(world, Vector2(435, 195))
		cross_trench(world)
		walk_to(world, Vector2(802, 195))
		walk_to(world, Vector2(802, 340))
	else:
		walk_to(world, Vector2(95, 428))
		check(world.possess() and world.body == "brute", "lower Fork route gives the player a Brute")
		walk_to(world, Vector2(190, 475))
		walk_to(world, Vector2(435, 475))
		world.ability()
		walk_to(world, Vector2(806, 475))
		walk_to(world, Vector2(806, 340))

	walk_to(world, Vector2(905, 340))
	check(world.room_index == 2 and world.body == ("skitter" if upper else "brute"), "Fork clears through the %s route" % ("upper dash" if upper else "lower smash"))
	if world.room_index != 2:
		return world
	if use_shade:
		clear_as_shade(world, cues)
		return world
	if not upper:
		check(world.possess() and world.body == "skitter", "Lockdown provides a Skitter after the Brute fork")
	walk_to(world, Vector2(293, 340))
	cross_trench(world)
	check(world.possess() and world.body == "brute", "Lockdown asks for a Brute after the dash")
	walk_to(world, Vector2(650, 340))
	world.ability()
	walk_to(world, Vector2(905, 340))
	check(world.level_cleared, "a full normal-movement run clears Level 1")
	check(cues.count(&"checkpoint") == 2 and cues.count(&"complete") == 1, "room transitions and completion request distinct cues")
	var end = world.pos
	advance(world, 2.0, Vector2.LEFT)
	check(world.pos == end, "the completed level freezes")
	return world


func clear_as_shade(world, cues):
	walk_to(world, Vector2(95, 412))
	check(world.possess() and world.body == "shade", "Lockdown offers a Shade alongside the Skitter")
	if world.body != "shade":
		return
	walk_to(world, Vector2(95, 521))
	walk_to(world, Vector2(254, 523))
	world.ability()
	walk_to(world, Vector2(426, 524))
	walk_to(world, Vector2(421, 156))
	walk_to(world, Vector2(554, 156))
	for i in range(300):
		if world.cooldown <= 0.0 or world.body != "shade":
			break
		world.step(STEP, Vector2.ZERO)
	world.ability()
	walk_to(world, Vector2(861, 156))
	walk_to(world, Vector2(873, 340))
	walk_to(world, Vector2(905, 340))
	check(world.level_cleared and world.body == "shade" and world.resets == 0 and world.closed_gates.size() == 1,
		"a full run uses Shade to slip around Lockdown's patrols")
	check(cues.count(&"veil") == 2, "Shade route uses Veil twice")


func test_patrol_and_veil():
	var world = World.new()
	world.reset(true)
	world.room_index = 2
	world.enter_room()
	world.body = "shade"
	world.life = World.BODY_LIFE
	world.hp = 2
	world.hosts.clear()
	world.pos = Vector2(410, 502)
	world.add_host(Vector2(432, 502), "skitter", Vector2(555, 502))
	world.hosts[0].attack = 0.0
	world.invulnerable = 0.0
	world.ability()
	advance(world, 0.5)
	check(world.hp == 2 and not world.hosts[0].alert and world.hosts[0].pos.x > 432.0,
		"a concealed Shade bypasses melee and the Skitter continues its patrol")
	var remaining = world.veil
	world.paused = true
	advance(world, 0.5)
	check(world.veil == remaining, "pause freezes Veil")
	world.paused = false
	world.pos = Vector2(284, 340)
	advance(world, 0.5, Vector2.RIGHT)
	check(world.veil > 0.0 and world.pos.x < 310.0, "Veil leaves physical trench collision in place")
	world.hosts.clear()
	world.add_host(world.pos - Vector2(20, 0), "brute")
	world.hosts[0].attack = 0.0
	world.ability()
	check(world.veil < remaining, "cooldown prevents refreshing an active Veil")
	advance(world, world.veil + 0.1)
	check(world.veil == 0.0 and world.hosts[0].alert and world.hp == 1, "enemies reacquire and damage the Shade after Veil ends")
	world.cooldown = 0.0
	world.ability()
	check(world.possess() and world.body == "brute" and world.veil == 0.0, "swapping bodies ends Veil")
	world.retry_room()
	check(world.veil == 0.0 and world.hosts[2].kind == "shade" and world.hosts[2].pos == Vector2(88, 458), "retry restores the Shade and its patrol")


func test_outer_lanes():
	var world = World.new()
	world.reset(true)
	world.possess()
	walk_to(world, Vector2(160, 180))
	walk_to(world, Vector2(430, 180))
	walk_to(world, Vector2(540, 510))
	walk_to(world, Vector2(800, 510))
	walk_to(world, Vector2(800, 340))
	check(world.closed_gates.size() == 1, "Intake outer lanes can leave the shortcut gate intact")
	walk_to(world, Vector2(905, 340))
	check(world.room_index == 1 and world.body == "brute" and world.resets == 0, "Intake can be cleared without an ability or mid-room swap")

	for body in ["brute", "skitter"]:
		world.reset(true)
		world.room_index = 2
		world.enter_room()
		world.body = body
		world.life = World.BODY_LIFE
		world.hp = 3 if body == "brute" else 2
		var outer_lane = [
			Vector2(95, 520), Vector2(410, 520), Vector2(420, 158),
			Vector2(856, 158), Vector2(870, 340), Vector2(905, 340),
		]
		for waypoint in outer_lane:
			walk_to(world, waypoint)
		check(world.level_cleared and world.body == body and world.closed_gates.size() == 1 and world.resets == 0,
			"Lockdown can be cleared as %s without dashing, smashing or swapping" % body)


func test_sound_cues():
	var world = World.new()
	var cues: Array[StringName] = []
	world.sound_requested.connect(func(cue): cues.append(cue))
	world.reset(true)
	world.possess()
	world.hosts.clear()
	world.pos = Vector2(280, 340)
	world.cooldown = 0.0
	world.ability()
	world.invulnerable = 0.0
	world.hurt()
	check(world.attention_time > 0.0 and world.message.begins_with("Hit!"), "taking a hit highlights the remaining health")
	world.life = World.DECAY_WARNING_TIME + 0.05
	world.paused = true
	advance(world, 0.2)
	check(cues == [&"possess", &"smash", &"hurt"], "normal actions cue once and pause suppresses the warning")
	world.paused = false
	advance(world, 0.2)
	check(cues.count(&"decay_warning") == 1, "body decay threshold cues once")
	world.body = "skitter"
	world.cooldown = 0.0
	world.ability()
	world.life = 0.01
	world.step(STEP, Vector2.ZERO)
	check(world.body == "spirit" and world.life == 3.5, "losing a body starts the 3.5-second recovery timer")
	advance(world, 2.5)
	check(cues.count(&"spirit_warning") == 1 and world.life < world.warning_time(), "spirit fade gives its own sound once before timeout")
	world.retry_room()
	check(cues.slice(-4) == [&"dash", &"body_lost", &"spirit_warning", &"retry"], "dash, body loss and spirit recovery request distinct sounds")


func test_failed_actions():
	var world = World.new()
	var cues: Array[StringName] = []
	world.sound_requested.connect(func(cue): cues.append(cue))
	world.reset(true)
	world.hosts.clear()
	world.ability()
	check(world.attention_time > 0.0 and world.message.contains("has no ability") and cues == [&"action_failed"],
		"using Space as spirit explains how to recover and sounds the failure cue")
	check(not world.possess() and world.message.contains("No host") and cues.size() == 1,
		"failed inputs update the explanation without replaying the cue immediately")
	advance(world, 0.5)
	world.body = "brute"
	world.cooldown = 0.5
	world.ability()
	check(world.cooldown == 0.5 and world.message.contains("recharging") and cues.size() == 2, "using an ability during recharge is rejected with feedback")
	advance(world, 0.55)
	world.ability()
	check(world.message.contains("Smash missed") and cues.size() == 3, "a missed smash suggests getting closer")


func test_patrol_pressure():
	var world = World.new()
	for level in [0, 2]:
		world.level_index = level
		world.reset(true)
		world.pos = Vector2(90, 175)
		world.hosts.clear()
		world.add_host(Vector2(320, 175), "skitter", Vector2(320, 220))
		world.step_hosts(STEP)
		var guard = world.hosts[0]
		if level == 0:
			check(not guard.alert and guard.pos.y > 175, "the first-level scout continues its patrol at long range")
		else:
			check(guard.alert and guard.pos.x < 318, "a later guard sees farther and closes faster")


func test_later_levels(world):
	check(world.next_level() and world.level_index == 1 and world.room_index == 0 and world.body == "spirit", "clearing Level 1 unlocks Level 2 and supplies a fresh body")
	if world.level_index != 1:
		return
	check(world.possess() and world.body == "shade", "Crosswatch offers a Shade")
	walk_to(world, Vector2(259, 391))
	world.ability()
	walk_to(world, Vector2(402, 390))
	walk_to(world, Vector2(435, 301))
	walk_to(world, Vector2(662, 301))
	walk_to(world, Vector2(805, 340))
	walk_to(world, Vector2(905, 340))
	check(world.room_index == 1 and world.body == "shade", "Crosswatch can be cleared through cover and patrol timing")
	if world.room_index != 1:
		return

	walk_to(world, Vector2(95, 263))
	check(world.possess() and world.body == "brute", "Relay provides a Brute for the guarded gate route")
	walk_to(world, Vector2(208, 193))
	walk_to(world, Vector2(448, 192))
	world.ability()
	walk_to(world, Vector2(856, 180))
	walk_to(world, Vector2(866, 340))
	walk_to(world, Vector2(905, 340))
	check(world.level_cleared and world.resets == 0, "the complete run clears Level 2")
	check(world.next_level() and world.level_index == 2 and world.room.name == "Switchyard", "clearing Level 2 unlocks Level 3")
	if world.level_index != 2:
		return

	world.possess()
	walk_to(world, Vector2(273, 202))
	walk_to(world, Vector2(420, 200))
	check(world.possess() and world.body == "skitter", "Switchyard lets the player take the upper route and borrow a Skitter")
	walk_to(world, Vector2(593, 204))
	cross_trench(world)
	walk_to(world, Vector2(858, 202))
	walk_to(world, Vector2(866, 338))
	walk_to(world, Vector2(905, 340))
	check(world.room_index == 1 and world.body == "skitter", "Switchyard clears through the upper path")
	if world.room_index != 1:
		return

	walk_to(world, Vector2(95, 182))
	walk_to(world, Vector2(319, 182))
	cross_trench(world)
	check(world.possess() and world.body == "brute", "Final Run lets the player swap bodies between the upper gates")
	walk_to(world, Vector2(610, 180))
	world.ability()
	walk_to(world, Vector2(856, 182))
	walk_to(world, Vector2(871, 350))
	walk_to(world, Vector2(905, 350))
	check(world.level_cleared and world.resets == 0, "a continuous run clears Level 3")
	test_final_levels(world)


func test_final_levels(world):
	check(world.next_level() and world.room.name == "Cold Storage", "clearing Level 3 unlocks Level 4")
	if world.level_index != 3:
		return
	check(world.possess() and world.body == "skitter", "Cold Storage offers a Skitter for the high crossing")
	walk_to(world, Vector2(234, 196))
	walk_to(world, Vector2(325, 196))
	cross_trench(world)
	walk_to(world, Vector2(698, 194))
	cross_trench(world)
	walk_to(world, Vector2(871, 198))
	walk_to(world, Vector2(878, 346))
	walk_to(world, Vector2(905, 346))
	check(world.room_index == 1 and world.body == "skitter", "Cold Storage clears through the high bypass")
	if world.room_index != 1:
		return
	walk_to(world, Vector2(96, 480))
	walk_to(world, Vector2(429, 480))
	cross_trench(world)
	walk_to(world, Vector2(625, 442))
	check(world.possess() and world.body == "brute", "Pressure Lock lets the runner swap to a Brute at the inner gate")
	walk_to(world, Vector2(690, 348))
	world.ability()
	walk_to(world, Vector2(812, 344))
	world.ability()
	walk_to(world, Vector2(905, 343))
	check(world.level_cleared and world.resets == 0, "a continuous run clears Level 4")
	check(world.next_level() and world.room.name == "Runoff", "clearing Level 4 unlocks Level 5")
	if world.level_index != 4:
		return
	world.possess()
	walk_to(world, Vector2(294, 340))
	cross_trench(world)
	walk_to(world, Vector2(598, 348))
	advance(world, world.cooldown + STEP)
	cross_trench(world)
	check(world.possess() and world.body == "shade", "Runoff lets the runner replace a damaged Skitter near the exit")
	walk_to(world, Vector2(905, 342))
	check(world.room_index == 1 and world.body != "spirit", "both Runoff trench crossings leave the player able to continue")
	if world.room_index != 1:
		return
	if world.body != "skitter":
		walk_to(world, Vector2(99, 275))
		world.possess()
	walk_to(world, Vector2(95, 197))
	walk_to(world, Vector2(381, 197))
	cross_trench(world)
	walk_to(world, Vector2(548, 197))
	check(world.possess() and world.body == "shade", "Extraction offers a Shade after the upper crossing")
	walk_to(world, Vector2(704, 180))
	world.ability()
	walk_to(world, Vector2(865, 180))
	walk_to(world, Vector2(876, 344))
	walk_to(world, Vector2(905, 344))
	check(world.level_cleared and world.resets == 0, "a continuous run reaches the final escape across all five levels")
	check(not world.next_level() and not world.has_next_level() and world.level_index == 4, "final clear cannot advance beyond Level 5")
	world.reset(true)
	check(world.room_index == 0 and world.room.name == "Runoff" and not world.level_cleared, "restart replays the current level")


func test_training():
	var world = World.new()
	world.start_run(true)
	check(world.training and world.room_count() == 3 and world.body == "spirit", "training starts independently of the campaign")
	check(world.possess() and world.body == "brute", "first drill teaches Brute possession")
	walk_to(world, Vector2(346, 340))
	world.ability()
	walk_to(world, Vector2(905, 340))
	check(world.room_index == 1 and world.body == "spirit", "the second drill starts with a fresh spirit")
	check(world.possess() and world.body == "skitter", "second drill teaches Skitter possession")
	walk_to(world, Vector2(443, 340))
	cross_trench(world)
	walk_to(world, Vector2(905, 340))
	check(world.room_index == 2 and world.body == "spirit", "the last drill starts with a fresh spirit")
	check(world.possess() and world.body == "shade", "last drill teaches Shade possession")
	var start: Vector2 = world.pos
	world.pos = Vector2(903, 340)
	world.step(STEP, Vector2.ZERO)
	check(not world.level_cleared and world.message.begins_with("Use Veil"), "training asks the player to try Veil before finishing")
	world.pos = start
	walk_to(world, Vector2(409, 354))
	world.ability()
	walk_to(world, Vector2(905, 354))
	check(world.level_cleared and not world.has_next_level() and world.resets == 0, "training can be completed with the required abilities")
	world.start_run(false)
	check(not world.training and world.level_index == 0 and world.room.name == "Intake", "starting the campaign after training returns to Level 1")


func test_extraction_lower():
	var world = World.new()
	world.level_index = 4
	world.room_index = 1
	world.retry_room()
	walk_to(world, Vector2(95, 430))
	check(world.possess() and world.body == "brute", "Extraction offers a Brute for the lower route")
	walk_to(world, Vector2(217, 485))
	walk_to(world, Vector2(380, 485))
	world.ability()
	walk_to(world, Vector2(680, 503))
	world.ability()
	walk_to(world, Vector2(746, 393))
	walk_to(world, Vector2(804, 382))
	world.ability()
	walk_to(world, Vector2(903, 380))
	check(world.level_cleared and world.body == "brute" and world.resets == 1, "Extraction's lower route can escape without switching bodies")


func test_final_alternate():
	var world = World.new()
	world.level_index = 2
	world.room_index = 1
	world.retry_room()
	check(world.level_index == 2 and world.room_index == 1 and world.body == "spirit", "room retry in Level 3 keeps the level and checkpoint")
	walk_to(world, Vector2(95, 420))
	check(world.possess() and world.body == "brute", "Final Run offers a Brute for the first lower gate")
	walk_to(world, Vector2(202, 477))
	walk_to(world, Vector2(319, 478))
	world.ability()
	walk_to(world, Vector2(432, 478))
	check(world.possess() and world.body == "skitter", "the opposite route can swap to Skitter between gates")
	walk_to(world, Vector2(609, 475))
	cross_trench(world)
	walk_to(world, Vector2(866, 478))
	walk_to(world, Vector2(874, 385))
	walk_to(world, Vector2(905, 383))
	check(world.level_cleared and world.body == "skitter" and world.resets == 1, "the alternate lower route also clears Final Run")


func test_keep_skitter():
	var world = World.new()
	world.level_index = 2
	world.room_index = 1
	world.retry_room()
	walk_to(world, Vector2(95, 263))
	check(world.possess() and world.body == "skitter", "Final Run offers a Skitter near the upper route")
	walk_to(world, Vector2(215, 179))
	walk_to(world, Vector2(319, 180))
	cross_trench(world)
	walk_to(world, Vector2(423, 435))
	advance(world, 0.05, Vector2.RIGHT)
	cross_trench(world)
	walk_to(world, Vector2(609, 435))
	advance(world, world.cooldown + STEP)
	cross_trench(world)
	walk_to(world, Vector2(747, 389))
	walk_to(world, Vector2(905, 389))
	check(world.level_cleared and world.body == "skitter" and world.resets == 1 and world.closed_gates.size() == 2,
		"Final Run can keep one body by crossing the guarded yard")


func test_relay_lower():
	var world = World.new()
	world.level_index = 1
	world.room_index = 1
	world.retry_room()
	walk_to(world, Vector2(95, 423))
	check(world.possess() and world.body == "skitter", "Relay supplies a body for the lower route")
	walk_to(world, Vector2(217, 497))
	walk_to(world, Vector2(448, 497))
	cross_trench(world)
	walk_to(world, Vector2(841, 500))
	walk_to(world, Vector2(873, 381))
	walk_to(world, Vector2(905, 381))
	check(world.level_cleared and world.resets == 1 and world.closed_gates.size() == 1, "Relay's lower dash route stays viable under patrol pressure")


func _initialize():
	test_rules()
	test_route(true)
	test_route(false)
	test_later_levels(test_route(true, true))
	test_final_alternate()
	test_keep_skitter()
	test_relay_lower()
	test_training()
	test_extraction_lower()
	test_patrol_and_veil()
	test_outer_lanes()
	test_sound_cues()
	test_failed_actions()
	test_patrol_pressure()
	print("RESULT: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
