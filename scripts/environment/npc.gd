extends RefCounted

var actor
var role
var profile
var path=[]
var waypoint=1
var state="idle"
var behaviour
var delay=0.0
var tick_time=0.0
var pace=1.0
var radius=.8
var reaction=.2
var chance=0.0
var queue_index=0
var protection
var sheltered=false
var enabled=true
var base_angle=0.0
var route_direction=1

func configure(node,key,spec,points,kind,ordinal):
	actor=node
	role=key
	profile=spec
	path=points
	behaviour=kind
	base_angle=node.rotation.y
	chance=fposmod(ordinal*.61803399,.999)
	pace=spec[1]*(.88+chance*.24)
	radius=spec[3]
	reaction=spec[4]
	actor.phase=ordinal*2.41

func reset(reverse):
	waypoint=0 if reverse else 1
	actor.position=path[1-waypoint]
	delay=chance*profile[2]
	state="idle"
	tick_time=0

func update(dt,flow,hero,neighbours):
	tick_time+=dt
	delay=maxf(0,delay-dt)
	var angle=base_angle
	var pose=profile[5]
	var p=actor.position
	if behaviour in ["queue","waiting_for_train","vendor"]:
		state="queuing" if behaviour=="queue" else ("idle" if behaviour=="vendor" else behaviour)
		angle+=sin(tick_time*1.2)*.11
	elif behaviour in ["exiting_train","boarding_train"]:
		state=behaviour
		var goal=path[1]
		angle=atan2(goal.x-p.x,goal.z-p.z)
		actor.position=p.move_toward(goal,dt*pace)
		pose="walk" if p.distance_to(goal)>.05 else "idle"
	elif delay>0:
		state="changing_direction" if delay<.36 else "waiting"
		if state=="changing_direction": angle=0 if waypoint==0 else PI
	else:
		var goal=path[waypoint]
		var heading=(goal-p).normalized()
		var step=dt*pace*flow[2]
		angle=atan2(heading.x,heading.z)
		for other in neighbours:
			if other==self: continue
			var gap=other.actor.position-p
			if gap.dot(heading)>0 and absf(gap.x)<.54:
				step=minf(step,maxf(0,gap.length()-maxf(radius,other.radius)))
		if p.distance_to(hero)<1.58:
			angle=lerp_angle(angle,atan2(hero.x-p.x,hero.z-p.z),.36)
			step*=.52
		if p.distance_to(goal)<.08:
			waypoint=1-waypoint
			delay=profile[2]
		elif step<.001:
			state="waiting"
		else:
			actor.position=p.move_toward(goal,step)
			state="climbing_stairs" if behaviour=="stairs" else "walking"
			pose="stairs" if behaviour=="stairs" else "walk"
	if state in ["queuing","waiting_for_train","idle"] and p.distance_to(hero)<2.7:
		angle=atan2(hero.x-p.x,hero.z-p.z)
	actor.rotation.y=lerp_angle(actor.rotation.y,angle,1-exp(-dt/reaction))
	actor.play(pose)
	actor.pose(dt*(pace*.76 if pose=="walk" else 1.0))
