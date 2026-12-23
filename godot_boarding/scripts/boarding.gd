extends Node2D
const Deck = preload("res://scripts/deck.gd")
const Trooper = preload("res://scripts/trooper.gd")
const REACTOR = Vector2(1184, 288)
const COMMAND = Vector2(2208, 800)
const EXIT = Vector2(288, 864)
const GOLD = Color("cdb17c")
var deck
var squad: Array = []
var hostiles: Array = []
var controlled = 0
var stage = 0
var hold_time = 0.0
var spawn_clock = 0.0
var wave = 0
var elapsed = 0.0
var tactical = false
var started = false
var ended = false
var won = false
var grenades = 3
var medkits = 3
var effects: Array = []
var focused = null
var camera: Camera2D
var hud: CanvasLayer
var objective: Label
var resources: Label
var status: Label
var pause_button: Button
var roster: Array = []
var overlay: Panel
var overlay_title: Label
var overlay_body: Label
var begin_button: Button
var notice = "Breach sealed. Restore auxiliary power."
var notice_left = 6.0
var shake = 0.0
var sound: AudioStreamPlayer

func _ready():
	deck = Deck.new()
	deck.z_index = -10
	add_child(deck)
	for i in 3:
		var marine = Trooper.new()
		marine.callsign = ["VARRO", "MAREK", "IOLAN"][i]
		marine.position = EXIT + Vector2(i * 60, (i % 2) * 70)
		marine.goal = marine.position
		squad.append(marine)
		add_child(marine)
	for p in [Vector2(930, 620), Vector2(1100, 1030), Vector2(1290, 220), Vector2(1950, 800), Vector2(2310, 1010)]:
		spawn_enemy(p)
	camera = Camera2D.new()
	camera.position = EXIT + Vector2(230, 0)
	camera.zoom = Vector2.ONE * 0.92
	add_child(camera)
	sound = AudioStreamPlayer.new()
	sound.stream = preload("res://assets/attack.wav")
	sound.volume_db = -19
	add_child(sound)
	build_hud()
	select_marine(0)
	refresh_hud()

func spawn_enemy(p: Vector2):
	var enemy = Trooper.new()
	enemy.friendly = false
	enemy.position = p
	enemy.goal = p
	hostiles.append(enemy)
	add_child(enemy)

func begin():
	started = true
	overlay.hide()

func select_marine(index: int):
	if index < 0 or index >= squad.size() or squad[index].hp <= 0:
		return
	controlled = index
	for i in squad.size():
		squad[i].selected = i == index
	refresh_hud()

func toggle_tactical():
	if not started or ended:
		return
	tactical = not tactical
	refresh_hud()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if not started and event.keycode == KEY_ENTER:
			begin()
			return
		if ended:
			return
		match event.keycode:
			KEY_SPACE, KEY_ESCAPE: toggle_tactical()
			KEY_1: select_marine(0)
			KEY_2: select_marine(1)
			KEY_3: select_marine(2)
			KEY_TAB:
				for step in range(1, 4):
					var i = (controlled + step) % 3
					if squad[i].hp > 0:
						select_marine(i)
						break
			KEY_E:
				if started and not tactical: interact()
			KEY_R:
				if started and not tactical: reload_weapon(squad[controlled])
			KEY_G:
				if started and not tactical: grenade(get_global_mouse_position())
			KEY_H:
				squad[controlled].order = "HOLD"
				squad[controlled].goal = squad[controlled].position
			KEY_F:
				focused = null
				for marine in squad:
					marine.order = "FOLLOW"
				say("Squad regrouping on the active brother.")
	if not started or ended:
		return
	if event is InputEventMouseButton and event.pressed:
		var point = get_global_mouse_position()
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x + 0.08, 0.55, 1.3)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x - 0.08, 0.55, 1.3)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			var target = enemy_near(point, 40)
			if target != null:
				focused = target
				say("Focus fire marked. F clears the target.")
			elif deck.walkable(point, 20):
				var marine = squad[controlled]
				marine.order = "MOVE"
				marine.goal = point
				marine.repath = 0
				say("%s: move order queued." % marine.callsign)
		elif event.button_index == MOUSE_BUTTON_LEFT and tactical:
			for i in squad.size():
				if squad[i].position.distance_to(point) < 36:
					select_marine(i)
					break

