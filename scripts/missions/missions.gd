extends RefCounted
const Rep=preload("res://scripts/career/reputation.gd")
var targets:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/missions/targets.json"))
var people:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/story/people.json"))
var sides:Array=JSON.parse_string(FileAccess.get_file_as_string("res://resources/missions/side.json"))
var career
var d:Dictionary
var alert:=""
signal completed(id:String)

func _init(manager):
	career=manager
	d=manager.d

func rollover(today:int=-1):
	if today<0:
		today=floori(Time.get_unix_time_from_datetime_dict(Time.get_date_dict_from_system())/86400.0)
	refresh("daily",today,3)
	refresh("weekly",floori((today+3)/7.0),2)

func refresh(group:String,value:int,count:int):
	if value<=d.dates.get(group,-1): return
	d.dates[group]=value
	d[group]=[]
	var candidates=targets[group].filter(func(row):return row[0]!="connection" or d.chapter>=6)
	for i in count:
		var row=candidates[(value+i*2)%candidates.size()]
		var id="%s-%d-%d"%[group,value,i]
		d[group].append({"id":id,"type":row[0],"en":row[1],"mr":row[2],"target":int(row[3]),"reward":int(row[4]),"progress":0,"complete":false,"claimed":false,"difficulty":int(row[4]>=90)})

func event(key:String,n:int=1):
	for m in d.daily+d.weekly:
		if m.type!=key or m.complete: continue
		m.progress=mini(m.target,m.progress+n)
		if m.progress==m.target:
			m.complete=true
			alert=m.mr if d.journal_mr else m.en
			log_done(alert)
			completed.emit(m.id)

func log_done(text:String):
	d.completed.push_front(text)
	if d.completed.size()>24: d.completed.pop_back()

func claim(id:String)->bool:
	for m in d.daily+d.weekly:
		if m.id!=id or m.claimed or not m.complete: continue
		if not career.cash.post(id,m.reward): return false
		m.claimed=true
		career.xp(10)
		return true
	return false

func ride(r,connection:bool):
	event("catch")
	event("coins",r.coins)
	if r.hits==0: event("clean")
	if r.stamina>0: event("energy")
	if r.plan.weather in [3,4]:event("rain")
	if connection:event("connection")

func side(a:Dictionary):
	if not a.help or a.side_done: return
	var offer=sides[a.id-1]
	var met=false
	match offer[3]:
		"tiffin": met=a.lunch and a.shared
		"schedule": met=a.schedule and "evening" in a.rides
		"time": met=a.on_time
		"rain": met=a.detour and a.umbrella
		"buy": met=career.cash.post("family",-career.cash.prices.breakfast)
		"connection": met="connection" in a.rides
		"bag": met=a.bag
		"clean": met=a.last.hits==0
		"dinner": met="evening" in a.rides and a.last.attempt==0
	if met:
		a.side_done=true
		career.xp(career.cash.prices.side_xp)
		career.cash.post("side",career.cash.prices.bonus)
		Rep.award(d,0,0,2,1)
		Rep.bond(d,offer[0],2)
		log_done(offer[2 if d.journal_mr else 1])
