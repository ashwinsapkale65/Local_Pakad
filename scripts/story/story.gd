extends Node
const Days=preload("res://scripts/story/schedule.gd")
const Chapter=preload("res://scripts/story/chapter.gd")
const Director=preload("res://scripts/story/director.gd")
const Speech=preload("res://scripts/story/dialogue.gd")
const Rep=preload("res://scripts/career/reputation.gd")
var game
var hud
var data:Dictionary
var day:Dictionary
var chapter:Chapter
var live:=false
var page:=""
var stage:=preload("res://scripts/story/stage.gd").new()
var panel=preload("res://scripts/story/panel.gd").new()
var task=preload("res://scripts/minigames/office.gd").new()
var timer:=0.0
var notice:=""
var selected:="Story"
var festival:=""
var test_seed:=0
var career
var missions
var tab:=0
var replay_id:=1

func setup(g):
	game=g
	hud=g.hud
	if hud.profile.data.life.is_empty(): hud.profile.data.life=Days.defaults()
	data=Days.integers(hud.profile.data.life)
	day=data.active
	career=preload("res://scripts/career/career.gd").new(data)
	missions=preload("res://scripts/missions/missions.gd").new(career)
	missions.rollover()
	choose_chapter()
	add_child(stage)
	stage.setup(g)
	panel.setup(self)

func choose_chapter():
	if day.is_empty():
		chapter=Director.load_day(data.chapter,"Story",0,data.level)
	else:
		selected=day.kind
		chapter=Director.load_day(day.id,day.kind,day.seed,day.rep_before)

func enter():
	live=true
	missions.rollover()
	choose_chapter()
	show_page("name" if data.name.is_empty() else "dashboard")

func leave():
	stage.clear()
	panel.name_edit.hide()
	game.journey={}
	Director.service(game,Days.timetable("morning",false,false))
	live=false
	page=""
	game.reset("menu")

func show_page(next:String):
	game.mode="life"
	page=next
	timer=0
	notice=""
	game.held=false
	game.touches.clear()
	game.hud.begin(false)
	for obj in [game.city,game.route,game.marker,game.contact,game.ride,game.menu_set]: obj.hide()
	if game.home: game.home.hide()
	game.audio.voice.enter("story",game.preview)
	panel.name_edit.visible=page=="name"
	if page=="name": panel.name_edit.text=data.name if data.name!="" else game.characters[game.preview].capitalize()
	var room="home/veranda"
	var actor="asha"
	match page:
		"alarm": room="home/bedroom"
		"arrival","career","promotion","return":
			room="office/lobby"
			actor="mira"
		"office","work","close","pay","bonus":
			room="office/studio"
			actor="mira"
		"lunch":
			room="office/cafe"
			actor="nila"
		"homecoming","summary","legend": actor="baba"
		"route": actor="salim"
		"side": actor=missions.sides[day.id-1][0]
		"transfer","missed": actor="rita"
		"travel": actor="tara"
		"journal": actor="sagar"
	if page=="work" and task.task=="coffee":
		room="office/cafe"
		actor="nila"
	stage.room(room,"story/"+actor,page in ["homecoming","summary","legend","return","celebrate"])
	if page in ["promotion","legend","celebrate"]: game.hero.play("victory")
	Speech.speak(self,Speech.tag(page,day,self))
	game.hud.queue_redraw()

func change(next:String):
	day.stage=next
	if next in ["opening","arrival","office","pay","promotion","celebrate","missed","legend","summary"]:
		var film="%d/%s"%[day.id,next]
		if film not in data.films: data.films.append(film)
	show_page(next)
	save()

func save():
	hud.save()

func begin():
	if not day.is_empty():
		resume()
		return
	missions.rollover()
	var n=data.chapter
	if selected=="Festival": n=8
	if selected=="Replay": n=replay_id
	if selected not in ["Story","Replay","Festival"]: n=2
	var seed_value=test_seed if test_seed else randi_range(100,2000000)
	chapter=Director.load_day(n,selected,seed_value,data.level)
	if selected=="Story" and chapter.prerequisite>0 and chapter.prerequisite not in data.done: return
	day=Days.new_day(n,selected,seed_value,festival if selected=="Festival" else chapter.festival)
	day.rep_before=data.level
	day.via=chapter.interchange
	day.weather=chapter.weather
	data.active=day
	missions.alert=""
	if selected=="Daily Commute":
		prep("ready")
		change("route")
	else: change("opening")