func _physics_process(dt):
	if started and not ended and not tactical:
		simulate(dt)
	if started:
		camera.position = camera.position.lerp(squad[controlled].position, 1.0 - exp(-6.0 * dt))
		camera.offset = Vector2(sin(elapsed * 173), cos(elapsed * 139)) * shake
		if not tactical:
			shake = move_toward(shake, 0, dt * 25)
	refresh_hud()
	queue_redraw()

func simulate(dt: float):
	if not started or ended or tactical:
		return
	elapsed += dt
	notice_left -= dt
	for actor in squad + hostiles:
		if actor.hp <= 0:
			continue
		actor.cooldown = maxf(0, actor.cooldown - dt)
		actor.flash = maxf(0, actor.flash - dt)
		if actor.reload_left > 0:
			actor.reload_left = maxf(0, actor.reload_left - dt)
			if actor.reload_left <= 0:
				actor.rounds = 18
		actor.moving = false
		actor.stride += dt * 13
	var active = squad[controlled]
	var movement = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))).normalized()
	if movement.length_squared() > 0:
		active.order = "FOLLOW"
		active.position = deck.travel(active.position, movement * 185 * dt)
		active.moving = true
	active.facing = active.position.angle_to_point(get_global_mouse_position())
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and get_viewport().gui_get_hovered_control() == null:
		shoot(active, get_global_mouse_position())
	for i in squad.size():
		var marine = squad[i]
		if marine.hp <= 0:
			continue
		if marine.order == "MOVE":
			navigate(marine, marine.goal, 175, dt)
			if marine.position.distance_to(marine.goal) < 28:
				marine.order = "HOLD"
		elif i != controlled and marine.order == "FOLLOW":
			var goal = active.position + Vector2(-70, (i - controlled) * 48)
			if not deck.walkable(goal, 20):
				goal = active.position
			if marine.position.distance_to(goal) > 55:
				navigate(marine, goal, 195, dt)
		if i != controlled:
			var target = best_target(marine, hostiles, 540)
			if focused != null and focused.hp > 0 and marine.position.distance_to(focused.position) < 540 and deck.sight(marine.position, focused.position):
				target = focused
			if target != null:
				marine.facing = marine.position.angle_to_point(target.position)
				shoot(marine, target.position)
			if marine.rounds == 0:
				reload_weapon(marine)
	for enemy in hostiles:
		if enemy.hp <= 0:
			continue
		var target = best_target(enemy, squad, 10000, false)
		if target == null:
			continue
		var distance = enemy.position.distance_to(target.position)
		if distance < 730 or stage == 2:
			if distance > 270 or not deck.sight(enemy.position, target.position):
				navigate(enemy, target.position, 110, dt)
			if distance < 450 and deck.sight(enemy.position, target.position):
				enemy.facing = enemy.position.angle_to_point(target.position)
				shoot(enemy, target.position)
		if enemy.rounds == 0:
			reload_weapon(enemy)
	for i in range(effects.size() - 1, -1, -1):
		effects[i].life -= dt
		if effects[i].life <= 0:
			effects.remove_at(i)
	update_objectives(dt)
	if active.hp <= 0:
		var survivor = -1
		for i in squad.size():
			if squad[i].hp > 0:
				survivor = i
		if survivor == -1:
			finish(false)
		else:
			select_marine(survivor)

