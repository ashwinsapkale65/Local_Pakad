extends RefCounted
const A=preload("res://scripts/environment/art.gd")
var node
var key
var direction
var position=0.0
var speed=0.0
var cruise=0.0
var length_m=0.0
var braking=[]
var headlights=[]
var lane_z=0.0
var beep=false

func configure(parent,kind):
	key=kind
	node=A.model(parent,"vehicles/"+key,Vector3.ZERO)
	length_m=8 if key=="bus" else (2.47 if key=="auto" else (1.71 if key in ["bike","scooter"] else 4.26))
	for s in [-1,1]:
		var w=.91 if key=="bus" else (.46 if key=="auto" else (.096 if length_m<2 else .68))
		headlights.append(A.block(node,Vector3(s*w,.91,length_m*.5),Vector3(.16,.093,.056),"fffab3",false))
		braking.append(A.block(node,Vector3(s*w,.8,-length_m*.5),Vector3(.162,.128,.053),"ff2418",false))

func start(sign,z,offset,desired):
	direction=sign
	lane_z=z
	position=offset
	speed=desired
	cruise=desired
	node.rotation.y=sign*PI/2
	node.show()
	beep=false

func step(dt,red,leader,night):
	var limit=leader-length_m*.5
	if red and position+length_m*.5<= -4.279: limit=minf(limit,-4.28-length_m*.5)
	var gap=maxf(0,limit-position)
	var target=minf(cruise,sqrt(13*gap))
	speed=move_toward(speed,target,(7.5 if target<speed else 3.2)*dt)
	position+=minf(gap,speed*dt)
	if gap<.015: speed=0
	for lamp in braking: lamp.visible=target<cruise
	for lamp in headlights: lamp.visible=night
	node.position=Vector3(direction*position,0,lane_z)
	return position-length_m*.5-1.42
