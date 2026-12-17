extends RefCounted
var combo=0
var maximum=0
var avoided=0
var passed=0
var bonus=0
var multiplier=1
var coin_bonus=0
var cursor=0
var previous_hits=0
var accuracy=100
var efficiency=100
var lane_changes=0
var last_lane=0
var rating="Late Latif"
var near_perfect=false
var objective=false
var skipped=false
var gates=0
var splits=[]

func update(r):
	if r.lane!=last_lane:
		lane_changes+=absi(r.lane-last_lane)
		last_lane=r.lane
	if r.hits>previous_hits:
		combo=0
		multiplier=1
	previous_hits=r.hits
	if r.ride>0 and cursor<r.rows.size() and absf(r.distance-r.rows[cursor][0])<2: skipped=true
	while cursor<r.rows.size() and r.distance>r.rows[cursor][0]+2.6:
		if not skipped:
			passed+=1
			if r.hits==splits.size():
				avoided+=1
				combo+=1
				maximum=maxi(combo,maximum)
				multiplier=1+mini(3,combo/4)
				bonus+=40*multiplier
			else: splits.append(cursor)
		cursor+=1
		skipped=false
		accuracy=roundi(100.0*avoided/maxi(1,passed))
	if r.station.gates>gates:
		gates=r.station.gates
		bonus+=100
	efficiency=clampi(100-r.station.mistakes*12-r.hits*3-maxi(0,lane_changes-int(r.rows.size()*1.7)),0,100)
	return roundi(r.distance*10)+r.coins*50+coin_bonus+bonus

func complete(r):
	near_perfect=accuracy>=95 and r.station.mistakes==0
	objective=r.coins>=40
	var points=ceili(r.remaining*100)+roundi(r.stamina*3)+efficiency*3+500
	if near_perfect: points+=550
	if objective: points+=300
	if near_perfect and maximum>=12 and objective: rating="Mumbai Legend"
	elif accuracy>=90 and efficiency>=80: rating="Local Expert"
	elif accuracy>=75: rating="Smart Mumbaikar"
	else: rating="Regular Commuter"
	return points