func navigate(actor, destination: Vector2, speed: float, dt: float):
	actor.repath -= dt
	if actor.repath <= 0:
		actor.route = deck.path(actor.position, destination)
		actor.repath = 0.4
		if actor.route.size() > 0:
			actor.route.remove_at(0)
	if actor.route.is_empty():
		return
	var next: Vector2 = actor.route[0]
	if actor.position.distance_to(next) < 8:
		actor.route.remove_at(0)
		return
	var direction = actor.position.direction_to(next)
	actor.position = deck.travel(actor.position, direction * minf(speed * dt, actor.position.distance_to(next)))
	actor.moving = true
	actor.facing = direction.angle()

func best_target(actor, candidates: Array, reach: float, require_sight: bool = true):
	var chosen = null
	var nearest = reach
	for candidate in candidates:
		var distance = actor.position.distance_to(candidate.position)
		if candidate.hp > 0 and distance < nearest and (not require_sight or deck.sight(actor.position, candidate.position)):
			chosen = candidate
			nearest = distance
	return chosen

func enemy_near(point: Vector2, radius: float):
	for enemy in hostiles:
		if enemy.hp > 0 and enemy.position.distance_to(point) < radius:
			return enemy
	return null

func reload_weapon(actor):
	if actor.hp > 0 and actor.reload_left <= 0 and actor.rounds < 18:
		actor.reload_left = 1.65

func shoot(actor, aim: Vector2) -> bool:
	if tactical or ended or not started or actor.hp <= 0 or actor.cooldown > 0 or actor.reload_left > 0 or actor.rounds <= 0:
		return false
	actor.rounds -= 1
	actor.cooldown = 0.24 if actor.friendly else 1.1
	actor.flash = 0.075
	var direction = actor.position.direction_to(aim)
	var end: Vector2 = actor.position
	var hit = null
	var candidates = hostiles if actor.friendly else squad
	for step in range(1, 76):
		var p: Vector2 = actor.position + direction * step * 8
		if not deck.walkable(p):
			break
		end = p
		for candidate in candidates:
			if candidate.hp > 0 and candidate.position.distance_to(p) < 23:
				hit = candidate
				break
		if hit != null:
			break
	if hit != null:
		hit.hp = maxf(0, hit.hp - (34 if actor.friendly else 8))
		effects.append({"a": end, "b": end, "life": 0.35, "blast": true, "radius": 22.0})
	effects.append({"a": actor.position, "b": end, "life": 0.08, "blast": false, "radius": 0.0})
	if actor == squad[controlled]:
		shake = 3.0
		if sound != null: sound.play()
	return true

func grenade(point: Vector2) -> bool:
	var active = squad[controlled]
	if tactical or ended or not started or grenades <= 0 or active.position.distance_to(point) > 420 or not deck.sight(active.position, point):
		return false
	grenades -= 1
	for enemy in hostiles:
		if enemy.hp > 0 and enemy.position.distance_to(point) < 135 and deck.sight(point, enemy.position):
			enemy.hp = maxf(0, enemy.hp - 85)
	effects.append({"a": point, "b": point, "life": 0.5, "blast": true, "radius": 135.0})
	shake = 9.0
	say("Frag detonated. %d remaining." % grenades)
	return true

func interact():
	if tactical or ended or not started:
		return
	var active = squad[controlled]
	for marine in squad:
		if marine.hp <= 0 and active.position.distance_to(marine.position) < 90 and medkits > 0:
			marine.hp = 55
			marine.order = "FOLLOW"
			medkits -= 1
			say("Brother recovered. %d medkits remain." % medkits)
			return
	if stage == 0 and active.position.distance_to(REACTOR) < 100:
		stage = 1
		deck.powered = true
		deck.queue_redraw()
		say("Power restored. Reach the command sanctum.")
	elif stage == 1 and active.position.distance_to(COMMAND) < 110:
		stage = 2
		hold_time = 0
		spawn_clock = 0
		say("Uplink active. Hold the sanctum for 25 seconds.")
	elif stage == 3 and active.position.distance_to(EXIT) < 110:
		for marine in squad:
			if marine.hp > 0 and marine.position.distance_to(EXIT) > 220:
				say("Regroup surviving brothers at the breach. Press F.")
				return
		finish(true)
	else:
		say("Approach the marked terminal. E also revives nearby downed brothers.")

