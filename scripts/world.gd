extends RefCounted

signal sound_requested(cue: StringName)

const FirstLevel = preload("res://scripts/first_level.gd")
const LaterLevels = preload("res://scripts/later_levels.gd")
const FinalLevels = preload("res://scripts/final_levels.gd")
const Training = preload("res://scripts/training.gd")
const LEVELS = [FirstLevel.ROOMS, LaterLevels.LEVEL_TWO, LaterLevels.LEVEL_THREE, FinalLevels.LEVEL_FOUR, FinalLevels.LEVEL_FIVE]
const BODY_LIFE = 14.0
const SPIRIT_LIFE = 3.5
const DECAY_WARNING_TIME = 4.0
const SPIRIT_WARNING_TIME = 1.5
const VEIL_TIME = 2.6
const VEIL_COOLDOWN = 4.8
const BODY_SPEEDS = {"brute": 170.0, "skitter": 255.0, "shade": 220.0, "spirit": 240.0}
const HOST_SPEEDS = {"brute": 65.0, "skitter": 95.0, "shade": 80.0}
const BODY_HINTS = {
	"brute": "Brute smash breaks gates and hits nearby enemies.",
	"skitter": "Skitter dash crosses trenches and hits enemies in its path.",
	"shade": "Shade's Veil hides you from enemies for %.1fs." % VEIL_TIME,
}
const ARENA = Rect2(30, 110, 900, 470)
const EXIT = Rect2(890, 286, 40, 108)
const BODY_RADIUS = 14.0

var level_index = 0
var training = false
var practiced_veil = false
var room_index = 0
var room: Dictionary
var closed_gates: Array
var pos: Vector2
var facing = Vector2.RIGHT
var body = "spirit"
var life = SPIRIT_LIFE
var hp = 1
var hosts: Array = []
var paused = false
var level_cleared = false
var cooldown = 0.0
var dash = 0.0
var dash_start: Vector2
var veil = 0.0
var invulnerable = 0.0
var message = ""
var attention_time = 0.0
var failed_cue_wait = 0.0
var resets = 0


func reset(full = false):
	if full:
		room_index = 0
		resets = 0
	else:
		resets += 1
	reset_body()
	paused = false
	level_cleared = false
	enter_room()


func start_run(train: bool):
	training = train
	level_index = 0
	reset(true)


func reset_body():
	body = "spirit"
	life = SPIRIT_LIFE
	hp = 1
	cooldown = 0.0


func has_next_level() -> bool:
	return not training and level_index + 1 < LEVELS.size()


func next_level() -> bool:
	if not level_cleared or not has_next_level():
		return false
	level_index += 1
	reset(true)
	return true


func room_count() -> int:
	return rooms().size()


func rooms() -> Array:
	return Training.ROOMS if training else LEVELS[level_index]


func warning_time() -> float:
	return SPIRIT_WARNING_TIME if body == "spirit" else DECAY_WARNING_TIME


func enter_room():
	room = rooms()[room_index]
	practiced_veil = false
	closed_gates = room.gates.duplicate()
	pos = room.spawn
	facing = Vector2.RIGHT
	dash = 0.0
	veil = 0.0
	invulnerable = 0.7
	attention_time = 0.0
	failed_cue_wait = 0.0
	hosts.clear()
	for host in room.hosts:
		add_host(host[0], host[1], host[2] if host.size() == 3 else Vector2.INF)
	message = "Checkpoint set." if room_index > 0 else "Press E to possess an outlined host."


func add_host(p: Vector2, kind: String, patrol_end = Vector2.INF):
	var host = {"pos": p, "kind": kind, "hp": 3 if kind == "brute" else 2, "attack": 0.6, "alert": false}
	if patrol_end != Vector2.INF:
		host.patrol = [p, patrol_end]
		host.patrol_index = 1
	hosts.append(host)


