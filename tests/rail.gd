extends SceneTree
var failures=0
func check(ok):
	if not ok: failures+=1
func _initialize():
	call_deferred("test")
func test():
	var train=load("res://scenes/trains/local.tscn").instantiate()
	root.add_child(train)
	for side in [-1,1]:
		train.reset(true,side)
		var states=[]
		train.called=true
		for j in 540:
			train.advance(.025)
			if j==355: train.leaving=true
			if not states.has(train.phase): states.append(train.phase)
			if train.can_board(): check(train.phase=="boarding" and train.speed==0 and train.openness==1)
			if train.speed>0: check(train.openness==0 and not train.can_board())
		check(states==["approaching","arriving","stopping","doors_open","passengers_exiting","boarding","boarding_closed","departing"])
		for j in 400: train.advance(.026)
		check(train.phase=="departed")
	var r=load("res://scripts/gameplay/rush.gd").new()
	r.live_route=true
	r.objects.clear()
	r.distance=318
	r.station.forgotten=true
	r.station.set_platform(1)
	r.tick(.5,false,false)
	check(not r.station.ticket and r.distance==318)
	r.action("left")
	r.tick(1.46,false,false)
	check(r.station.ticket)
	r.action("right")
	r.action("right")
	r.tick(4,false,false)
	check(r.station.mistakes==1 and r.distance<340)
	print("Rail failures ",failures)
	quit(mini(failures,1))
