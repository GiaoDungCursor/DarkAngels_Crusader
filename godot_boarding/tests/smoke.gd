extends SceneTree
var failures = 0

func _initialize():
	call_deferred("run")

func check(value: bool, message: String):
	if not value:
		failures += 1
		push_error(message)

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game.begin()
	check(game.squad.size() == 3, "Three brothers must deploy")
	check(not game.deck.walkable(Vector2(-10, 10)), "Outside hull blocks movement")
	check(not game.deck.sight(Vector2(992, 704), Vector2(992, 832)), "Cover blocks shots")
	check(game.deck.path(game.EXIT, game.REACTOR).size() > 0, "Reactor is reachable")
	check(game.deck.path(game.REACTOR, game.COMMAND).size() > 0, "Command is reachable")
	var marine = game.squad[0]
	var rounds = marine.rounds
	game.toggle_tactical()
	game.simulate(1.0)
	check(game.elapsed == 0, "Tactical pause freezes simulation")
	check(not game.shoot(marine, game.REACTOR), "Paused weapons cannot fire")
	check(marine.rounds == rounds, "Paused shot preserves ammo")
	game.toggle_tactical()
	marine.position = Vector2(352, 800)
	game.spawn_enemy(Vector2(480, 800))
	var enemy = game.hostiles.back()
	check(game.shoot(marine, enemy.position), "First shot fires")
	check(enemy.hp == 66, "Clear shot damages hostile")
	check(not game.shoot(marine, enemy.position), "Cooldown prevents repeat shot")
	marine.rounds = 0
	game.reload_weapon(marine)
	check(marine.reload_left > 0, "Empty weapon reloads")
	for hostile in game.hostiles:
		hostile.hp = 0
	game.simulate(1.7)
	check(marine.rounds == 18, "Reload restores magazine")
	game.squad[1].position = marine.position + Vector2(40, 0)
	game.squad[1].hp = 0
	game.interact()
	check(game.squad[1].hp == 55 and game.medkits == 2, "Revive consumes one medkit")
	marine.position = game.COMMAND
	game.interact()
	check(game.stage == 0, "Uplink cannot start before power")
	marine.position = game.REACTOR
	game.interact()
	check(game.stage == 1 and game.deck.powered, "Power unlocks uplink")
	marine.position = game.COMMAND
	game.interact()
	check(game.stage == 2, "Uplink starts defense")
	for brother in game.squad:
		brother.position = game.EXIT
	game.update_objectives(5)
	check(game.hold_time == 0, "Leaving sanctum pauses defense timer")
	marine.position = game.COMMAND
	game.update_objectives(25)
	check(game.stage == 3, "Defense unlocks extraction")
	marine.position = game.EXIT
	game.squad[1].position = game.COMMAND
	game.interact()
	check(not game.ended, "Living brother outside extraction prevents win")
	for brother in game.squad:
		brother.position = game.EXIT
	game.interact()
	check(game.ended and game.won, "Extracted squad wins")
	check(not game.shoot(marine, game.REACTOR), "Ended mission rejects fire")
	game.queue_free()
	await process_frame
	print("BOARDING_SMOKE failures=", failures)
	quit(1 if failures else 0)