func update_objectives(dt: float):
	if stage != 2:
		return
	var defended = false
	for marine in squad:
		if marine.hp > 0 and marine.position.distance_to(COMMAND) < 230:
			defended = true
	if defended:
		hold_time += dt
	spawn_clock -= dt
	if spawn_clock <= 0 and wave < 3:
		spawn_enemy(Vector2(1792 + 32, 832))
		spawn_enemy(Vector2(2464, 1120))
		spawn_clock = 8
		wave += 1
	if hold_time >= 25:
		stage = 3
		say("Data secured. Return to the breach with your surviving squad.")

func finish(victory: bool):
	ended = true
	won = victory
	tactical = false
	overlay_title.text = "EXTRACTION COMPLETE" if victory else "SQUAD LOST"
	overlay_body.text = "Data secured. The chapter remembers.\nMission time: %d seconds.\n\nThis is the first playable boarding prototype." % int(elapsed) if victory else "All brothers are down.\nUse tactical pause, cover and revive nearby allies with E."
	begin_button.text = "REDEPLOY"
	overlay.show()

func say(message: String):
	notice = message
	notice_left = 5

func build_hud():
	hud = CanvasLayer.new()
	add_child(hud)
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)
	var top = panel(root, Vector2(22, 20), Vector2(1396, 70))
	label(top, "DARK ANGELS  /  BOARDING ACTION", Vector2(20, 12), 21, GOLD)
	label(top, "OPERATION 01   •   THE SILENT VESSEL", Vector2(20, 42), 12, Color("8d9e99"))
	resources = label(top, "", Vector2(680, 24), 16, Color("c6d1c9"))
	pause_button = button(top, "SPACE · TACTICAL PAUSE", Vector2(1120, 15), Vector2(252, 42), toggle_tactical)
	var mission = panel(root, Vector2(22, 108), Vector2(410, 102))
	label(mission, "MISSION DIRECTIVE", Vector2(17, 10), 12, GOLD)
	objective = label(mission, "", Vector2(17, 34), 17, Color("e1e4d9"))
	objective.size = Vector2(380, 63)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var bottom = panel(root, Vector2(22, 786), Vector2(1396, 94))
	for i in 3:
		var index = i
		var b = button(bottom, "", Vector2(12 + i * 207, 12), Vector2(196, 68), func(): select_marine(index))
		roster.append(b)
	label(bottom, "WASD Move    LMB Fire    R Reload    G Frag    E Interact / Revive", Vector2(650, 17), 14, Color("d9ddce"))
	label(bottom, "1–3 Switch    RMB Move / Focus fire    H Hold    F Regroup    Wheel Zoom", Vector2(650, 46), 13, Color("9daea5"))
	status = label(root, "", Vector2(32, 747), 17, GOLD)
	overlay = panel(root, Vector2(385, 220), Vector2(670, 445))
	label(overlay, "DARK ANGELS / MISSION BRIEFING", Vector2(30, 24), 14, GOLD)
	overlay_title = label(overlay, "THE SILENT VESSEL", Vector2(30, 65), 34, Color("e6e1d3"))
	overlay_body = label(overlay, "A chapter vessel has stopped answering.\nLead three brothers through its sealed decks.\n\n01   Restore auxiliary power\n02   Secure the command uplink\n03   Extract the surviving squad\n\nSPACE freezes combat so you can issue orders.\nRight-click the deck to move, or a hostile to focus fire.", Vector2(30, 125), 18, Color("b9c6bb"))
	begin_button = button(overlay, "BREACH THE HULL   /   ENTER", Vector2(30, 365), Vector2(610, 52), func():
		if ended: get_tree().reload_current_scene()
		else: begin())

