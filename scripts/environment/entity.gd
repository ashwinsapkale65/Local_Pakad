extends Node3D

const Art=preload("res://scripts/environment/art.gd")
var actors=[]
var key: String
var model
var base_y: float

func setup(kind):
	key=kind
	match kind:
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
		actor.pose(dt)
