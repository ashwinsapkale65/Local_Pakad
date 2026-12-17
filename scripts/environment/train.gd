extends Node3D

const Art = preload("res://scripts/environment/art.gd")
var panels = []
signal changed(phase)
var schedule=JSON.parse_string(FileAccess.get_file_as_string("res://resources/timetable.json"))
var phase="boarding"
var timer=0.0
var wheels=[]
var lamps=[]
var faces=1
var trip_seconds=4.6
var called=false
var scheduled=false
var destinations=[]
var arrivals=0
var openness := 1.0
var speed := 0.0
var leaving := false
const BERTH = Vector3(5.92,-1.12,-464.0)

func _ready():
	for i in range(-2,4):
		var car = Art.model(self,"trains/local",Vector3(0,0,18.6*i))
		if i < 3: Art.block(car,Vector3(0,2.384,9.305),Vector3(2.452,2.381,.481),"383952")
		if i==3:
			for k in [-1,1]:
				var light=OmniLight3D.new()
				light.light_color=Color("ffde8e")
				light.omni_range=4.6
				light.position=Vector3(k*1.16,1.73,9.51)
				car.add_child(light)
				lamps.append(light)
		for j in [-6,6]:
			for k in [-1,1]:
				wheels.append(Art.model(car,"trains/hub",Vector3(-1.311,.444,j+.923*k)))
		destinations.append(Art.signboard(car,schedule.destination,Vector3(0,3.433,9.228),1.82,.335,"ffbe24"))
		for j in [-6,0,6]:
			for s in [-1,1]:
				var door = Art.model(car,"trains/door",Vector3(-1.665,2.291,j+s*1.39))
				panels.append([door,j,s])
				Art.model(car,"trains/door",Vector3(1.647,2.291,j+s*.46))
		Art.signboard(car,"II    •    C%02d"%(4-i),Vector3(-1.765,1.512,3),3.52,.45,"ffffff",-PI/2)
	reset()

func transition(next):
	phase=next
	timer=0
	changed.emit(phase)

func reset(live=false,side=1,variation=0.0):
	scheduled=live
	called=false
	faces=side
	trip_seconds=schedule.travel_seconds+variation
	leaving=false
	position=Vector3(BERTH.x*side,BERTH.y,BERTH.z)
	scale=Vector3(side,1,1)
	speed=0
	openness=0 if live else 1
	transition("approaching" if live else "boarding")
	if live: position.z-=trip_seconds*schedule.cruise*.7
	move_doors()

func can_board():
	return phase=="boarding" and not leaving and speed==0 and openness>=.999 and absf(position.z-BERTH.z)<.002 and absf(position.x-BERTH.x*faces)<.002

func move_doors():
	for item in panels:
		item[0].position.z=item[1]+item[2]*(.46+openness*.921)

func advance(dt):
	if not scheduled: return
	if not called and not leaving: return
	if leaving and phase not in ["boarding_closed","departing","departed"]:
		if phase in ["approaching","arriving","stopping"]: # Resolve an early timeout off screen.
			if not called:
				transition("departed")
				return
		else: transition("boarding_closed")
	timer+=dt
	match phase:
		"approaching","arriving","stopping":
			var gap=maxf(0,BERTH.z-position.z)
			var brake=schedule.cruise/(.6*trip_seconds)
			speed=minf(schedule.cruise,sqrt(2*gap*brake))
			position.z=minf(BERTH.z,position.z+dt*speed)
			if position.z>=BERTH.z-.007:
				position.z=BERTH.z
				speed=0
				arrivals+=1
				transition("doors_open" if not leaving else "boarding_closed")
			elif gap<7 and phase!="stopping": transition("stopping")
			elif gap<38 and phase=="approaching": transition("arriving")
		"doors_open":
			openness=minf(1,timer/schedule.doors_seconds)
			move_doors()
			if openness==1: transition("passengers_exiting")
		"passengers_exiting":
			if timer>=schedule.alighting_seconds: transition("boarding")
		"boarding_closed":
			openness=maxf(0,openness-dt/schedule.doors_seconds)
			move_doors()
			if openness==0: transition("departing")
		"departing":
			speed=minf(schedule.cruise,speed+dt*3)
			position.z+=speed*dt
			if position.z> -335: transition("departed")
		"departed": speed=0
	for lamp in lamps: lamp.light_energy=1.1 if speed>0 else .35
	if speed>0:
		for hub in wheels: hub.rotate_x(dt*speed/.43)
