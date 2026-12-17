extends SceneTree
func _initialize():
	var c=load("res://resources/chapters/01.tres")
	var timetable=load("res://scripts/story/schedule.gd")
	var data=timetable.defaults()
	var day=timetable.new_day(1,"Story",22,"")
	assert(c.number==1 and c.prerequisite==0 and c.next==2 and data.day==1)
	assert(day.stage=="opening" and timetable.timetable("morning",false,false)[1]=="THANE")
	print("Chapter resource and morning route OK")
	quit()
