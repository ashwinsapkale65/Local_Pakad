extends Node3D

const City=preload("res://scenes/environments/city.tscn")
const A=preload("res://scripts/environment/art.gd")
const Chase=preload("res://scripts/player/chase.gd")
const Rush=preload("res://scripts/gameplay/rush.gd")
const Route=preload("res://scripts/environment/route.gd")
var city
var hero
var cam
var route
var ride
var rush
var mode="menu"
var preview=0
var held=false
var clock=0.0
var age=0.0
var touches={}
var characters=["arjun","meera","sahil","dev"]
var paused_from=""
var start_cam:Transform3D
var start_x:float
var passed=false
var marker
var journey={}
var seed_override=0
var mode_id=0
var selection=1
var completed=0
var history=[]
var forced_flow=-1
var forced_weather=-1

var board_sign
var menu_set
var contact:MeshInstance3D
var hud
var audio
var story
var dialogue_director
var home
const Overlay=preload("res://scenes/ui/overlay.tscn")
const Sound=preload("res://scripts/managers/sound.gd")

func _ready():
	city=City.instantiate()
	add_child(city)
	cam=Chase.new()
	add_child(cam)
	route=Route.new()
	add_child(route)
	ride=A.model(self,"vehicles/auto",Vector3.ZERO,PI)
	marker=A.group(self,Vector3(2.28,.04,-464))
	A.block(marker,Vector3.ZERO,Vector3(1.978,.048,1.994),"12b99b",false)
	for i in [-1,1]:
		var arrow=A.block(marker,Vector3(.21,.042,.301*i),Vector3(.226,.027,.934),"ffffff",false)
		arrow.rotation.y=-.77*i
	A.block(marker,Vector3(0,2.881,0),Vector3(2.22,.604,.142),"068770")
	board_sign=A.signboard(marker,"2    BOARD   ›",Vector3(0,2.883,.077),2.07,.636)
	contact=MeshInstance3D.new()
	var footprint=PlaneMesh.new()
	footprint.size=Vector2(1.41,1.01)
	var shade=ShaderMaterial.new()
	shade.shader=preload("res://assets/materials/contact.gdshader")
	footprint.material=shade
	contact.mesh=footprint
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)
	menu_set=A.group(self)
	A.model(menu_set,"vehicles/auto",Vector3(-2.067,0,-4.64),.31)
	A.model(menu_set,"props/cart",Vector3(2.395,0,-6.091),-.134)
	audio=Sound.new()
	add_child(audio)
	city.traffic.horn.connect(func(origin): audio.spatial("horn",origin))
	city.train.changed.connect(train_signal)
	var overlay=Overlay.instantiate()
	add_child(overlay)
	hud=overlay.get_node("HUD")
	hud.setup(self,audio)
	dialogue_director=preload("res://scripts/audio/director.gd").new(self,audio.voice)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="): seed_override=int(arg.substr(7))
	story=preload("res://scripts/story/story.gd").new()
	add_child(story)
	story.setup(self)
	choose(0)
	reset("menu")

func train_signal(phase):
	if not rush or mode=="menu": return
	if phase in ["arriving","departing"]:
		audio.spatial("train",Vector3(city.train.position.x,1.7,-rush.distance-6))
	if phase in ["doors_open","boarding_closed"]: audio.play_effect("station")
	if phase=="stopping": audio.play_effect("brake")
	dialogue_director.train(phase)

func start_journey():
	if hud.test_mode or not hud.profile.data.intros or not audio.enabled:
		reset()
		return
	if not home:
		home=preload("res://scripts/environment/home.gd").new()
		add_child(home)
	mode="intro"
	hud.begin(false)
	home.show()
	city.hide()
	menu_set.hide()
	route.hide()
	ride.hide()
	marker.hide()
	contact.hide()
	hero.show()
	cam.position=Vector3(0,1.39,4.15)
	cam.rotation=Vector3(-.037,0,0)
	cam.fov=69
	dialogue_director.enter("home")

func preview_weather():
	var kind=4 if mode_id==2 else maxi(0,forced_weather)
	city.weather.apply(city,kind)
	city.crowd.reset(2 if mode_id==1 else (1 if forced_flow<0 else forced_flow),city.level,1 if kind in [3,4] else 0)

func choose(step):
	preview=posmod(preview+step,characters.size())
	if hero: hero.queue_free()
	hero=A.walker(self,Vector3.ZERO,.32,characters[preview])
	hero.enable_player()