func blocked(p: Vector2, crossing_trench = false) -> bool:
	if not ARENA.grow(-BODY_RADIUS).has_point(p):
		return true
	for solid in room.walls + closed_gates:
		if solid.grow(BODY_RADIUS).has_point(p):
			return true
	return not crossing_trench and over_trench(p)


func over_trench(p: Vector2) -> bool:
	for trench in room.trenches:
		if trench.grow(BODY_RADIUS).has_point(p):
			return true
	return false


func clear_between(a: Vector2, b: Vector2, across_trench = false) -> bool:
	var obstacles = room.walls + closed_gates
	if not across_trench:
		obstacles += room.trenches
	for obstacle in obstacles:
		var corners = [
			obstacle.position, Vector2(obstacle.end.x, obstacle.position.y),
			obstacle.end, Vector2(obstacle.position.x, obstacle.end.y),
		]
		for i in range(corners.size()):
			if Geometry2D.segment_intersects_segment(a, b, corners[i], corners[(i + 1) % 4]) != null:
				return false
	return true


func target() -> int:
	var found = -1
	var distance = 105.0
	for i in range(hosts.size()):
		var d = pos.distance_to(hosts[i].pos)
		if d < distance and not over_trench(pos) and clear_between(pos, hosts[i].pos):
			distance = d
			found = i
	return found


func possess() -> bool:
	if paused or level_cleared:
		return false
	if dash > 0:
		action_failed("Finish the dash before jumping to another host.")
		return false
	var i = target()
	if i < 0:
		action_failed("No host in reach. Move toward an enemy until it is outlined.")
		return false
	var host = hosts[i]
	pos = host.pos
	body = host.kind
	hp = host.hp
	life = BODY_LIFE
	cooldown = 0.25
	veil = 0.0
	invulnerable = 0.5
	hosts.remove_at(i)
	attention_time = 0.0
	message = BODY_HINTS[body]
	sound_requested.emit(&"possess")
	return true


func ability():
	if paused or level_cleared:
		return
	if body == "spirit":
		action_failed("The spirit has no ability. Find a host and press E.")
		return
	if cooldown > 0:
		action_failed("Ability recharging. Wait %.1fs." % cooldown)
		return
	attention_time = 0.0
	message = BODY_HINTS[body]
	if body == "brute":
		cooldown = 0.65
		var hit = false
		for gate in closed_gates.duplicate():
			if pos.distance_to(pos.clamp(gate.position, gate.end)) < 70.0:
				closed_gates.erase(gate)
				message = "Gate shattered."
				hit = true
		for host in hosts.duplicate():
			if pos.distance_to(host.pos) < 85.0 and clear_between(pos, host.pos):
				hit = true
				host.hp -= 2
				if host.hp <= 0:
					hosts.erase(host)
		if hit:
			sound_requested.emit(&"smash")
		else:
			action_failed("Smash missed. Get closer to a gate or enemy.")
	elif body == "skitter":
		cooldown = 1.1
		dash_start = pos
		dash = 0.23
		sound_requested.emit(&"dash")
	elif body == "shade":
		veil = VEIL_TIME
		practiced_veil = true
		cooldown = VEIL_COOLDOWN
		message = "Veil active. Enemies lose track of you."
		sound_requested.emit(&"veil")


func action_failed(reason: String):
	message = reason
	attention_time = 0.8
	if failed_cue_wait <= 0.0:
		failed_cue_wait = 0.4
		sound_requested.emit(&"action_failed")


func retry_room(reason = "Room retried."):
	reset()
	message = reason + " Fresh hosts are ready."
	attention_time = 0.8
	sound_requested.emit(&"retry")


func hurt():
	if invulnerable > 0 or dash > 0 or level_cleared:
		return
	if body == "spirit":
		retry_room("Spirit struck.")
	else:
		hp -= 1
		invulnerable = 0.8
		if hp <= 0:
			become_spirit()
		else:
			message = "Hit! %d HP left." % hp
			attention_time = 0.8
			sound_requested.emit(&"hurt")


