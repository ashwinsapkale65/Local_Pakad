extends Node3D
const Art=preload("res://scripts/environment/art.gd")
var game
var set_node:Node3D
var actors:Array=[]
var current:String=""
var age:=0.0
var focus:=0.0
var anim:=AnimationPlayer.new()

func setup(owner_game):
	game=owner_game
	add_child(anim)
	var clip=Animation.new()
	clip.length=3.2
	var i=clip.add_track(Animation.TYPE_VALUE)
	clip.track_set_path(i,NodePath(".:focus"))
	clip.track_insert_key(i,0,0.0)
	clip.track_insert_key(i,3.2,1.0)
	var lib=AnimationLibrary.new()
	lib.add_animation("move",clip)
	anim.add_animation_library("",lib)

func clear():
	anim.stop()
	current=""
	actors.clear()
	if is_instance_valid(set_node):
		set_node.free()
		set_node=null

func room(key:String,guest:String,night:bool=false):
	clear()
	age=0
	current=key
	focus=0
	set_node=Art.group(self)
	var office=key.begins_with("office")
	var model=load("res://assets/environments/"+key+".glb").instantiate()
	set_node.add_child(model)
	var sun=DirectionalLight3D.new()
	set_node.add_child(sun)
	sun.light_energy=.84 if night else 1.06
	sun.light_color=Color("ffc09e" if night else ("fff8ee" if office else "ffedd2"))
	sun.rotation_degrees=Vector3(-42,28,0)
	sun.shadow_enabled=game.city.level>0
	sun.directional_shadow_max_distance=12
	var light=OmniLight3D.new()
	set_node.add_child(light)
	light.position=Vector3(-1.33,2.6,.97)
	light.light_color=Color("ffb655" if night else "fff5da")
	light.light_energy=1.35 if night else .48
	light.omni_range=5
	if office: Art.signboard(set_node,"DABBA  •  DESIGN",Vector3(0,2.952,-1.576),3.22,.381,"fff4c5")
	var person=Art.walker(set_node,Vector3(.52,0,-.13),-.51,guest)
	person.scale=Vector3.ONE*.96
	actors.append(person)
	game.hero.show()
	game.hero.position=Vector3(-.47,0,.18)
	game.hero.rotation.y=.46
	game.hero.play("idle")
	game.hero.shift=0
	game.cam.rotation=Vector3(-.012,0,0)
	game.cam.fov=61
	anim.play("move")
	tick(0)

func tick(dt:float):
	age+=dt
	var zoom=0.0 if game.cam.reduced else smoothstep(0,1,focus)
	game.cam.position=Vector3(.125*(1-zoom),1.014,4.61-.45*zoom)
	game.hero.pose(dt)
	for person in actors:
		person.play("watch" if fmod(age,8)>6.6 else "idle")
		person.pose(dt)
