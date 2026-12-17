extends SceneTree
func _initialize():
	var d=preload("res://scripts/story/schedule.gd").defaults()
	var c=preload("res://scripts/career/career.gd").new(d)
	var m=preload("res://scripts/missions/missions.gd").new(c)
	m.rollover(11)
	assert(d.daily.size()==3 and d.weekly.size()==2)
	var first=d.daily[0]
	m.event(first.type,20)
	assert(m.claim(first.id))
	m.rollover(10)
	assert(not m.claim(first.id) and d.daily[0].claimed)
	var wk=d.weekly[0].id
	m.rollover(12)
	assert(d.daily[0].id!=first.id and d.weekly[0].id==wk)
	m.rollover(25)
	assert(d.weekly[0].id!=wk)
	d.active={"help":true,"side_done":false,"lunch":true,"shared":true,"id":1,"xp":0,"earned":0,"spent":0,"rep":[0,0,0,0]}
	m.side(d.active)
	m.side(d.active)
	assert(d.people.nila==2 and d.rep[2]==2)
	print("PASS weekly Monday rollover, offline daily, rollback, claim, side")
	quit()