func reset(next="run"):
	mode=next
	if home: home.hide()
	city.show()
	dialogue_director.enter(next)
	menu_set.visible=mode=="menu"
	hud.begin(mode=="run")
	age=0
	held=false
	touches.clear()
	city.train.reset(next=="run")
	city.crowd.reset()
	city.traffic.reset()
	var config={"classic":true}
	if mode=="run":
		config={"seed":seed_override if seed_override!=0 else randi(),"mode":mode_id}
		config.rank=Rush.Director.rank(selection,mode_id,completed,history)
		config.flow=forced_flow
		config.weather=forced_weather
		if hud.test_mode and mode_id==0 and seed_override==0 and journey.is_empty(): config={"classic":true}
		config.merge(journey,true)
	rush=Rush.new(config)
	rush.live_route=mode=="run"
	rush.event_triggered.connect(commute_event)
	city.redeploy(rush.plan)
	city.weather.apply(city,rush.plan.weather)
	city.traffic.reset(rush.plan.seed_value+41)
	city.traffic.busy=rush.plan.flow==2
	city.crowd.mode=rush.plan.flow
	city.crowd.density=Rush.Director.density(rush.plan.flow,rush.plan.rank)
	city.crowd.surge=false
	platform(rush.station.platform)
	if mode=="menu": preview_weather()
	rush.finish.connect(finish)
	rush.bumped.connect(bump)
	rush.collected.connect(pickup)
	rush.landmark.connect(landmark)
	route.clear()
	route.visible=mode=="run"
	hero.show()
	hero.position=Vector3.ZERO
	hero.shift=0
	contact.position=Vector3(0,.024,0)
	contact.show()
	hero.rotation.y=PI if mode=="run" else .27
	hero.play("run" if mode=="run" else "idle")
	hero.pose(.18)
	city.advance(0,0)
	ride.hide()
	marker.hide()
	if mode=="run":
		cam.follow(0,0,0,0,0,false,0,true)
		route.update(rush,0)

func platform(pf):
	rush.station.set_platform(pf)
	var side=rush.station.side
	city.show_platform(pf)
	city.train.reset(mode=="run",side,rush.plan.variation)
	city.crowd.reset(city.crowd.mode,city.crowd.quality,city.crowd.rain,side)
	marker.position.x=side*2.28
	for n in marker.get_children():
		if n is MeshInstance3D and n.position.y<.06 and n.position.z!=0: n.rotation.y=-signf(n.position.z)*.77*side
	board_sign.text="2   BOARD   ›" if side>0 else "‹   BOARD   1"
	cam.bias=side

func commute_event(event):
	dialogue_director.event(event.id)
	match event.id:
		"platform": platform(rush.station.platform)
		"signal": city.traffic.delay=event.impact+1.18
		"surge":
			city.crowd.surge=true
			city.crowd.last=-999
		"delay": city.train.trip_seconds+=.61
	hud.speech=event.mr if hud.language==0 else event.en
	if event.id=="platform":
		hud.speech+="  PF %d"%rush.station.platform
	hud.duration=event.duration
	hud.toast=""
	audio.play_effect(event.sound if audio.cues.has(event.sound) else "station")

func bump(kind):
	audio.voice.request("hit")
	audio.play_effect("trip")
	hud.say("bump" if kind in ["pedestrian","queue","vendor"] else "trip",1.44)
	hud.tint=.28

func pickup(_i,kind):
	if story.live and kind=="umbrella": story.day.umbrella=true
	dialogue_director.collect(kind)
	audio.play_effect(kind)
	hud.collect(kind)

func landmark(key):
	if not rush.plan.events.active.is_empty() and key!=393: return
	match key:
		310:
			hud.say("station")
			audio.play_effect("indicator")
			audio.play_effect("station")
		340: hud.say("bridge")
		393:
			hud.say("train")
			audio.play_effect("train")
		446: hud.say("board",1.54)

func finish(won):
	passed=won
	if story.live: story.resolve(won)
	elif won: story.quick_result()
	hud.finish(won)
	dialogue_director.enter("result")
	audio.play_effect("won" if won else "late")
	audio.play_effect("final" if won else "miss")
	mode="board" if won else "late"
	start_cam=cam.global_transform
	start_x=rush.x
	age=0
	held=false
	ride.hide()
	hero.show()
	marker.hide()
	contact.hide()
	if not won: city.train.leaving=true

func pause_game():
	if mode=="paused":
		mode=paused_from
	elif mode=="run":
		paused_from=mode
		mode="paused"
		held=false
		touches.clear()
		hud.target=""
		hud.pressed_id=-5

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if mode=="run": pause_game()

func _unhandled_input(event):
	if mode=="life":
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE: story.leave()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE, KEY_P: pause_game()
			KEY_ENTER,KEY_R:
				if mode in ["late","won"] and story.live: story.resume()
				elif mode in ["menu","late","won"]: start_journey()
				elif mode=="intro": reset()
			KEY_LEFT,KEY_A: command("left")
			KEY_RIGHT,KEY_D: command("right")
			KEY_UP,KEY_W,KEY_SPACE: command("jump")
			KEY_DOWN,KEY_S: command("slide")
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT):
		var id=event.index if event is InputEventScreenTouch else -1
		if event.pressed: touches[id]=event.position
		else: swipe(id,event.position,true)
	if event is InputEventScreenDrag: swipe(event.index,event.position,false)
	if event is InputEventMouseMotion and touches.has(-1): swipe(-1,event.position,false)

