extends RefCounted

# Motion is integrated by the journey clock. The state names double as pose inputs.
var speed:=5.8
var lane_goal:=0.0
var origin:=0.0
var progress:=1.0
var side_velocity:=0.0
var queued:=""
var buffer:=0.0

func input(r,cmd):
	if cmd=="": return
	if r.stumble>0 or r.ride>0 or (cmd=="jump" and (r.slide>0 or r.y>0)):
		queued=cmd
		buffer=.18
		return
	match cmd:
		"left": r.lane=maxi(-1,r.lane-1)
		"right": r.lane=mini(1,r.lane+1)
		"jump":
			if r.distance<r.END-2:
				r.vy=7.95
				r.land=0
		"slide":
			if r.y>0: r.vy=-13
			elif r.distance<r.END-2: r.slide=.76

func integrate(r,dt):
	if buffer>0:
		buffer-=dt
		if r.stumble<=0 and r.ride<=0 and (queued!="jump" or (r.y==0 and r.slide==0)):
			buffer=0
			input(r,queued)
	if r.lane*r.LANE!=lane_goal:
		origin=r.x
		lane_goal=r.lane*r.LANE
		progress=0
	progress=minf(1,progress+dt/(.115+.108*absf(origin-lane_goal)/r.LANE))
	var previous=r.x
	r.x=lerpf(origin,lane_goal,smoothstep(0,1,progress))
	side_velocity=lerpf(side_velocity,(r.x-previous)/dt,1-exp(-22*dt))
	r.vy-=20.4*dt
	if r.y>0 and r.y+r.vy*dt<=0: r.land=.128
	r.y=maxf(0,r.y+r.vy*dt)
	if r.y==0: r.vy=0

func pace(r,target,dt):
	if r.stumble>0: speed=0
	elif r.ride>0: speed=22
	else:
		if r.tired: target*=.85
		if r.distance>r.END-3: target=minf(target,3.6)
		speed=move_toward(speed,target,dt*(16 if target>speed else 29))
	return speed

func pose(r):
	if r.stumble>0: return "stumble"
	if r.slide>0: return "slide"
	if r.y>0: return "jump" if r.vy>0 else "fall"
	if r.land>0: return "land"
	if r.distance>=r.END: return "idle" if absf(side_velocity)<.6 else "walk"
	if r.tired: return "exhausted"
	if absf(side_velocity)>4: return "dodge_left" if side_velocity<0 else "dodge_right"
	if (r.distance>=340 and r.distance<356) or (r.distance>377 and r.distance<393): return "stairs"
	if r.sprint or r.boost>0: return "sprint"
	if r.stamina<36: return "recover"
	if speed<3.7: return "walk"
	return "jog" if speed<7.85 else "run"
