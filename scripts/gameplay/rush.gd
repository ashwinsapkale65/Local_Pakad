extends RefCounted

# Deterministic, presentation-independent simulation. The track runs along -Z.
signal collected(index, kind)
signal bumped(kind)
signal landmark(key)
signal event_triggered(event)
signal finish(won)
const END=464.0
const LANE=2.28
const SPEED=7.54
const POWERS=["chai","pav","ride","focus","time"]
const Director=preload("res://scripts/managers/difficulty.gd")
var powers=preload("res://resources/powers.tres").duplicate(true)
var stats=preload("res://scripts/gameplay/score.gd").new()
var first_item=0
var journey_time=0.0
# Horizontal half extent, depth, bottom, top in metres.
const BOUNDS={
	"group":[.73,.42,0,1.87],"auto":[.78,1.22,0,1.81],"pedestrian":[.318,.25,0,1.87],
	"barricade":[.91,.28,0,.9],"pothole":[.782,.516,0,.07],
	"cart":[1,.698,0,2.34],"vendor":[1,.74,0,2.34],
	"bags":[.52,.27,0,.7],"queue":[.34,1.2,0,1.93],
	"bench":[.9,.255,0,1.031],"puddle":[.891,.575,0,.05],
	"banner":[1.04,.23,1.21,2.58]
}
# distance, left/centre/right, coin route, optional special
const ROWS=[
	[12,"auto","","",0,""], [32,"","barricade","",1,"chai"],
	[53,"pedestrian","","bags",0,""],[74,"","pothole","cart",-1,""],
	[94,"","","auto",0,"pav"],[114,"vendor","banner","",1,""],
	[134,"","puddle","bags",-1,"ride"],[154,"cart","","",0,""],
	[176,"","auto","barricade",-1,""],[195,"pothole","pedestrian","",1,"focus"],
	[214,"","banner","auto",-1,""],[232,"bags","","vendor",0,""],
	[250,"bench","puddle","",1,"time"],[267,"","auto","cart",-1,""],
	[285,"barricade","","pedestrian",0,""],[302,"","banner","pothole",-1,""],
	[332,"queue","","queue",0,""],[362,"","bags","",1,"chai"],
	[377,"pedestrian","","",-0,""],[408,"","bench","",-1,""],
	[426,"queue","","bags",0,""],[443,"","pedestrian","",1,""]
]
var station=preload("res://scripts/managers/station.gd").new()
var live_route=false
var stop_at=INF
var traffic_hold=false
var hold=false
var motor=preload("res://scripts/player/controller.gd").new()
var plan
var wet=false
var rows=ROWS
var objects=[]
var distance:=0.0
var lane:=0
var x:=0.0
var y:=0.0
var vy:=0.0
var remaining:=60.0
var stamina:=100.0
var coins:=0
var score:=0
var hits:=0
var slide:=0.0
var land:=0.0
var stumble:=0.0
var sprint:=false
var tired:=false
var boost:=0.0
var focus:=0.0
var ride:=0.0
var elapsed:=0.0
var ride_start:=0.0
var phase:="run"
var state:="run"

func _init(options={}):
	plan=preload("res://scripts/managers/segments.gd").new()
	plan.generate(options if not options.is_empty() else {"classic":true},ROWS)
	rows=plan.rows
	remaining=plan.limit
	station.set_platform(plan.platform)
	wet=plan.weather in [3,4]
	plan.events.fired.connect(on_event)
	var last=0.0
	for row in rows:
		var d=float(row[0])
		var safe=row[4]
		assert(row[safe+2]=="" and d-last>=12)
		for n in [-1,0,1]:
			var kind=row[n+2]
			if kind!="": add(kind,d,n,safe)
		for j in range(3):
			add("coin",d-5+2.5*j,safe,safe)
		if row[5]!="": add(row[5],d+3,safe,safe)
		last=d
	var exit_side=-station.side if plan.events.has("platform") else station.side
	for i in 5: add("coin",449+i*3,exit_side,exit_side)
	objects.sort_custom(func(a,b): return a.d<b.d)

