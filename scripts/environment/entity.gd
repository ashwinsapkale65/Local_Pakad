extends Node3D

const Art=preload("res://scripts/environment/art.gd")
var actors=[]
var key: String
var model
var base_y: float

func setup(kind):
	key=kind
	match kind:
		"group":
			for s in [-1,1]:
				var n=Art.walker(self,Vector3(s*.39,0,0),0,"dev" if s>0 else "sahil")
				n.scale=Vector3.ONE*.875
				n.play("walk")
				actors.append(n)
		"smart":
			model=Art.model(self,"props/focus",Vector3.ZERO)
			Art.signboard(model,"GO",Vector3(0,.38,.06),.71,.41,"30ffbc")
		"umbrella":
			model=Art.model(self,"props/umbrella",Vector3(-.13,-.89,0),0,.51)
		"ride":
			model=Art.model(self,"vehicles/auto",Vector3(0,-.301,0),.62,.385)
		"auto":
			model=Art.model(self,"vehicles/auto",Vector3.ZERO,.029)
		"pedestrian","queue":
			for i in (3 if kind=="queue" else 1):
				var person=Art.walker(self,Vector3(0,0,.89-i*.89 if kind=="queue" else 0),.34 if kind=="queue" else 0.0,["meera","dev","sahil"][i])
				person.scale=Vector3.ONE*.918
				if kind=="pedestrian": person.play("walk")
				actors.append(person)
		"vendor":
			model=Art.model(self,"props/chai_stall",Vector3.ZERO)
			Art.signboard(model,"चहा  •  CHAI",Vector3(0,.702,.481),1.701,.478)
			actors.append(Art.walker(self,Vector3(0,0,-.63),0,"dev"))
		_:
			model=Art.model(self,"props/"+kind,Vector3.ZERO)

func update_art(item,clock,dt):
	position.z=-item.d
	if not item.solid:
		rotation.y=sin(clock*3+item.d*.27)*.73 if key=="coin" else clock*2
		position.y=base_y+.951+sin(clock*4+item.d)*.122
	for actor in actors:
		if key in ["group","pedestrian"]:
			var facing=PI if cos(clock*1.42+item.base)>0 else 0.0
			actor.rotation.y=lerp_angle(actor.rotation.y,facing,1-exp(-8*dt))
			actor.play("walk" if absf(cos(clock*1.42+item.base))>.23 else "idle")
		actor.pose(dt)