func resume():
	if day.is_empty(): return
	if day.stage in ["morning","connection","evening"]: depart(day.stage)
	else: show_page(day.stage)

func prep(key:String):
	notice=preload("res://scripts/story/interactions.gd").apply(day,key)
	if key=="schedule": notice=Days.timetable("morning",day.via,false)[2]+"   •   CHECK THE PLATFORM ON ARRIVAL"
	if key in ["food","lunch","bag","clothes"] and game.mode=="life":
		stage.room("home/kitchen" if key in ["food","lunch"] else "home/bedroom","story/asha")
	if key in ["food","pass","bag","schedule","clothes"]: Speech.speak(self,"life_"+key)
	save()

func start_task(kind:String):
	task.start(kind,day.seed+day.tasks,data.easy)
	show_page("work")

func answer(index:int):
	if not task.answer(index):
		notice="Try another choice"
		return
	notice=""
	if task.index<task.deck[task.task].size(): return
	if task.task=="coffee":
		day.coffee=true
		Rep.bond(data,"nila")
		change("lunch")
		return
	day.work+=1
	career.assignment()
	missions.event("work")
	if day.stage=="bonus":
		day.bonus=true
		career.cash.post("extra",career.cash.prices.bonus)
		change("close")
	else:
		day.tasks+=1
		change("office" if day.tasks<chapter.tasks.size() else "lunch")

func depart(leg:String):
	day.stage=leg
	day.leg=leg
	page=""
	stage.clear()
	Director.start(game,day,chapter,data)
	save()

func quick_result():
	missions.rollover()
	missions.ride(game.rush,false)

func resolve(won:bool):
	if day.stage!=day.leg: return
	var r=game.rush
	day.last={"won":won,"coins":r.coins,"hits":r.hits,"time":r.journey_time,"stamina":r.stamina,"score":r.score,"platform":r.station.platform,"attempt":day.retries}
	day.coins+=r.coins
	hud.profile.data.wallet+=r.coins
	var reason=""
	if not won: reason="The doors closed. Wait on the platform for the next service."
	elif chapter.needs=="umbrella" and not day.umbrella: reason="Try the rain route again. A spare umbrella is ready."
	elif chapter.needs=="time" and Director.arrival(day)>chapter.deadline: reason="Too late for this shift. Replay with an earlier departure."
	if reason!="":
		day.last["reason"]=reason
		day.mistakes+=1
		day.retries+=1
		day.stage="missed"
	else:
		career.ride(day)
		missions.ride(r,day.leg=="connection")
		for k in day.route.slice(0,2):
			if k not in data.passport: data.passport.append(k)
		day.rides.append(day.leg)
		day.stage="travel"
		day.retries=0
		if Director.ending(day,chapter)=="arrival":
			day.arrival=Director.arrival(day)-mini(day.last.attempt,2)*4
			day.on_time=day.arrival<=chapter.deadline
			if day.kind!="Daily Commute":
				career.arrive(day)
				if day.on_time: missions.event("time")
	save()

func lunch(key:String):
	if key=="buy" and not career.cash.post("meal",-career.cash.prices.lunch): return
	day.shared=key=="lunch" and day.lunch
	if day.shared: Rep.bond(data,"nila")
	change("bonus" if day.id in [2,5,7,10] else "close")

func close():
	if day.kind!="Replay" and ((day.kind=="Story" and day.id==5) or data.day%5==0) and not day.paid:
		career.cash.payroll(career.grade()[3])
		change("pay")
	elif chapter.evening: change("return")
	else: finish_day()