func panel(parent: Node, at: Vector2, dimensions: Vector2) -> Panel:
	var box = Panel.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.05, 0.96)
	style.border_color = Color("53604f")
	style.set_border_width_all(1)
	box.add_theme_stylebox_override("panel", style)
	box.position = at
	box.size = dimensions
	parent.add_child(box)
	return box

func label(parent: Node, text: String, at: Vector2, font_size: int, color: Color) -> Label:
	var item = Label.new()
	item.text = text
	item.position = at
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", color)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

func button(parent: Node, text: String, at: Vector2, dimensions: Vector2, action: Callable) -> Button:
	var item = Button.new()
	item.text = text
	item.position = at
	item.size = dimensions
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_size_override("font_size", 15)
	item.pressed.connect(action)
	parent.add_child(item)
	return item

func refresh_hud():
	if objective == null: return
	objective.text = ["01  Restore auxiliary power · E at reactor", "02  Activate command uplink · E at sanctum", "03  Hold command room · %d / 25 s" % int(hold_time), "04  Return to breach · E to extract"][stage]
	resources.text = "FRAG  %d     MEDKIT  %d     %02d:%02d" % [grenades, medkits, int(elapsed) / 60, int(elapsed) % 60]
	pause_button.text = "SPACE · RESUME COMBAT" if tactical else "SPACE · TACTICAL PAUSE"
	status.text = "TACTICAL PAUSE  /  Select a brother, right-click to issue orders" if tactical else (notice if notice_left > 0 else "Follow the gold marker. Keep your brothers alive.")
	for i in roster.size():
		var marine = squad[i]
		var ammo = "RELOADING" if marine.reload_left > 0 else "%02d / 18" % marine.rounds
		roster[i].text = "%d  %s   %s\n%s" % [i + 1, marine.callsign, "◀" if i == controlled else "", "DOWN · E to revive" if marine.hp <= 0 else "HP %d  ·  %s  ·  %s" % [int(marine.hp), ammo, marine.order]]
		roster[i].disabled = marine.hp <= 0

func _draw():
	var targets = [REACTOR, COMMAND, COMMAND, EXIT]
	var target: Vector2 = targets[stage]
	for p in [REACTOR, COMMAND, EXIT]:
		draw_rect(Rect2(p - Vector2(32, 24), Vector2(64, 48)), Color("152c2b"))
		draw_rect(Rect2(p - Vector2(24, 15), Vector2(48, 30)), Color("51847d"))
	draw_arc(target, 58 + sin(elapsed * 3) * 4, 0, TAU, 48, GOLD, 2, true)
	draw_string(ThemeDB.fallback_font, target + Vector2(-33, -72), "[E]" if stage != 2 else "DEFEND", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GOLD)
	if started and not ended:
		var active = squad[controlled]
		if active.position.distance_to(target) > 170:
			var direction = active.position.direction_to(target)
			var tip = active.position + direction * 105
			var side = direction.orthogonal() * 8
			draw_colored_polygon(PackedVector2Array([tip + direction * 14, tip - side, tip + side]), GOLD)
		if focused != null and focused.hp > 0:
			draw_arc(focused.position, 39, 0, TAU, 32, Color("ef936d"), 2)
		for marine in squad:
			if marine.hp > 0 and marine.order == "MOVE":
				draw_dashed_line(marine.position, marine.goal, Color("81b7a0"), 1.5, 10)
				draw_arc(marine.goal, 20, 0, TAU, 24, GOLD, 2)
	for effect in effects:
		if effect.blast:
			draw_circle(effect.a, effect.radius * (1.0 - effect.life), Color(1, 0.55, 0.23, effect.life * 0.4))
			draw_arc(effect.a, effect.radius * (1.0 - effect.life), 0, TAU, 32, Color(1, 0.7, 0.35, effect.life), 3)
		else:
			draw_line(effect.a, effect.b, Color("f3d190"), 2, true)