func become_spirit():
	if dash > 0 and over_trench(pos):
		pos = dash_start
	body = "spirit"
	life = SPIRIT_LIFE
	hp = 1
	dash = 0.0
	veil = 0.0
	invulnerable = 0.7
	message = "Body lost! Reach an outlined host and press E."
	attention_time = 0.8
	sound_requested.emit(&"body_lost")


func step(dt: float, movement: Vector2):
	if paused or level_cleared:
		return
	var warning = warning_time()
	if life > warning and life - dt <= warning:
		sound_requested.emit(&"spirit_warning" if body == "spirit" else &"decay_warning")
	life -= dt
	cooldown = maxf(0, cooldown - dt)
	invulnerable = maxf(0, invulnerable - dt)
	attention_time = maxf(0, attention_time - dt)
	failed_cue_wait = maxf(0, failed_cue_wait - dt)
	if veil > 0:
		veil = maxf(0, veil - dt)
		if veil == 0:
			message = "Veil faded. Enemies can see you again."
	if life <= 0:
		if body == "spirit":
			retry_room("Spirit faded.")
			return
		become_spirit()

	move_body(dt, movement)
	if body != "spirit" and EXIT.has_point(pos):
		if room_index == room_count() - 1:
			if training and not practiced_veil:
				if not message.begins_with("Use Veil"):
					action_failed("Use Veil as the Shade before leaving. T retries this drill.")
				step_hosts(dt)
				return
			level_cleared = true
			message = "Level complete."
			sound_requested.emit(&"complete")
		else:
			room_index += 1
			if training:
				reset_body()
			enter_room()
			sound_requested.emit(&"checkpoint")
		return
	step_hosts(dt)


func move_body(dt: float, movement: Vector2):
	var dashing = dash > 0
	var direction = movement.limit_length()
	if direction.length() > 0.1 and not dashing:
		facing = direction.normalized()
	var speed: float = BODY_SPEEDS[body]
	var delta = facing * 650.0 * dt if dashing else direction * speed * dt
	var next = pos + Vector2(delta.x, 0)
	if not blocked(next, dashing):
		pos = next
	next = pos + Vector2(0, delta.y)
	if not blocked(next, dashing):
		pos = next
	if dashing:
		for host in hosts.duplicate():
			if pos.distance_to(host.pos) < 33.0 and clear_between(pos, host.pos, true):
				hosts.erase(host)
		dash = maxf(0, dash - dt)
		if dash == 0:
			if over_trench(pos):
				pos = dash_start
				action_failed("Dash fell short. Start closer to the trench edge.")
			elif dash_start.distance_to(pos) < 65.0:
				action_failed("Dash blocked. Face an open route before you dash.")


func step_hosts(dt: float):
	var pressure = mini(level_index, 3)
	var patrol_range = 205.0 + 20.0 * pressure
	var patrol_boost = 1.0 + 0.15 * pressure
	for host in hosts:
		host.attack = maxf(0, host.attack - dt)
		var patrolling = host.has("patrol")
		var distance: float = host.pos.distance_to(pos)
		var sight_range = patrol_range if patrolling else 205.0
		var travel: float = HOST_SPEEDS[host.kind] * dt * (patrol_boost if patrolling else 1.0)
		host.alert = veil == 0 and distance < sight_range and clear_between(host.pos, pos)
		if not host.alert:
			if patrolling:
				var goal: Vector2 = host.patrol[host.patrol_index]
				if host.pos.distance_to(goal) < 2.0:
					host.patrol_index = 1 - host.patrol_index
				move_host(host, host.patrol[host.patrol_index], travel)
			continue
		move_host(host, pos, travel)
		if distance < 30.0 and host.attack <= 0:
			host.attack = 1.0
			var before = resets
			hurt()
			if resets != before:
				return


func move_host(host: Dictionary, destination: Vector2, travel: float):
	var next_host: Vector2 = host.pos.move_toward(destination, travel)
	if not blocked(next_host):
		host.pos = next_host