func swipe(id,p,released):
	if not touches.has(id): return
	var vec=p-touches[id]
	if vec.length()>36:
		if absf(vec.x)>absf(vec.y): command("right" if vec.x>0 else "left")
		else: command("slide" if vec.y>0 else "jump")
		touches.erase(id)
	if released: touches.erase(id)

func command(cmd):
	if mode=="run":
		if cmd=="jump" and rush.y==0 and rush.slide==0: audio.play_effect("jump")
		rush.action(cmd)

func _process(dt):
	if mode=="life":
		story.tick(dt)
		return
	var intro=mode=="intro"
	dialogue_director.tick(dt)
	if intro:
		if mode=="intro":
			home.pose(hero,dt,dialogue_director.home_time)
			audio.mix(0,false,"intro",dt)
		return
	audio.mix(rush.distance,city.weather.intensity>0 and city.weather.exposed(rush.distance),mode,dt)
	if mode=="paused": return
	clock+=dt
	age+=dt
	if mode=="menu":
		city.advance(0,dt)
		var idle_time=fmod(age,11)
		hero.play("watch" if idle_time>4 and idle_time<5.85 else ("phone" if idle_time>8 and idle_time<10 else "idle"))
		hero.rotation.y=.236+.19*sin(clock*1.19)
		hero.pose(dt)
		cam.position=Vector3(0 if cam.reduced else .093*sin(clock),1.32,4.01)
		cam.rotation=Vector3(-.035,0,0)
		cam.fov=68
	elif mode=="run":
		rush.stop_at=city.traffic.crossing-6.0 if not city.traffic.safe and city.traffic.crossing-rush.distance>5.1 else INF
		rush.tick(dt,held or Input.is_key_pressed(KEY_SHIFT),city.train.can_board())
		if mode=="run": running(dt)
	else: ending(dt)

func running(dt):
	var d=rush.distance
	if city.crowd.surge and rush.plan.events.active.is_empty():
		city.crowd.surge=false
		city.crowd.last=-999
	var floor_y=city.height(d)
	var grade=(city.height(d+3)-city.height(d-3))/6.0
	var motion_dt=dt*(.55 if rush.focus>0 else 1.0)
	var is_ride=rush.ride>0
	city.runner_x=rush.x
	city.advance(d,motion_dt)
	route.update(rush,motion_dt)
	hero.position=Vector3(rush.x,floor_y+rush.y,-d)
	contact.position=Vector3(rush.x,floor_y+.024,-d)
	contact.visible=grade==0
	contact.scale=Vector3.ONE*(1.0-.147*rush.y if not is_ride else 2.167)
	hero.visible=not is_ride
	ride.visible=is_ride
	if is_ride:
		ride.position=Vector3(rush.x,.023*sin(clock*33),-d)
		ride.scale=Vector3.ONE*clampf(minf(rush.powers.duration.ride-rush.ride,rush.ride)*10,.12,1)
	marker.visible=d>427
	hero.shift=clampf(rush.motor.side_velocity/15,-1,1)
	cam.pace=rush.motor.speed
	hero.rotation.y=lerp_angle(hero.rotation.y,PI-hero.shift*.4,1-exp(-13*dt))
	hero.play(rush.state)
	if not is_ride: audio.steps(motion_dt,rush.state)
	hero.pose(motion_dt)
	cam.follow(rush.x,d,floor_y,rush.y,grade,is_ride or rush.state=="sprint",dt)
	if d>371 and d<393 and not cam.reduced:
		var reveal=sin((d-371)*PI/22)
		cam.position.x-=rush.station.side*reveal*.83
		cam.rotation.y-=rush.station.side*reveal*.123
		cam.fov+=reveal*.42

func ending(dt):
	city.advance(rush.distance,dt)
	var destination=hero.position
	if passed:
		var side=rush.station.side
		hero.position=Vector3(lerpf(start_x,side*5.318,smoothstep(0,1.22,age)),0,-464)
		hero.rotation.y=lerp_angle(side*PI/2,-1.37*side,smoothstep(.9,1.57,age))
		destination=Vector3(4.61*side,1.047,-464)
		hero.play("board" if age<1.17 else "victory")
		if age>2.75:
			mode="won"
			city.train.leaving=true
		hero.position.z=city.train.position.z
		if city.train.speed>0: hero.play("idle")
	else:
		hero.play("late")
		hero.rotation.y=lerp_angle(PI,.24,smoothstep(0,.745,age))
		destination.y+=.945
	hero.pose(dt)
	var goal=start_cam
	goal.origin=destination+(Vector3(-4.96*rush.station.side,1.14,1.24) if passed else Vector3(0,.65,3.66))
	goal=goal.looking_at(destination)
	cam.global_transform=start_cam.interpolate_with(goal,smoothstep(0,1.2,age))
