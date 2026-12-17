extends Node3D

const NPC=preload("res://scripts/environment/npc.gd")
const A=preload("res://scripts/environment/art.gd")
var data=JSON.parse_string(FileAccess.get_file_as_string("res://resources/crowd.json"))
var all=[]
var nearby=[]
var mode=1
var quality=2
var rain=0
var surge=false
var timer=0.0
var last=-999
var passengers=[]
var far_timer=0.0
var density=1.0

func spawn(a,b,yaw,kind,job,number=0,indoors=false):
	var spec=data.roles[job]
	var actor=A.walker(self,a,yaw,spec[0])
	actor.scale=Vector3.ONE*(.814+.023*(all.size()%5))
	if spec[6]!="": A.model(actor,"props/"+spec[6],Vector3.ZERO)
	var npc=NPC.new()
	npc.configure(actor,job,spec,[a,b],kind,all.size()+1)
	npc.queue_index=number
	npc.sheltered=indoors
	actor.hide()
	all.append(npc)
	return npc

func populate():
	var jobs=data.roles.keys()
	for i in range(19):
		if i in [5,15]: continue
		var d=i*16
		for s in [-1,1]:
			for j in 3:
				var x=s*(5.74 if j%2==0 else 5.08)
				var z=-d-1-j*5
				var job=jobs[posmod(4*i+2*j+s,9)]
				spawn(Vector3(x,.16,z),Vector3(x+s*.149,.16,z-3.95),-s*1.31,"vendor" if job=="vendor" else "patrol",job)
	for s in [-1,1]:
		for j in range(5):
			for k in range(5):
				var p=Vector3(s*(5.163+1.86*j),0,-324.89+1.07*k)
				spawn(p,p,PI,"queue",jobs[(j+2*k)%9],k)
		for j in 4:
			var d=340+j*4
			spawn(Vector3(s*3.167,j,-d),Vector3(s*3.167,j+.736,-d-2.942),PI,"stairs",jobs[(j+3)%9])
		for j in range(12):
			var p=Vector3(s*3.19,0,-396-8*j)
			if absf(p.z+464)<7 or absf(p.z+438)<4: continue
			spawn(p,p,1.57*s,"waiting_for_train",jobs[posmod(j+s,9)],0,true)
	# Each vestibule has a dedicated path. People clear it before the boarding wave.
	for j in 3:
		for leaving in [true,false]:
			var n=spawn(Vector3.ZERO,Vector3.ZERO,0,"exiting_train" if leaving else "boarding_train",["office","student","commuter"][j],0,true)
			passengers.append(n)

func reset(flow=1,level=2,wet=0,side=1):
	mode=flow
	quality=level
	rain=wet
	last=-999
	for n in all:
		n.reset(n.chance<data.flows[mode][3])
		if n.protection: n.protection.hide()
		n.actor.hide()
	for i in passengers.size():
		var n=passengers[i]
		var z=-464+18.6+6*(1-float(i/2))
		var inside=Vector3(side*4.77,0,z)
		var outside=Vector3(side*3.17,0,z)
		n.path=[inside,outside] if i%2==0 else [outside,inside]
		n.actor.position=n.path[0]
		n.pace=1.55

func update(d,dt,x,train_phase):
	var flow=data.flows[mode]
	var cell=floori(d/3)
	if last!=cell:
		last=cell
		nearby.clear()
		var amount=minf(1,flow[1]*[.58,.81,1.0][quality]*density+(.36 if surge else 0.0))
		for n in all:
			var visible_now=absf(n.actor.position.z+d)<[20,31,43][quality] and n.chance<amount
			if n.behaviour=="queue": visible_now=visible_now and n.queue_index<flow[4]
			if n in passengers:
				visible_now=absf(n.actor.position.z+d)<60 and train_phase==n.behaviour
			n.actor.visible=visible_now
			if not visible_now: continue
			if rain>0 and not n.sheltered and n.behaviour!="stairs":
				if not n.protection:
					n.protection=A.model(n.actor,"props/umbrella" if n.chance<.47 and n.behaviour!="queue" else "props/coat",Vector3.ZERO)
				n.protection.show()
			nearby.append(n)
	timer+=dt
	if timer<.03: return
	var hero=Vector3(x,0,-d)
	far_timer+=timer
	var animate_far=far_timer>=.11
	for n in nearby:
		var far=absf(d+n.actor.position.z)>17
		if far and not animate_far: continue
		n.update(minf(far_timer if far else timer,.15),flow,hero,nearby)
	if animate_far: far_timer=0.0
	timer=0
