extends SceneTree
var failures=0
func check(value):
	if not value: failures+=1
func _initialize():
	call_deferred("test")
func test():
	var city=load("res://scenes/environments/city.tscn").instantiate()
	root.add_child(city)
	var c=city.crowd
	var t=city.traffic
	c.reset(4,0)
	c.update(316,.04,0,"")
	var light=c.nearby.size()
	c.reset(2,2)
	c.update(316,.04,0,"")
	check(c.nearby.size()>light)
	check(c.nearby.any(func(n):return n.state=="queuing"))
	var walker=c.all[0]
	var p=walker.actor.position
	for j in 55: c.update(0,.04,0,"")
	check(p.distance_to(walker.actor.position)>.35)
	for i in 12:
		t.reset(i)
		var saw_stop=false
		for frame in 320:
			var d=30+frame*.24
			t.update(d,.02)
			if d>82 and d<93: check(t.safe)
			for lane in t.lanes:
				var end=100.0
				for v in lane:
					if v.speed<.01: saw_stop=true
					check(v.position+v.length_m*.5<end)
					end=v.position-v.length_m*.5
		check(saw_stop)
	print("Flow failures ",failures)
	quit(mini(1,failures))
