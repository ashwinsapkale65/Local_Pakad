extends SceneTree
var fails=0
var game
const Driver=preload("res://tests/driver.gd")
func _initialize():
	call_deferred("play")

func snap(key):
	if DisplayServer.get_name()=="headless": return
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/screenshots/"+key+".png")

func play():
	game=load("res://scenes/levels/office_rush.tscn").instantiate()
	root.add_child(game)
	game.hud.profile.read_only=true
	game.set_process(false)
	game.hud.set_process(false)
	game.audio.enabled=false
	var cases=[
		["morning",0,0,2,["boss","queue"]],
		["heavy",1,1,2,["signal","slow","surge","last"]],
		["cloudy",0,2,1,["delay","pass"]],
		["showers",2,3,2,["no_auto","platform"]],
		["monsoon",2,4,1,["delay","platform","last"]],
		["evening",1,5,1,["pass"]]]
	for i in cases.size():
		var item=cases[i]
		game.mode_id=item[1]
		game.journey={"seed":834+i,"mode":item[1],"weather":item[2],"platform":item[3],"force":item[4],"rank":2,"flow":i%5}
		game.city.quality(0 if i==3 else (1 if i==2 else 2))
		game.reset()
		var r=game.rush
		var seen={}
		var exited=false
		var boarded=false
		var stopped=false
		var shots={21:item[0]}
		if i==1: shots.merge({74:"crossing",313:"ticket_hall",365:"bridge_choice",395:"arrival"})
		if i==3: shots.merge({284:"new_platform",454:"left_platform"})
		if i==5: shots.merge({318:"pass"})
		for j in 1040:
			Driver.steer(game)
			game.held=j%80<29
			game._process(.066667)
			game.hud._process(.066667)
			seen[game.city.train.phase]=true
			if r.traffic_hold: stopped=true
			for passenger in game.city.crowd.passengers:
				if not passenger.actor.visible: continue
				if game.city.train.speed!=0 or game.city.train.openness<.999: fails+=1
				if passenger.actor.position.distance_to(passenger.path[0])<.45: continue
				if passenger.behaviour=="exiting_train":
					if boarded: fails+=1
					exited=true
				else:
					if not exited: fails+=1
					boarded=true
			for d in shots.keys():
				if r.distance>=d:
					await snap(shots[d])
					shots.erase(d)
			if j%200==0: await process_frame
			if game.mode!="run": break
		print(item[0]," ",game.mode," PF ",r.station.platform," left ",r.remaining," hits ",r.hits," events ",r.plan.events.encountered)
		if game.mode!="board" or r.hits!=0 or not seen.has("passengers_exiting") or not game.city.train.can_board() or not r.station.ticket or r.station.gates!=2: fails+=1
		if not exited or not boarded or ("signal" in item[4] and not stopped):
			print("Passenger or signal failure ",[item[0],exited,boarded,stopped])
			fails+=1
		if r.plan.events.encountered.size()!=item[4].size(): fails+=1
		for j in 35:
			game._process(.06)
			game.hud._process(.06)
		if i==3: await snap("caught_left")
	print("Conditions failures ",fails)
	quit(mini(fails,1))