func on_event(e):
	match e.id:
		"delay": remaining+=e.impact
		"platform": station.set_platform(3-station.platform)
		"pass": station.forgotten=true
	event_triggered.emit(e)

func add(kind,d,n,safe):
	objects.append({"kind":kind,"d":float(d),"base":float(d),"lane":n,"safe":safe,"used":false,"solid":BOUNDS.has(kind)})

func action(key):
	if phase=="run":
		if live_route and station.restricted(distance) and key in ["left","right"]: return
		motor.input(self,key)

func tick(delta, held, doors_open):
	# Split long frames to prevent skipping coins and narrow collision volumes.
	while delta>0.000001 and phase=="run":
		var dt=minf(.01666,delta)
		step(dt,held,doors_open)
		delta-=dt

func step(real_dt,held,doors_open):
	var dt=real_dt*(.55 if focus>0 else 1.0)
	journey_time+=real_dt
	remaining=maxf(0,remaining-dt)
	if remaining<=0:
		phase="late"
		state="late"
		finish.emit(false)
		return
	powers.advance(dt,real_dt)
	elapsed+=dt
	plan.events.step(distance,dt,elapsed)
	slide=maxf(0,slide-dt)
	land=maxf(0,land-dt)
	stumble=maxf(0,stumble-dt)
	focus=maxf(0,focus-real_dt)
	boost=maxf(0,boost-dt)
	ride=maxf(0,ride-dt)
	traffic_hold=distance>=stop_at
	if live_route: hold=station.step(self,dt) or traffic_hold
	if stamina>=25: tired=false
	sprint=held and not hold and not tired and stumble==0 and ride==0 and distance<END
	stamina=clampf(stamina+dt*((-12 if boost>0 else -24) if sprint else 10),0,100)
	if stamina==0: tired=true
	motor.integrate(self,dt)
	var speed=SPEED+distance*.00368
	if sprint: speed+=3.48
	if boost>0: speed+=2.984
	if not plan.classic: speed*=Director.assistance(self)
	if wet and not powers.on("umbrella") and distance<320: speed*=.95 if plan.weather==3 else .90
	speed=motor.pace(self,speed,dt)
	if hold:
		speed=0
		motor.speed=0
	var previous=distance
	distance=minf(END,distance+speed*dt)
	for threshold in [310,340,393,446]:
		if previous<threshold and distance>=threshold: landmark.emit(threshold)
	state=("watch" if absf(motor.side_velocity)<.4 else "walk") if hold else motor.pose(self)
	while first_item<objects.size() and objects[first_item].base<distance-3: first_item+=1
	for i in range(first_item,objects.size()):
		var item=objects[i]
		if item.base>distance+32: break
		if item.used or item.base<distance-3: continue
		if item.kind in ["pedestrian","group"]:
			item.d=item.base+sin(elapsed*1.42+item.base)*.74
		if stumble>0 or ride>0: continue
		var lateral=absf(item.lane*LANE-x)
		var gap=absf(item.d-distance)
		if item.solid:
			var b=BOUNDS[item.kind]
			if gap>b[1]+.16 or lateral>b[0]+.183: continue
			if y>b[3]-.045 or y+(1.083 if slide>0 else 1.96)<b[2]: continue
			stumble=.773
			remaining=maxf(0,remaining-1.43)
			stamina=maxf(0,stamina-17)
			hits+=1
			item.used=true
			lane=item.safe
			slide=0
			state="stumble"
			bumped.emit(item.kind)
		elif lateral<.754 and gap<.594 and y<1.45:
			item.used=true
			if item.kind=="coin":
				coins+=1
				stats.coin_bonus+=50*(stats.multiplier-1)
			elif not powers.take(item.kind,self): continue
			collected.emit(i,item.kind)
	score=stats.update(self)
	if distance==END and (not live_route or station.allowed()) and lane==station.side and station.side*x>=LANE-.025 and y==0 and slide<=0 and doors_open and remaining>0:
		phase="board"
		state="walk"
		score+=stats.complete(self)
		finish.emit(true)
