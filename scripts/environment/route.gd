extends Node3D

const Obstacle=preload("res://scenes/obstacles/obstacle.tscn")
const Pickup=preload("res://scenes/powerups/pickup.tscn")
const City=preload("res://scripts/environment/city.gd")
const Rush=preload("res://scripts/gameplay/rush.gd")
var pool={}
var active={}
var cursor=0
var arrows=[]
func _ready():
	var mesh=PlaneMesh.new()
	mesh.size=Vector2(1.05,1.32)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://assets/materials/route.gdshader")
	mesh.material=mat
	for j in 10:
		var arrow=MeshInstance3D.new()
		arrow.mesh=mesh
		arrow.hide()
		add_child(arrow)
		arrows.append(arrow)

func guide(r):
	var enabled=r.powers.on("smart")
	for j in arrows.size():
		var arrow=arrows[j]
		arrow.visible=enabled
		if not enabled: continue
		var d=ceilf(r.distance/2)*2+2+j*2
		var lane=r.station.navigation_lane(d)
		if lane==9:
			lane=r.station.side
			for row in r.rows:
				if d<=row[0]+2:
					lane=row[4]
					break
		arrow.position=Vector3(lane*Rush.LANE,City.height(d)+.054,-d)
		arrow.rotation.x=atan(City.height(d+.5)-City.height(d-.5))

func clear():
	for id in active.keys(): recycle(id)
	cursor=0

func recycle(i):
	var obj=active[i]
	obj.hide()
	pool[obj.key].append(obj)
	active.erase(i)

func update(rush,dt):
	guide(rush)
	while cursor<rush.objects.size() and rush.objects[cursor].base<rush.distance+54:
		var item=rush.objects[cursor]
		if not pool.has(item.kind): pool[item.kind]=[]
		var obj
		if pool[item.kind].is_empty():
			obj=(Obstacle if item.solid else Pickup).instantiate()
			add_child(obj)
			obj.setup(item.kind)
		else: obj=pool[item.kind].pop_back()
		obj.base_y=City.height(item.base)
		obj.position=Vector3(item.lane*Rush.LANE,obj.base_y,-item.d)
		active[cursor]=obj
		cursor+=1
	for i in active.keys():
		var item=rush.objects[i]
		if item.d<rush.distance-1.73 or (item.used and not item.solid):
			recycle(i)
		else:
			active[i].visible=rush.ride==0 or item.d>rush.ride_start+26.5
			active[i].update_art(item,rush.elapsed,dt)
