extends Node2D

const World = preload("res://scripts/world.gd")
const Art = preload("res://scripts/foundry_art.gd")
const ABILITIES = {"spirit": "FIND A HOST", "brute": "SMASH", "skitter": "DASH", "shade": "VEIL"}
const MARKS = {"brute": "B", "skitter": "S", "shade": "V"}

var world = World.new()
var font = ThemeDB.fallback_font
var showing_title = true
var lesson_open = false
var closing = false
var menu_buttons: Array[Button] = []


func _ready():
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(close_game)
	world.sound_requested.connect($GameAudio.play_cue)
	world.start_run(false)
	add_menu_button("PLAY CAMPAIGN    [ENTER]", 386, false, true)
	add_menu_button("LEARN TO PLAY    [T]", 446, true, false)


func add_menu_button(caption: String, y: float, training: bool, primary: bool):
	var button = Button.new()
	button.text = caption
	button.position = Vector2(64, y)
	button.size = Vector2(380, 47)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Art.TEXT)
	button.add_theme_color_override("font_hover_color", Art.MINT)
	button.add_theme_color_override("font_pressed_color", Art.MINT)
	var accent = Art.MINT if primary else Art.GOLD
	for mode in ["normal", "hover", "pressed", "focus"]:
		var style = StyleBoxFlat.new()
		style.content_margin_left = 16
		style.bg_color = Color("203b40") if mode != "normal" else Color("19282e")
		style.border_color = accent
		style.set_border_width_all(2 if mode == "focus" else 1)
		if mode == "focus":
			style.draw_center = false
		button.add_theme_stylebox_override(mode, style)
	button.pressed.connect(start.bind(training))
	menu_buttons.append(button)
	add_child(button)


func start(training: bool):
	if closing:
		return
	world.start_run(training)
	showing_title = false
	lesson_open = training
	for button in menu_buttons:
		button.hide()
	$GameAudio.start_music()
	queue_redraw()


func return_to_title():
	showing_title = true
	lesson_open = false
	for button in menu_buttons:
		button.show()
	queue_redraw()


func close_game():
	if closing:
		return
	closing = true
	set_physics_process(false)
	set_process_unhandled_key_input(false)
	$GameAudio.stop_all()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()


func _unhandled_key_input(event):
	if not event.pressed or event.echo:
		return
	if event.keycode == KEY_M:
		$GameAudio.toggle_music()
		queue_redraw()
		return
	if showing_title:
		match event.keycode:
			KEY_ENTER, KEY_KP_ENTER: start(false)
			KEY_T: start(true)
		return
	if event.keycode == KEY_Q and (world.paused or world.level_cleared or lesson_open):
		return_to_title()
		return
	if lesson_open:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			lesson_open = false
		return
	match event.keycode:
		KEY_E: world.possess()
		KEY_SPACE: world.ability()
		KEY_ESCAPE: world.paused = not world.paused
		KEY_ENTER, KEY_KP_ENTER:
			if world.training and world.level_cleared:
				start(false)
			else:
				world.next_level()
		KEY_T:
			if not world.level_cleared:
				world.retry_room()
		KEY_R:
			world.reset(true)
			lesson_open = world.training
			$GameAudio.play_cue(&"retry")


func _physics_process(dt):
	if not showing_title and not lesson_open:
		var right = Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
		var left = Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
		var down = Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
		var up = Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
		var previous_room: int = world.room_index
		world.step(dt, Vector2(float(right) - float(left), float(down) - float(up)))
		lesson_open = world.training and world.room_index != previous_room
	queue_redraw()


