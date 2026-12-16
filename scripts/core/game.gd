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
var menu_set
var contact:MeshInstance3D
var hud
var audio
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
	A.signboard(marker,"2    BOARD   ›",Vector3(0,2.883,.077),2.07,.636)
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
	var overlay=Overlay.instantiate()
	add_child(overlay)
	hud=overlay.get_node("HUD")
	hud.setup(self,audio)
	choose(0)
	reset("menu")

func choose(step):
	preview=posmod(preview+step,characters.size())
	if hero: hero.queue_free()
	hero=A.walker(self,Vector3.ZERO,.32,characters[preview])

func reset(next="run"):
	mode=next
	menu_set.visible=mode=="menu"
	hud.begin(mode=="run")
	age=0
	held=false
	touches.clear()
	city.train.reset()
	rush=Rush.new()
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

func bump(kind):
	audio.play_effect("trip")
	hud.say("bump" if kind in ["pedestrian","queue","vendor"] else "trip",1.44)
	hud.tint=.28

func pickup(_i,kind):
	audio.play_effect(kind)
	hud.collect(kind)

func landmark(key):
	match key:
		310:
			hud.say("station")
			audio.play_effect("station")
		340: hud.say("bridge")
		393:
			hud.say("train")
			audio.play_effect("train")
		446: hud.say("board",1.54)

func finish(won):
	passed=won
	hud.finish(won)
	audio.play_effect("won" if won else "late")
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

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if mode=="run": pause_game()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE, KEY_P: pause_game()
			KEY_ENTER,KEY_R:
				if mode in ["menu","late","won"]: reset()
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
	if vec.length()>46:
		if absf(vec.x)>absf(vec.y): command("right" if vec.x>0 else "left")
		else: command("slide" if vec.y>0 else "jump")
		touches.erase(id)
	if released: touches.erase(id)

func command(cmd):
	if mode=="run":
		if cmd=="jump" and rush.y==0 and rush.slide==0: audio.play_effect("jump")
		rush.action(cmd)

func _process(dt):
	if mode=="paused": return
	clock+=dt
	age+=dt
	if mode=="menu":
		city.advance(0,dt)
		hero.rotation.y=.236+.19*sin(clock*1.19)
		hero.pose(dt)
		cam.position=Vector3(.093*sin(clock),1.32,4.01)
		cam.rotation=Vector3(-.035,0,0)
		cam.fov=68
	elif mode=="run":
		rush.tick(dt,held or Input.is_key_pressed(KEY_SHIFT),city.train.can_board())
		if mode=="run": running(dt)
	else: ending(dt)

func running(dt):
	var d=rush.distance
	var floor_y=city.height(d)
	var grade=(city.height(d+3)-city.height(d-3))/6.0
	var motion_dt=dt*(.55 if rush.focus>0 else 1.0)
	var is_ride=rush.ride>0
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
		ride.scale=Vector3.ONE*clampf(minf(1.187-rush.ride,rush.ride)*10,.12,1)
	marker.visible=d>427
	hero.shift=clampf(rush.lane*Rush.LANE-rush.x,-1,1)
	hero.rotation.y=lerp_angle(hero.rotation.y,PI-hero.shift*.4,1-exp(-13*dt))
	hero.play(rush.state)
	if not is_ride: audio.steps(motion_dt,rush.state)
	hero.pose(motion_dt)
	cam.follow(rush.x,d,floor_y,rush.y,grade,is_ride or rush.state=="sprint",dt)

func ending(dt):
	city.advance(rush.distance,dt)
	var destination=hero.position
	if passed:
		hero.position=Vector3(lerpf(start_x,5.318,smoothstep(0,1.22,age)),0,-464)
		hero.rotation.y=lerp_angle(PI/2,-1.37,smoothstep(.9,1.57,age))
		destination=Vector3(4.61,1.047,-464)
		hero.play("walk" if age<1.17 else "victory")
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
	goal.origin=destination+(Vector3(-4.96,1.14,1.24) if passed else Vector3(0,.65,3.66))
	goal=goal.looking_at(destination)
	cam.global_transform=start_cam.interpolate_with(goal,smoothstep(0,1.2,age))
