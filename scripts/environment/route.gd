extends Node3D

const Obstacle=preload("res://scenes/obstacles/obstacle.tscn")
const Pickup=preload("res://scenes/powerups/pickup.tscn")
const City=preload("res://scripts/environment/city.gd")
const Rush=preload("res://scripts/gameplay/rush.gd")
var pool={}
var active={}
var cursor=0

func clear():
	for id in active.keys(): recycle(id)
	cursor=0

func recycle(i):
	var obj=active[i]
	obj.hide()
	pool[obj.key].append(obj)
	active.erase(i)

func update(rush,dt):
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
