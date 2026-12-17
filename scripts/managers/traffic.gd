extends Node3D
signal horn(origin)
const Vehicle=preload("res://scripts/environment/vehicle.gd")
const A=preload("res://scripts/environment/art.gd")
const KINDS=["bus","bike","taxi","auto","scooter","car","van","tempo"]
const CROSSINGS=[88,248]
var pools={}
var lanes=[[],[]]
var signals=[]
var crossing=-1
var clock=0.0
var night=false
var random=RandomNumberGenerator.new()
var vehicles_stopped=false
var safe=true
var delay=0.0
var busy=false

func _ready():
	for d in CROSSINGS:
		var group=A.group(self,Vector3(0,0,-d))
		A.block(group,Vector3(0,-.123,0),Vector3(78,.249,10.3),"475970",false)
		for j in range(9): A.block(group,Vector3(0,.012,j-4),Vector3(7.248,.009,.466),"fff4da",false)
		for s in [-1,1]:
			A.block(group,Vector3(5.111*s,.011,0),Vector3(.182,.01,10),"ffc63a",false)
			A.block(group,Vector3(4.326*s,1.517,5.02),Vector3(.115,3.052,.139),"253349")
			A.block(group,Vector3(4.326*s,2.731,5.02),Vector3(.687,1.39,.169),"17253e")
			var go=A.block(group,Vector3(4.326*s,2.438,5.12),Vector3(.41,.395,.122),"00ff7a")
			var stop=A.block(group,Vector3(4.326*s,3.032,5.12),Vector3(.41,.395,.122),"ff2620")
			signals.append([d,go,stop])
	for k in KINDS: pools[k]=[]

func reset(seed_value=1):
	for lane in lanes:
		for v in lane: release(v)
		lane.clear()
	crossing=-1
	random.seed=seed_value
	clock=0
	delay=0
	safe=true

func release(v):
	v.node.hide()
	pools[v.key].append(v)

func obtain(line,offset):
	var k=KINDS[random.randi_range(0,KINDS.size()-1)]
	var v
	if pools[k].is_empty():
		v=Vehicle.new()
		v.configure(self,k)
	else: v=pools[k].pop_back()
	v.start(1 if line==0 else -1,-crossing+(2.16 if line==0 else -2.16),offset,random.randf_range(6.9,9.45))
	lanes[line].append(v)

func update(d,dt):
	clock+=dt
	delay=maxf(0,delay-dt)
	var next=-1
	for point in CROSSINGS:
		if point-d<73 and point-d> -12: next=point
	if next!=crossing:
		for lane in lanes:
			for v in lane: release(v)
			lane.clear()
		crossing=next
		if next!=-1:
			for i in 2:
				for j in (5 if busy else 4): obtain(i,6-11*j)
	safe=true
	if crossing==-1: return
	var gap=crossing-d
	vehicles_stopped=gap<45 or fmod(clock,8)<2.1
	for line in 2:
		var lane=lanes[line]
		var limit=100.0
		for v in lane:
			limit=v.step(dt,vehicles_stopped,limit,night)
			if absf(v.position)<4.06+v.length_m*.5: safe=false
			if v.speed==0 and not v.beep and v.position> -10:
				v.beep=true
				horn.emit(v.node.global_position)
		if lane.front().position>29: release(lane.pop_front())
		if lane.back().position> -25 and lane.size()<6: obtain(line,-38)
	safe=safe and vehicles_stopped and delay<=0
	for lamps in signals:
		if lamps[0]==crossing:
			lamps[1].visible=safe
			lamps[2].visible=not safe
