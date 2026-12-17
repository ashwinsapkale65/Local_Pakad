extends RefCounted
const STATES=["opening","alarm","prep","route","morning","transfer","connection","arrival","office","lunch","close","evening","homecoming","summary","missed","pay","celebrate","side","overtime","travel","promotion","legend","bonus","return","shift"]
const STATIONS={"KOPAR":"कोपरखैरणे","GHANSOLI":"घणसोली","THANE":"ठाणे"}
const LINKS={"KOPAR":["GHANSOLI","THANE"],"GHANSOLI":["THANE","KOPAR"],"THANE":["KOPAR","GHANSOLI"]}

static func timetable(leg:String,via:bool,late:bool)->Array:
	if leg=="evening": return ["THANE","KOPAR","22:50" if late else "18:40"]
	if leg=="connection": return ["GHANSOLI","THANE","09:18"]
	return ["KOPAR","GHANSOLI" if via else "THANE","09:02" if via else "09:15"]

static func display(minutes:int)->String:
	return "%02d:%02d"%[minutes/60,minutes%60]

static func new_day(id:int,kind:String,seed_value:int,festival:String)->Dictionary:
	return {"id":id,"kind":kind,"seed":seed_value,"stage":"opening","leg":"morning","festival":festival,
		"lunch":false,"pass_ok":false,"early":false,"food":false,"bag":false,"outfit":0,"schedule":false,"auto":false,
		"via":false,"help":false,"side_done":false,"mistakes":0,"retries":0,"late":false,"coffee":false,
		"rides":[],"earned":0,"spent":0,"coins":0,"xp":0,"rep":[0,0,0,0],"badges":[],"complete":false,
		"work":0,"tasks":0,"on_time":false,"arrival":0,"paid":false,"saving":0,"last":{},"umbrella":false,"shared":false,"detour":false,"weather":0,"bonus":false,"route":[],"promoted":false,"report":[],"rep_before":0}

static func defaults()->Dictionary:
	return {"name":"","chapter":1,"done":[],"day":1,"active":{},"xp":0,"level":0,"rep":[0,0,0,0],
		"wallet":750,"bank":5000,"salaries":[],"ledger":{},"completed":[],"dates":{},"people":{},
		"achievements":[],"passport":[],"films":[],"festivals":[],"assignments":0,"ontime":0,"visits":0,
		"easy":false,"journal_mr":false,"cosmetics":[],"daily":[],"weekly":[],"history":[],"gear":false}

static func valid(d:Dictionary)->bool:
	var template=defaults()
	for k in template:
		if not d.has(k): return false
		if typeof(template[k])==TYPE_INT:
			if typeof(d[k]) not in [TYPE_INT,TYPE_FLOAT] or d[k]<0 or int(d[k])!=d[k]: return false
		elif typeof(template[k])!=typeof(d[k]): return false
	if d.rep.size()!=4 or d.chapter<1 or d.chapter>10 or d.level>7 or d.day<1: return false
	if d.active.is_empty(): return true
	var a=d.active
	for k in new_day(1,"Story",1,""):
		if not a.has(k): return false
	return a.stage in STATES and a.leg in ["morning","connection","evening"] and a.id>=1 and a.id<=10

static func integers(v):
	if typeof(v)==TYPE_FLOAT and floor(v)==v: return int(v)
	if typeof(v)==TYPE_ARRAY:
		for i in v.size(): v[i]=integers(v[i])
	if typeof(v)==TYPE_DICTIONARY:
		for k in v: v[k]=integers(v[k])
	return v
