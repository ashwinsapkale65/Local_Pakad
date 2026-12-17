extends RefCounted
# The two ends of the bridge lead to opposite faces of one island.
var platform=2
var side=1
var ticket=false
var forgotten=false
var gates=0
var mistakes=0
var request=""
var check_time=0.0
var bad_choice=false
var paid=false
var verified=false
var hold=0.0

func set_platform(number):
	platform=number
	side=-1 if number==1 else 1

func navigation_lane(d):
	if forgotten and not paid and d>=306 and d<321: return -1
	if d>=333.7 and d<356: return side
	if d>=370 and d<393: return side
	if d>=447: return side
	return 9

func restricted(d):
	return (gates>=1 and d>=339 and d<356) or (gates>=2 and d>=376 and d<393)

func step(r,dt):
	var d=r.distance
	request=""
	hold=maxf(hold-dt,0)
	if d<318: return false
	if forgotten and not paid:
		request="ticket"
		if r.x< -2 and r.y==0:
			check_time+=dt
			if check_time>=.72:
				paid=true
				hold=.1
		return true
	if not verified:
		verified=true
		ticket=true
		hold=.28
	if hold>0:
		request="valid"
		return true
	if (gates==0 and d>=339) or (gates==1 and d>=376):
		request="stairs"
		if side*r.x<2.1 or r.y>0:
			if not bad_choice and side*r.x< -2.1:
				bad_choice=true
				mistakes+=1
				request="wrong"
			elif bad_choice: request="wrong"
			return true
		gates+=1
		request=""
		bad_choice=false
	if d>=r.END: request="board" if r.lane!=side else "wait"
	return false

func allowed():
	return ticket and gates==2