func text(p: Vector2, value: String, size: int = 18, color: Color = Art.TEXT):
	draw_string(font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func draw_title():
	draw_rect(Rect2(0, 0, 960, 640), Art.INK)
	Art.field(self, Rect2(24, 24, 912, 592), Color("21383b"), Art.MINT)
	draw_rect(Rect2(25, 25, 508, 590), Color("131b23"))
	draw_line(Vector2(534, 26), Vector2(534, 614), Art.tint(Art.MINT, 0.4), 1)
	draw_line(Vector2(65, 110), Vector2(439, 110), Art.GOLD, 1)
	text(Vector2(63, 95), "A POSSESSION ESCAPE GAME", 15, Art.GOLD)
	text(Vector2(60, 200), "BORROWED", 59)
	text(Vector2(62, 274), "BODIES", 68, Art.MINT)
	text(Vector2(65, 326), "Escape the foundry in bodies that decay.", 18)
	text(Vector2(65, 351), "Borrow a guard. Use its ability. Keep moving.", 16, Art.MUTED)
	text(Vector2(65, 545), "%d levels   /   3 bodies   /   keyboard controls" % World.LEVELS.size(), 15, Art.MUTED)
	text(Vector2(65, 574), "M  MUSIC %s" % ("OFF" if $GameAudio.music_muted else "ON"), 13, Art.GOLD)

	var center = Vector2(737, 326)
	for radius in [95.0, 125.0, 162.0]:
		draw_arc(center, radius, 0, TAU, 72, Art.tint(Art.MINT, 0.24), 1.5, true)
	draw_line(Vector2(555, 326), Vector2(913, 326), Art.tint(Art.GOLD, 0.25))
	draw_line(Vector2(737, 123), Vector2(737, 518), Art.tint(Art.GOLD, 0.25))
	Art.actor(self, Vector2(737, 172), "brute", 2.4)
	Art.actor(self, Vector2(645, 357), "skitter", 2.3)
	Art.actor(self, Vector2(824, 357), "shade", 2.4)
	Art.actor(self, center, "spirit", 1.4)
	text(Vector2(714, 245), "BRUTE", 13, Art.GOLD)
	text(Vector2(611, 418), "SKITTER", 13, Art.MINT)
	text(Vector2(799, 418), "SHADE", 13, Art.BODY_COLORS.shade)


func draw_arena():
	Art.room(self, world)
	var exit_label = "EXIT" if world.room_index == world.room_count() - 1 else "NEXT"
	text(Vector2(864, 271), exit_label, 14, Art.MINT)
	for gate in world.closed_gates:
		text(Vector2(gate.position.x - 52, gate.position.y + 17), "SMASH", 12, Art.GOLD)
	for trench in world.room.trenches:
		text(Vector2(trench.position.x + 7, trench.position.y + 16), "DASH", 12, Color("bdcafa"))
	for host in world.hosts:
		if host.has("patrol"):
			var track = Art.tint(Art.MUTED, 0.42)
			draw_line(host.patrol[0], host.patrol[1], track, 1)
			draw_circle(host.patrol[0], 3, track)
			draw_circle(host.patrol[1], 3, track)

	var selected: int = world.target() if world.dash == 0 else -1
	for i in range(world.hosts.size()):
		var host = world.hosts[i]
		Art.actor(self, host.pos, host.kind)
		text(host.pos + Vector2(-4, -25), MARKS[host.kind], 14, Art.BODY_COLORS[host.kind])
		if host.has("patrol") and host.alert:
			text(host.pos + Vector2(15, -25), "!", 17, Art.ALERT)
		if i == selected:
			draw_arc(host.pos, 27, 0, TAU, 40, Art.MINT, 2.5, true)
			var badge = "E  " + Art.BODY_NAMES[host.kind]
			var width = font.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var badge_pos: Vector2 = host.pos + Vector2(-width * 0.5, 31)
			draw_rect(Rect2(badge_pos - Vector2(4, 0), Vector2(width + 8, 17)), Art.INK)
			text(badge_pos + Vector2(0, 13), badge, 12, Art.MINT)


func draw_player(urgent: bool):
	var p: Vector2 = world.pos
	var facing: Vector2 = world.facing
	if world.dash > 0:
		draw_line(p - facing * 53, p, Art.tint(Art.MINT, 0.36), 11, true)
		draw_line(p - facing * 36, p, Art.MINT, 3, true)
	if world.body == "brute" and world.cooldown > 0.49:
		var shock = (0.65 - world.cooldown) / 0.16
		draw_arc(p, lerpf(23, 85, shock), 0, TAU, 40, Art.tint(Art.GOLD, 1.0 - shock), 3, true)

	draw_arc(p, 22, 0, TAU, 40, Art.MINT, 1.5, true)
	Art.actor(self, p, world.body, 1.0, 0.47 if world.veil > 0 else 1.0)
	if world.veil > 0:
		draw_arc(p, 28, -PI / 2, -PI / 2 + TAU * world.veil / World.VEIL_TIME, 40, Art.BODY_COLORS.shade, 3, true)
	if urgent:
		var warning = clampf(world.life / world.warning_time(), 0, 1)
		draw_arc(p, 34, -PI / 2, -PI / 2 + TAU * warning, 40, Art.ALERT, 2.5, true)
	var tip = p + facing * 31
	Art.polygon(self, [tip, tip - facing * 7 + facing.orthogonal() * 4, tip - facing * 7 - facing.orthogonal() * 4], Art.TEXT)


func draw_hud(urgent: bool):
	draw_rect(Rect2(0, 0, 960, 110), Art.INK)
	draw_rect(Rect2(0, 581, 960, 59), Art.INK)
	var chapter = "TRAINING" if world.training else "LEVEL %d / %d" % [world.level_index + 1, World.LEVELS.size()]
	text(Vector2(25, 28), world.room.name.to_upper(), 24)
	text(Vector2(716, 27), "%s    ROOM %d/%d" % [chapter, world.room_index + 1, world.room_count()], 14, Art.GOLD)

	var body_color: Color = Art.BODY_COLORS[world.body]
	Art.panel(self, Rect2(24, 38, 220, 44), body_color)
	text(Vector2(37, 57), world.body.to_upper(), 17, body_color)
	for i in range(3 if world.body == "brute" else (1 if world.body == "spirit" else 2)):
		draw_rect(Rect2(38 + i * 22, 65, 17, 7), body_color if i < world.hp else Color("414346"))
	text(Vector2(104, 74), "%d HP" % world.hp, 12, Art.MUTED)

	Art.panel(self, Rect2(255, 38, 239, 44), Art.GOLD)
	text(Vector2(268, 57), ABILITIES[world.body], 16)
	var ability_state = "SPACE   READY"
	if world.veil > 0:
		ability_state = "%.1fs HIDDEN" % world.veil
	elif world.body == "spirit":
		ability_state = "E   POSSESS"
	elif world.cooldown > 0:
		ability_state = "%.1fs RECHARGING" % world.cooldown
	text(Vector2(268, 74), ability_state, 12, Art.MUTED)

	var alert = Art.ALERT if urgent else Art.MINT
	Art.panel(self, Rect2(505, 38, 430, 44), alert)
	var life_text = "SPIRIT WINDOW" if world.body == "spirit" else "BODY LIFE"
	if urgent:
		life_text = "SPIRIT FADING   /   FIND A HOST" if world.body == "spirit" else "BODY DECAYING   /   PLAN A SWAP"
	text(Vector2(518, 57), life_text, 14, alert)
	text(Vector2(868, 57), "%.1fs" % world.life, 17, alert)
	var duration = World.SPIRIT_LIFE if world.body == "spirit" else World.BODY_LIFE
	draw_rect(Rect2(519, 67, 402, 5), Color("343b41"))
	draw_rect(Rect2(519, 67, 402 * clampf(world.life / duration, 0, 1), 5), alert)

	text(Vector2(25, 102), "WASD / ARROWS  Move      E  Possess      SPACE  Ability      ESC  Pause      T  Retry room      M  Music", 14, Art.MUTED)
	text(Vector2(26, 604), world.room.hint, 14, Art.MUTED)
	if world.attention_time > 0:
		draw_rect(Rect2(25, 612, 3, 19), Art.ALERT)
	text(Vector2(36, 626), world.message, 16, Art.ALERT if world.attention_time > 0 else Art.TEXT)


func draw_overlay():
	draw_rect(Rect2(0, 110, 960, 470), Color("0d1118b0"))
	if lesson_open:
		Art.panel(self, Rect2(64, 186, 832, 267))
		text(Vector2(87, 221), "TRAINING   /   DRILL %d OF %d" % [world.room_index + 1, world.room_count()], 14, Art.GOLD)
		text(Vector2(87, 263), world.room.name.to_upper(), 32)
		for i in range(world.room.lesson.size()):
			text(Vector2(87, 306 + i * 30), world.room.lesson[i], 17)
		text(Vector2(87, 422), "ENTER  Start drill        Q  Return to title", 16, Art.MINT)
	elif world.level_cleared:
		Art.panel(self, Rect2(195, 225, 570, 169))
		var heading = "LEVEL CLEAR"
		var choices = "ENTER  Next level      R  Restart level      Q  Title"
		if world.training:
			heading = "TRAINING COMPLETE"
			choices = "ENTER  Start campaign      R  Replay training      Q  Title"
		elif not world.has_next_level():
			heading = "YOU ESCAPED"
			choices = "R  Replay last level      Q  Title"
		text(Vector2(224, 288), heading, 36, Art.MINT)
		text(Vector2(225, 343), choices, 17)
	else:
		Art.panel(self, Rect2(195, 225, 570, 169))
		text(Vector2(224, 288), "PAUSED", 36)
		text(Vector2(225, 330), "ESC  Resume      T  Retry room      R  Restart level", 17)
		text(Vector2(225, 359), "Q  Title      M  Music %s" % ("off" if $GameAudio.music_muted else "on"), 16, Art.MUTED)


func _draw():
	if showing_title:
		draw_title()
		return
	var urgent = world.life <= world.warning_time() and not world.level_cleared and not lesson_open
	draw_arena()
	draw_player(urgent)
	draw_hud(urgent)
	if lesson_open or world.paused or world.level_cleared:
		draw_overlay()
