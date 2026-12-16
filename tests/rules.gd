extends SceneTree

const Rush=preload("res://scripts/gameplay/rush.gd")
var failures=0

func check(ok,what):
	if not ok:
		push_error(what)
		failures+=1

func _initialize():
	var sim=Rush.new()
	sim.action("left")
	sim.tick(.25,false,true)
	check(sim.x==-Rush.LANE,"left")
	sim.action("jump")
	sim.tick(.38,false,true)
	check(sim.y>1.3,"jump")
	sim.tick(.65,false,true)
	check(sim.y==0,"land")
	sim.tick(1.0,false,true)
	check(sim.hits==1 and sim.lane==0,"recover to clear lane")
	for kind in ["puddle","bags","barricade","pothole","bench","banner"]:
		var r=Rush.new()
		r.objects.clear()
		r.add(kind,3.1,0,-1)
		r.action("slide" if kind=="banner" else "jump")
		r.tick(.71,false,true)
		check(r.hits==0,"clear "+kind)
	var stamina_run=Rush.new()
	stamina_run.objects.clear()
	stamina_run.tick(4.3,true,true)
	check(stamina_run.tired and not stamina_run.sprint,"exhaustion")
	stamina_run.tick(3,false,true)
	check(not stamina_run.tired and stamina_run.stamina>25,"recharge")
	var gate=Rush.new()
	gate.objects.clear()
	gate.distance=463.5
	gate.tick(1,false,true)
	check(gate.distance==464 and gate.phase=="run","other lane must wait")
	gate.action("right")
	gate.tick(.3,false,true)
	check(gate.phase=="board","right lane boards")
	var keys=[]
	sim=Rush.new()
	sim.collected.connect(func(_i,k): if k!="coin": keys.append(k))
	for i in 4800:
		for row in Rush.ROWS:
			if sim.distance>row[0]+4: continue
			sim.action("left" if sim.lane>row[4] else ("right" if sim.lane<row[4] else ""))
			break
		if sim.distance>448: sim.action("right")
		sim.tick(1.0/60,i%360<100,false)
		if sim.distance==464: break
	print("Clean run ",sim.distance," hits ",sim.hits," coins ",sim.coins," time ",sim.remaining," specials ",keys)
	check(sim.phase=="run" and sim.distance==464 and sim.hits==0,"stationary train guard")
	check(sim.coins>=50 and sim.score>=7000,"score")
	for kind in Rush.POWERS: check(kind in keys,"collect "+kind)
	sim.tick(.1,false,true)
	check(sim.phase=="board","board")
	sim=Rush.new()
	sim.tick(70,false,true)
	check(sim.phase=="late","deadline")
	print("Rules failures ",failures)
	quit(failures)
