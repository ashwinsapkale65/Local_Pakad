extends SceneTree
var game
var s
var snaps={}
var capture=false
var runs=0
var checkpoint="user://phase4-test.json"
var lost=false
var paused=false
var voiced=0

func _initialize():
	if "--test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	capture=DisplayServer.get_name()!="headless"
	run.call_deferred()

func snap(key):
	if not capture or key in snaps:return
	snaps[key]=true
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/screenshots/p4_"+key+".png")

func mount():
	game=load("res://scenes/levels/office_rush.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.hud.set_process(false)
	game.hud.profile.file=checkpoint
	game.hud.profile.read_only=false
	game.audio.enabled=capture
	s=game.story
	s.test_seed=834

func drive():
	runs+=1
	if not lost and s.day.id==6 and s.day.leg=="connection":
		game.rush.remaining=.01
		lost=true
	if s.day.id==2 and not paused:
		paused=true
		game.pause_game()
		var before=game.rush.distance
		game._process(.07)
		assert(game.rush.distance==before)
		game.pause_game()
		# Full reload through SaveManager, with the same resources and new runtime objects.
		var next=preload("res://scripts/managers/save.gd").new(checkpoint)
		next.read("user://unused-p4-test.cfg")
		assert(next.data.life.active.stage=="morning" and next.data.life.chapter==2)
		game.free()
		mount()
		game.hud.profile.data=next.data
		s.data=s.Days.integers(next.data.life)
		s.day=s.data.active
		s.career=preload("res://scripts/career/career.gd").new(s.data)
		s.missions=preload("res://scripts/missions/missions.gd").new(s.career)
		s.enter()
		s.input("go")
	for j in 1230:
		preload("res://tests/driver.gd").steer(game)
		game.held=j%80<29
		game._process(.066667)
		game.hud._process(.066667)
		if game.mode!="run":break
		if j==72 and s.day.festival!="": await snap(s.day.festival)
		if j==233 and s.day.id==4: await snap("monsoon")
		if j==264 and s.day.id==9 and s.day.leg=="evening":await snap("return")
		if game.rush.distance>309 and s.day.leg=="connection": await snap("ghansoli")
		if j%250==0: await process_frame
	for i in 46: game._process(.09)
	print("Ride ",s.day.id," ",s.day.leg," ",game.mode," -> ",s.day.stage," ",s.day.last.get("reason",""),"  ",game.rush.distance)
	assert(game.mode in ["won","late"] and s.day.retries<=3)
	s.input("resume")

func run():
	mount()
	for i in 5: game._process(.06)
	await snap("menu")
	game.hud.activate("life_open")
	await snap("move")
	s.input("accept")
	await snap("dashboard")
	s.input("journal")
	s.input("tab1")
	await snap("journal")
	s.input("dash")
	var total=14 if "--all" in OS.get_cmdline_user_args() else 1
	for n in range(1,total+1):
		if n<=10:
			assert(s.data.chapter==n)
			s.input("go")
		else:
			s.input("modes")
			s.input(["mode1","mode2","mode3","mode4"][n-11])
			if n==14:s.input("festDiwali")
		for step in 95:
			if game.mode=="run":
				await drive()
				continue
			if game.mode!="life": break
			for i in 4: game._process(.09)
			if game.audio.voice.current_path!="": voiced+=1
			if s.page in ["opening","office","arrival","summary","alarm","pay","promotion","missed","transfer","legend","celebrate","lunch","route","side","return","travel","work","prep","homecoming"]:
				await snap(s.page)
			assert(not game.hud.save_issue)
			if s.page=="summary": break
			var k={"opening":"opening","alarm":"alarm","side":"yes","route":"depart","missed":"retry","travel":"land","transfer":"concourse","arrival":"office","office":"work","bonus":"extra","close":"close","return":"evening","homecoming":"home","celebrate":"finish","promotion":"promoted","legend":"summary"}.get(s.page,"")
			match s.page:
				"prep":
					s.input("prep_ready")
					s.input("prep_food")
					await snap("kitchen")
					k="route"
				"route":
					if n==4: s.input("detour")
					if n==3: s.input("auto")
				"work":
					k="answer"+str(s.task.correct)
				"lunch": k="lunch" if s.day.coffee else "coffee"
				"pay":
					s.input("gear")
					k="save"
			if k=="":
				push_error("Unexpected page "+s.page)
				quit(1)
				return
			s.input(k)
		if s.page!="summary" or not s.day.complete:
			push_error("Blocked day "+str(n))
			quit(1)
			return
		print("PASS day ",n," ",s.day.kind," rides ",s.day.rides," side ",s.day.side_done," level ",s.data.level," rep ",s.data.rep," xp ",s.data.xp," savings ",s.data.bank)
		if n<=10:assert(n in s.data.done)
		if n==4: assert(s.day.umbrella)
		if n==5: assert(s.day.paid and s.data.gear and s.data.bank==10000)
		if n==7: assert(s.data.rep[0]>=18)
		if n==10:assert("Mumbai Legend" in s.data.achievements)
		s.input("nextday")
		s.input("career")
		await snap("career")
		s.input("dash")
		await process_frame
	s.leave()
	assert(not s.stage.set_node and game.mode=="menu" and game.city.train.schedule.display=="09:15")
	print("COMPLETE ",total," days, ",runs," plays, ",voiced," story voice frames, recovery ",paused)
	quit()
