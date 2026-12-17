extends RefCounted
var game
var voice
var rail
var seen={}
var paired=null
var next_chat=0.0
var last_intro=-1
var result_clock=0.0
var home_time=0.0

func _init(owner_game,manager):
	game=owner_game
	voice=manager
	rail=preload("res://scripts/audio/railway.gd").new(game,voice)
	voice.ended.connect(follow_up)

func enter(scene):
	seen.clear()
	paired=null
	voice.enter(scene,game.preview)
	if scene=="home":
		home_time=0
		var idx=voice.rng.randi_range(1,5)
		if idx==last_intro: idx=idx%5+1
		last_intro=idx
		voice.request("home",null,"home_mother_%02d"%idx)
	if scene=="run":
		next_chat=voice.clock+6
		if game.city.train.schedule.display=="09:15": voice.request("start",null,"",true)
	if scene=="result":
		result_clock=0
		voice.request("board" if game.passed else "miss")
		if game.hud.new_best: voice.request("record")
		if game.passed: voice.request("finish")

func follow_up(line):
	if line.trigger=="home" and voice.scene=="home":
		voice.request("leave",null,"leave_%s_%02d"%[voice.player,last_intro])
	elif line.trigger=="chat" and paired!=null and voice.scene=="run":
		var p=paired
		paired=null
		if absf(p.z+game.rush.distance)<26:
			voice.wait=.28
			voice.request("reply",p,line.topic,true)
	elif line.trigger.begins_with("change") and voice.scene=="run":
		voice.request("heard",null,"",true)
	elif line.trigger=="coach" and voice.scene=="result":
		voice.request("coach_reply",null,"",true)

func event(tag):
	match tag:
		"platform": rail.announce("change")
		"delay","last": rail.announce(tag)
		"pass": voice.request("ticket")
		"boss": voice.request("boss")
		"surge": voice.request("crowd")

func train(phase):
	if voice.scene=="run":
		if phase=="arriving": rail.announce("approach")
		if phase=="doors_open": rail.announce("arrival")
	if voice.scene=="result":
		if phase=="boarding_closed": rail.announce("close")
		if phase=="departing": rail.announce("depart")

func collect(kind):
	match kind:
		"coin":
			if game.rush.coins%9==0: voice.request("coin")
		"ride": voice.request("auto",game.hero.position+Vector3(1,1,-4))
		"pav","chai": voice.request(kind,game.hero.position+Vector3(-2,1,-5))
		_: voice.request("power")

func once(tag,condition):
	if condition and not seen.has(tag):
		seen[tag]=true
		voice.request(tag)

func chat(r):
	if voice.clock<next_chat or voice.quiet or voice.muted_chat or voice.busy(): return
	next_chat=voice.clock+.65
	if r.distance>266: return
	var first=null
	var second=null
	for n in game.city.crowd.nearby:
		var p=n.actor.global_position
		var ahead=-p.z-r.distance
		if ahead<3 or ahead>23: continue
		if n.role=="vendor" and not seen.has("vendor") and ahead<14:
			if voice.request("vendor",p+Vector3.UP):
				seen.vendor=true
				next_chat=voice.clock+5
				return
		if not first and ahead<13: first=n
		elif ahead>=13 and not second: second=n
	if not first or not second: return
	var topics=["office","traffic","tea","weekend","rush","college","pass","connection"]
	if r.wet: topics.append("rain")
	if r.plan.flow==2: topics.append("crowd")
	if "delay" in r.plan.events.encountered: topics.append("delay")
	if first.role=="senior": topics=["seats"]
	var topic=topics[voice.rng.randi_range(0,topics.size()-1)]
	if voice.request("chat",first.actor.global_position+Vector3.UP,topic):
		paired=second.actor.global_position+Vector3.UP
		next_chat=voice.clock+13

func tick(dt):
	voice.advance(dt,game.mode=="paused")
	if game.mode=="intro":
		home_time+=dt
		if home_time>10 or (home_time>.35 and not voice.busy()): game.reset()
		return
	if not game.audio.enabled or game.mode=="paused": return
	var r=game.rush
	if voice.scene=="result":
		result_clock+=dt
		if game.passed and result_clock>7 and not seen.has("next") and not voice.busy():
			seen["next"]=true
			rail.announce("next")
		elif game.passed and result_clock>12 and not voice.busy() and not seen.has("coach"):
			seen.coach=true
			voice.request("coach")
		return
	if game.mode!="run": return
	once("late",r.remaining<10)
	once("sprint",r.sprint and r.distance>20)
	once("tired",r.stamina<16)
	once("rain",r.wet and r.distance>28)
	once("crowd",r.plan.flow==2 and r.distance>102)
	once("cross",r.traffic_hold)
	once("wrong",r.station.mistakes>0)
	if r.station.gates>0 and not seen.has("right") and not voice.busy():
		seen.right=true
		voice.request("right",null,"",true)
	once("guide",r.distance>116 and r.distance<128)
	if r.distance>288 and not seen.has("approach"):
		seen.approach=true
		if not r.plan.events.has("platform") and not r.plan.events.has("pass"):
			if rail.station=="kopar_khairane": voice.request("station")
	if r.distance>314 and not seen.has("hall"):
		seen.hall=true
		if not r.plan.events.has("platform"): rail.announce("platform")
		elif r.plan.seed_value%2==0: rail.announce("station_id")
	if r.distance>342 and not seen.has("bridge"):
		seen.bridge=true
		if not voice.busy() and not r.plan.events.has("platform"):
			if r.plan.seed_value%3==0: rail.announce("destination")
			elif r.plan.seed_value%3==1: voice.request("staff_tip",rail.source())
	if r.distance>398 and not seen.has("safety"):
		seen.safety=true
		if not r.plan.events.has("last"): rail.announce("safety")
	chat(r)
