extends SceneTree
func _initialize():
	var days=preload("res://scripts/story/schedule.gd")
	var d=days.defaults()
	d.active=days.new_day(1,"Story",9,"")
	var c=preload("res://scripts/career/career.gd").new(d)
	assert(c.cash.payroll(c.grade()[3]))
	assert(not c.cash.payroll(25000))
	assert(c.cash.put_aside(5000))
	assert(not c.cash.put_aside(5000))
	assert(d.wallet==17550 and d.bank==10000)
	assert(not c.cash.post("test",-20000))
	d.active.last={"hits":0}
	d.active.on_time=true
	c.ride(d.active)
	c.arrive(d.active)
	c.assignment()
	for i in 2: c.end_day(d.active,200)
	assert(d.xp==100 and d.level==1 and d.rep==[3,2,0,3] and d.people.mira==1)
	assert(d.wallet==17730)
	print("PASS salary, transfer, duplicate guards, career and relationships")
	quit()
