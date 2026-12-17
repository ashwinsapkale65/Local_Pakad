extends Resource
@export var duration:Dictionary
@export var cooldown:Dictionary
var active={}
var locks={}

func advance(dt,real_dt):
	for k in duration:
		if active.get(k,0)>0: active[k]=maxf(0,active[k]-(real_dt if k=="focus" else dt))
		if locks.get(k,0)>0: locks[k]=maxf(0,locks[k]-dt)

func take(kind,r):
	if not duration.has(kind) or locks.get(kind,0)>0: return false
	active[kind]=duration[kind]
	locks[kind]=cooldown[kind]
	match kind:
		"chai": r.stamina=100
		"pav": r.boost=active[kind]
		"ride":
			r.ride_start=r.distance
			r.ride=active[kind]
		"focus": r.focus=active[kind]
		"time": r.remaining+=5
	return true

func on(key):
	return active.get(key,0)>0
