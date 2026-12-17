extends RefCounted
const Days=preload("res://scripts/story/schedule.gd")
const Chapter=preload("res://scripts/story/chapter.gd")
const MODES=["Story","Daily Life","Daily Commute","Career","Festival","Replay"]
const WEATHER=["Morning","Bright","Overcast","Rain","Monsoon","Evening"]

static func load_day(n:int,kind:String,seed_value:int,level:int)->Chapter:
	var c:Chapter=load("res://resources/chapters/%02d.tres"%n).duplicate(true)
	if kind in ["Story","Replay","Festival"]: return c
	c.interchange=false
	c.evening=kind=="Daily Life"
	c.weather=seed_value%6
	c.difficulty=mini(2,level/3+1)
	c.events.assign([["signal","delay","platform","surge"][seed_value%4]])
	c.crowd=seed_value%3
	c.opening="A new shift at Dabba Design. The timetable and weather have changed."
	c.main="Catch the local and complete your shift."
	c.mr="लोकल पकडा आणि काम पूर्ण करा."
	c.title=kind
	c.english=kind
	c.reward=120
	c.deadline=570
	c.needs="catch"
	c.tasks.assign([["welcome","email","match","meeting","presentation","deadline","meeting","presentation"][level]])
	if kind=="Daily Commute":
		c.main="Board the local before departure."
		c.mr="वेळेत लोकल पकडा."
		c.opening="One train. One chance to beat your time. You can always retry."
		c.reward=60
	if kind=="Career":
		c.needs="time"
		c.main="Reach the office by 09:24 and finish your assignment."
		c.mr="नऊ चोवीसपर्यंत पोचा आणि काम पूर्ण करा."
		c.deadline=564
	return c

static func service(g,route:Array):
	var t=g.city.train
	t.schedule.destination=route[1]
	t.schedule.display=route[2]
	for label in t.destinations: label.text=route[1]
	for i in g.city.station_titles.size():
		var sep="    " if i==0 else "\n"
		g.city.station_titles[i].text=Days.STATIONS[route[0]]+sep+("KOPAR KHAIRANE" if route[0]=="KOPAR" else route[0])
	g.dialogue_director.rail.station="kopar_khairane" if route[0]=="KOPAR" else route[0].to_lower()

static func options(a:Dictionary,c:Chapter,leg:String)->Dictionary:
	var late=leg=="evening"
	var hop=leg=="connection"
	var seed_value=a.seed+(190 if late else (73 if hop else 0))
	var events:Array=[]
	events.assign(c.events)
	var weather=a.weather
	if late:
		weather=3 if a.id==10 else 5
		events=["signal","last"] if a.id==9 else ["surge"]
	if hop:
		events=["platform","delay"] if a.id==6 else [["signal","surge","boss"][seed_value%3],"platform"]
		weather=3 if a.id==10 else 1
	if not late and not hop:
		if not a.pass_ok:
			events.erase("queue")
			events.append("pass")
		if a.id==10: events.append(["signal","boss","surge"][seed_value%3])
		if not a.auto: events.append("no_auto")
	return {"seed":seed_value,"mode":0,"weather":weather,"flow":1 if a.detour else c.crowd,"rank":maxi(0,c.difficulty-int(a.detour)),"force":events}

static func start(g,a:Dictionary,c:Chapter,d:Dictionary):
	a.route=Days.timetable(a.leg,a.via,a.id==9)
	service(g,a.route)
	g.journey=options(a,c,a.leg)
	g.reset()
	var r=g.rush
	r.stamina=100 if a.food or a.coffee else (86 if a.bag else 72)
	r.stamina=minf(100,r.stamina+int(d.gear)*12)
	r.remaining+=int(a.early)*5+int(a.schedule)*2+mini(a.retries,3)*6+int(d.easy)*8+int(a.auto)*3-int(a.detour)*2
	if a.retries>0 and c.needs=="umbrella":
		r.powers.take("umbrella",r)
		a.umbrella=true

static func arrival(a:Dictionary)->int:
	return (557 if a.via else 550)+int(a.last.time/4)+int(a.detour)*2-int(a.early)*3-int(a.auto)*2-mini(a.retries,2)*4

static func ending(a:Dictionary,c:Chapter)->String:
	if a.leg=="evening": return "homecoming"
	if a.leg=="morning" and a.via: return "transfer"
	return "arrival"
