extends SceneTree

func _initialize():
	call_deferred("review")

func review():
	var game=load("res://scenes/levels/office_rush.tscn").instantiate()
	root.add_child(game)
	game.hud.profile.read_only=true
	game.set_process(false)
	game.reset()
	var v=game.audio.voice
	for i in [1,2,0]:
		v.enter("run")
		v.captions=i
		v.language=i
		v.text_size=2
		game.dialogue_director.rail.announce("change")
		v.advance(.04,false)
		game.hud.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		var ok=img.save_png("res://docs/screenshots/captions_"+v.LANG[i]+".png")
		if ok!=OK or not v.active or not v.current_path.contains("/"+v.LANG[i]+"/"):
			quit(1)
			return
		print("Caption ",v.current_path)
		await create_timer(.28).timeout
	v.enter("menu")
	await create_timer(.35).timeout
	quit(0)
