extends RefCounted

signal fired(event)
static var definitions=[]
var selected=[]
var encountered=[]
var active={}
var lifetime=0.0
var current=0
var cooldowns={}

func _init():
	if definitions.is_empty():
		definitions=JSON.parse_string(FileAccess.get_file_as_string("res://resources/events.json"))

func plan(rng,rank,count,force=[]):
	var bag=[]
	for e in definitions:
		if force.has(e.id): selected.append(e)
		elif e.min_rank<=rank: bag.append(e)
	if force.is_empty():
		while not bag.is_empty() and selected.size()<count:
			var weights=PackedFloat32Array()
			for e in bag: weights.append(e.probability)
			var candidate=bag.pop_at(rng.rand_weighted(weights))
			if rng.randf()>minf(1,candidate.probability+.07*rank): continue
			if selected.any(func(e): return absf(e.at-candidate.at)<maxf(e.duration,candidate.duration)*14+6): continue
			selected.append(candidate)
	selected.sort_custom(func(a,b):return a.at<b.at)

func has(key):
	return selected.any(func(e):return e.id==key)

func step(d,dt,time):
	lifetime-=dt
	if lifetime<=0: active={}
	if current==selected.size() or not active.is_empty(): return
	var e=selected[current]
	if d<e.at: return
	current+=1
	if cooldowns.get(e.id,0)>time: return
	active=e
	lifetime=e.duration
	cooldowns[e.id]=time+e.cooldown
	encountered.append(e.id)
	fired.emit(e)
