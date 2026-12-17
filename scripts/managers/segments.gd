extends RefCounted

const Events=preload("res://scripts/managers/events.gd")
var segments=JSON.parse_string(FileAccess.get_file_as_string("res://resources/segments.json"))
var rng=RandomNumberGenerator.new()
var events=Events.new()
var seed_value:int
var mode=0
var weather=0
var flow=1
var platform=2
var rank=1
var variation=0.0
var limit=60
var classic=false
var rows=[]

func segment(d):
	for part in segments:
		if d<part[2]: return part[0]
	return "boarding"

func generate(options,template):
	seed_value=options.get("seed",1)
	rng.seed=seed_value
	classic=options.get("classic",false)
	mode=options.get("mode",0)
	rank=options.get("rank",1)
	if classic:
		rows=template.duplicate(true)
		return
	weather=options.get("weather",-1)
	if weather<0: weather=rng.randi_range(3,4) if mode==2 else rng.randi_range(0,5)
	flow=options.get("flow",-1)
	if flow<0: flow=2 if mode==1 else [0,1,1,3,4][rng.randi_range(0,4)]
	if mode==1: flow=2
	if mode==2 and weather not in [3,4]: weather=4
	variation=rng.randf_range(-.58,.72)
	platform=options.get("platform",rng.randi_range(1,2))
	limit=[68,60,58,55][rank]+rng.randi_range(0,2)+(2 if weather==4 else 0)
	events.plan(rng,rank,2+rank+int(mode==1),options.get("force",[]))
	if events.has("pass"): limit+=1
	var last=0
	for source in template:
		var row=source.duplicate()
		var d=row[0]
		if d==377: continue # Both stair landings must be clear.
		if d<305:
			if d==250: row[0]=255
			if d==267: row[0]=269
			if rank==0 and d in [53,176,232,267]: continue
			if d not in [12,134,154,176,250,267]: row[0]+=rng.randi_range(-1,1)
			if rng.randf()<.52:
				var first=row[1]
				row[1]=row[3]
				row[3]=first
				row[4]*=-1
			if rank>=2 and row.slice(1,4).count("")>=2:
				for j in 3:
					if j!=row[4]+1 and row[j+1]=="":
						row[j+1]="bags" if rank==2 else "pedestrian"
						break
			if weather in [3,4]:
				for j in [1,2,3]:
					if row[j] in ["pothole","bags"]: row[j]="puddle"
			if d==176 and events.has("slow"):
				row[2]="group"
				row[4]=-1
				row[1]=""
			if d==134 and events.has("no_auto"): row[5]="chai"
			if d==53: row[5]="umbrella" if weather in [3,4] else "smart"
			if d==74 and (weather in [3,4] or rank==0): row[5]="umbrella"
			if d==214: row[5]="smart"
			if d==285 and rank<2: row[5]="time"
			if row[5]=="" and rng.randf()<.12-rank*.026: row[5]="chai"
		elif d==332:
			if events.has("queue"):
				row=[332,"queue","queue","",1,""]
			elif rank<2: row[1]=""
		elif d==362: row[4]=1 if (platform==2)!=events.has("platform") else -1
		assert(row[0]-last>=12 and row[row[4]+2]=="")
		last=row[0]
		rows.append(row)