func finish_day():
	if day.complete: return
	day.complete=true
	missions.side(day)
	career.end_day(day,chapter.reward)
	if day.kind=="Story" and day.id not in data.done:
		data.done.append(day.id)
		data.chapter=chapter.next
		if day.id==10:
			data.achievements.append("Mumbai Legend")
			day.badges.append("Mumbai Legend")
	if day.festival!="" and day.festival not in data.festivals:
		data.festivals.append(day.festival)
		data.cosmetics.append(day.festival)
		day.badges.append(day.festival)
	day.promoted=data.level>day.rep_before
	if day.promoted: change("promotion")
	else: finale()

func finale():
	change("legend" if day.id==10 and day.kind in ["Story","Replay"] else "summary")

func next_day(replay:=false):
	if not day.complete: return
	replay_id=day.id
	data.history.push_front(day.duplicate(true))
	if data.history.size()>12: data.history.pop_back()
	data.day+=1
	data.ledger={}
	data.active={}
	day=data.active
	selected="Replay" if replay else ("Daily Life" if 10 in data.done else "Story")
	choose_chapter()
	save()
	if replay: begin()
	else: show_page("dashboard")

func input(key:String):
	match key:
		"open": enter()
		"menu": leave()
		"prev","next":
			panel.name_edit.release_focus()
			game.choose(-1 if key=="prev" else 1)
			stage.room("home/veranda","story/asha")
		"accept":
			data.name=panel.name_edit.text.strip_edges().left(18)
			if data.name=="": data.name=game.characters[game.preview].capitalize()
			panel.name_edit.release_focus()
			show_page("dashboard")
			save()
		"go": begin()
		"resume": resume()
		"dash": show_page("dashboard")
		"journal","career","modes","name","festivals","replays":
			tab=0
			missions.rollover()
			show_page(key)
		"lang":
			data.journal_mr=not data.journal_mr
			save()
		"opening": change("alarm")
		"fast":
			prep("ready")
			change("route")
		"alarm":
			day.early=timer<=8
			change("prep")
		"route": change("side")
		"yes","no":
			day.help=key=="yes"
			change("route")
		"auto","detour","via":
			day[key]=not day[key]
			save()
		"depart": depart("morning")
		"retry": depart(day.leg)
		"land":
			if day.kind=="Daily Commute": finish_day()
			else: change(Director.ending(day,chapter))
		"bridge","concourse":
			day.detour=key=="concourse"
			depart("connection")
		"office": change("office")
		"work": start_task(chapter.tasks[day.tasks])
		"easy":
			data.easy=not data.easy
			save()
		"coffee": start_task("coffee")
		"lunch","skip","buy": lunch(key)
		"extra": start_task("match")
		"decline": change("close")
		"close","keep": close()
		"gear":
			career.cash.upgrade()
			save()
		"save":
			career.cash.put_aside(5000)
			close()
		"evening": depart("evening")
		"home":
			if day.festival!="": change("celebrate")
			else: finish_day()
		"finish": finish_day()
		"promoted": finale()
		"summary": change("summary")
		"nextday","again": next_day(key=="again")
		_:
			if key.begins_with("prep_"): prep(key.trim_prefix("prep_"))
			elif key.begins_with("answer"): answer(int(key.right(1)))
			elif key.begins_with("mode"):
				selected=Director.MODES[int(key.right(1))]
				if selected=="Festival": show_page("festivals")
				elif selected=="Replay": show_page("replays")
				else: begin()
			elif key.begins_with("fest"):
				festival=key.trim_prefix("fest")
				begin()
			elif key.begins_with("replay"):
				replay_id=int(key.trim_prefix("replay"))
				if replay_id in data.done: begin()
			elif key.begins_with("tab"):
				tab=int(key.right(1))
				if tab in [1,2]: Speech.speak(self,"life_journal" if tab==1 else "life_week")
			elif key.begins_with("claim"):
				if missions.claim(key.trim_prefix("claim")):
					Speech.speak(self,"life_claim")
					save()

func tick(dt:float):
	timer+=dt
	if page=="work" and not task.easy:
		task.seconds-=dt
		if task.seconds<=0:
			show_page(day.stage)
			notice="Time up. Try Relaxed to remove the timer."
	stage.tick(dt)
	game.audio.voice.advance(dt,false)
	game.audio.mix(0,false,"intro",dt)
