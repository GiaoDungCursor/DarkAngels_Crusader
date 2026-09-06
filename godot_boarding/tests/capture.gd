extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	DirAccess.make_dir_recursive_absolute("res://build/review")
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/review/01-briefing.png")
	game.begin()
	game.squad[0].position = Vector2(1230, 830)
	game.squad[1].position = Vector2(1140, 780)
	game.squad[2].position = Vector2(1140, 900)
	game.camera.position = Vector2(1400, 820)
	game.camera.zoom = Vector2.ONE * 0.8
	game.camera.reset_smoothing()
	game.refresh_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/review/02-boarding.png")
	game.toggle_tactical()
	game.squad[0].order = "MOVE"
	game.squad[0].goal = Vector2(1700, 830)
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/review/03-tactical.png")
	quit()
