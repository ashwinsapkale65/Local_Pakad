extends SceneTree

const Game=preload("res://scenes/levels/office_rush.tscn")
const Rush=preload("res://scripts/gameplay/rush.gd")
var game
var failed=0
var capture=false
var shots={"street":3,"jump":29.7,"ride":149,"rush":174,"station":308,"bridge":380,"train":390,"platform":412,"boarding":458}

func _initialize():
	call_deferred("play")

func check(ok,what):
	if not ok:
		push_error("FAIL "+what)
		failed+=1

func snap(key):
	if not capture: return
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var result=img.save_png("res://docs/screenshots/"+key+".png")
	check(result==OK,"save "+key)
	print("Captured ",key)

func touch(p,down):
	var e=InputEventScreenTouch.new()
	e.index=0
	e.pressed=down
	e.position=p
	Input.parse_input_event(e)

func keypress(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	Input.parse_input_event(event)
	event=event.duplicate()
	event.pressed=false
	Input.parse_input_event(event)

func frame(dt):
	game._process(dt)
	game.hud._process(dt)

func play():
	capture=DisplayServer.get_name()!="headless"
	game=Game.instantiate()
	root.add_child(game)
	game.hud.profile.read_only=true
	game.set_process(false)
	game.hud.set_process(false)
	game.audio.enabled=false
	frame(.06)
	for i in 3: await process_frame
	await snap("menu")
	game.hud.activate("modes")
	await snap("modes")
	game.hud.activate("mode2")
	check(game.mode_id==2 and game.city.weather.intensity>0,"mode selection")
	game.hud.activate("rank")
	game.hud.activate("mode0")
	check(game.selection==1,"Office difficulty preserved")
	game.hud.activate("mode2")
	check(game.selection==2,"Monsoon difficulty preserved")
	game.hud.activate("mode0")
	game.hud.activate("back")
	game.hud.activate("settings")
	await snap("settings")
	game.hud.activate("gfx")
	check(not game.city.sun.shadow_enabled,"low quality")
	game.hud.activate("gfx")
	game.hud.activate("gfx")
	game.hud.activate("lang")
	game.hud.say("train")
	check(game.hud.speech in ["There's our local!","Think I'll get a window seat?"],"English")
	game.hud.activate("lang")
	game.hud.activate("fov")
	check(game.cam.base_fov==75,"adjust FOV")
	game.hud.activate("fov")
	game.hud.activate("fov")
	game.hud.activate("back")
	game.hud.activate("next")
	check(game.hero.outfit=="meera","preview switch")
	game.hud.activate("prev")
	game.hud.queue_redraw()
	await process_frame
	await process_frame
	if capture:
		touch(Vector2(360,1060)*root.size.y/1280.0,true)
		touch(Vector2(360,1060)*root.size.y/1280.0,false)
		await process_frame
		check(game.mode=="run","tap Play")
	if game.mode!="run": game.reset()
	keypress(KEY_P)
	await process_frame
	frame(1.0)
	check(game.mode=="paused" and game.rush.remaining==60,"pause")
	check(game.touches.is_empty() and not game.held,"pause clears input")
	await snap("pause")
	keypress(KEY_P)
	await process_frame
	if game.mode=="paused": game.pause_game()
	touch(Vector2(210,440),true)
	touch(Vector2(330,440),false)
	await process_frame
	check(game.rush.lane==1,"swipe right")
	keypress(KEY_LEFT)
	await process_frame
	check(game.rush.lane==0,"key left")
	if capture:
		frame(.022)
		await process_frame
		await RenderingServer.frame_post_draw
		var point=Vector2(607,1150)*root.size.y/1280.0
		touch(point,true)
		await process_frame
		frame(.135)
		check(game.rush.sprint and game.rush.stamina<100,"hold Sprint")
		touch(point,false)
		await process_frame
		check(not game.held,"release Sprint")
	game.reset()
	game.rush.distance=107
	for i in 9: frame(.05)
	keypress(KEY_DOWN)
	await process_frame
	for i in 4: frame(.05)
	await snap("slide")
	for i in 9: frame(.05)
	check(game.rush.hits==0,"banner slide")
	game.reset()
	var jumptest=false
	var seen_ride=false
	for i in 2100:
		var r=game.rush
		preload("res://tests/driver.gd").steer(game)
		if not jumptest and r.distance>26:
			game.command("jump")
			jumptest=true
		game.held=i%180<52
		frame(1.0/30)
		if game.ride.visible: seen_ride=true
		for label in shots.keys():
			if r.distance>=shots[label]:
				await snap(label)
				shots.erase(label)
		if game.mode!="run": break
		if i%120==0: await process_frame
	print("Run ",game.mode," distance ",game.rush.distance," hits ",game.rush.hits," coins ",game.rush.coins," score ",game.rush.score)
	check(game.rush.hits==0 and game.mode=="board" and seen_ride,"clear route")
	for i in 100:
		frame(.037)
		if i==19: await snap("step_in")
		if i==52: await snap("victory")
		if i==65: check(game.city.train.can_board(),"stationary during celebration")
	check(game.mode=="won" and game.city.train.speed>0 and game.city.train.openness==0,"departure after boarding")
	game.hud.activate("play")
	check(game.rush.score==0 and not game.city.train.can_board(),"replay reset")
	for i in 1950:
		frame(.03333)
		if game.mode=="late": break
		if i%180==0: await process_frame
	check(game.mode=="late" and game.rush.hits>0,"timeout")
	for i in 35: frame(.044)
	await snap("late")
	game.hud.activate("records")
	await snap("records")
	game.hud.activate("back")
	game.hud.activate("play")
	check(game.mode=="run" and game.rush.remaining==60,"timeout retry")
	game.hud.activate("home")
	check(game.mode=="menu" and game.hud.wallet>0 and game.hud.best>0,"return")
	print("Playthrough failures ",failed)
	quit(failed)
