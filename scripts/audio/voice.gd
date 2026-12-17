extends Node
# One audible line. PA, spatial dialogue and dry voice use separate reusable players.
signal began(entry)
signal ended(entry)
const LANG=["mr","en","hi"]
const LIMIT=10
const PA_BUS="Station PA"
var cast=JSON.parse_string(FileAccess.get_file_as_string("res://resources/voice_profiles/cast.json"))
var lines=JSON.parse_string(FileAccess.get_file_as_string("res://resources/dialogues/lines.json"))
var by_event={}
var audio
var dry=AudioStreamPlayer.new()
var space=AudioStreamPlayer3D.new()
var active
var current={}
var queue=[]
var recent={}
var locked={}
var cache={}
var order=[]
var clock=0.0
var age=0.0
var wait=0.0
var scene="menu"
var player="man"
var language=0
var captions=0
var visible_text=true
var text_size=1
var quiet=false
var muted_chat=false
var rng=RandomNumberGenerator.new()
var peak_cache=0
var current_path=""
var elapsed_silence=0.0

func _ready():
	audio=get_parent()
	rng.randomize()
	for row in lines+JSON.parse_string(FileAccess.get_file_as_string("res://resources/dialogues/story.json")):
		if not by_event.has(row.trigger): by_event[row.trigger]=[]
		by_event[row.trigger].append(row)
	add_child(dry)
	add_child(space)
	if AudioServer.get_bus_index(PA_BUS)<0:
		AudioServer.add_bus()
		var index=AudioServer.bus_count-1
		AudioServer.set_bus_name(index,PA_BUS)
		var room=AudioEffectReverb.new()
		room.wet=.13
		room.dry=.94
		room.room_size=.48
		room.damping=.64
		AudioServer.add_bus_effect(index,room)

func enter(next,avatar=0):
	stop()
	scene=next
	elapsed_silence=0.0
	player="woman" if avatar==1 else "man"
	queue.clear()
	locked.clear()
	cache.clear()
	order.clear()
	wait=0
	if next=="run" and audio.enabled:
		for tag in ["change1","change2","safety","start"]:
			for row in by_event[tag]:
				if row.character in ["man","woman"] and row.character!=player: continue
				get_clip(row.audio[LANG[language]])
				break

func get_clip(path):
	if not ResourceLoader.exists(path): return null
	if cache.has(path): order.erase(path)
	else:
		if order.size()>=LIMIT: cache.erase(order.pop_front())
		var clip=load(path)
		if not clip is AudioStream: return null
		cache[path]=clip
	order.append(path)
	peak_cache=maxi(peak_cache,cache.size())
	return cache[path]

func channel(row):
	if row.character=="announcer": return 3
	if row.character in ["student","senior","vendor","driver"]: return 6
	return 5

func pick(tag,which=""):
	var choices=[]
	for row in by_event.get(tag,[]):
		if row.character in ["man","woman"] and row.character!=player: continue
		if which!="" and which not in [row.id,row.get("topic",""),row.get("station","")]: continue
		choices.append(row)
	if choices.is_empty(): return {}
	if choices.size()>1 and recent.has(tag):
		choices=choices.filter(func(r): return r.id!=recent[tag])
	return choices[rng.randi_range(0,choices.size()-1)]

func request(tag,at=null,which="",force=false):
	if tag=="station_id" and which not in ["kopar_khairane","thane","ghansoli"]: return false
	if scene=="menu" or not audio.enabled or locked.get(tag,0)>clock: return false
	if current.get("trigger","")==tag or queue.any(func(item):return item.row.trigger==tag): return false
	var row=pick(tag,which)
	if row.is_empty(): return false
	var slot=channel(row)
	if slot==6 and muted_chat: return false
	if quiet and row.priority<50 and not force: return false
	if not force and rng.randf()>row.probability: return false
	if row.priority<30 and not force and (not current.is_empty() or not queue.is_empty() or wait>0): return false
	if row.priority<50 and scene=="run" and not force and elapsed_silence<1.6: return false
	if not current.is_empty() and row.priority>current.priority and current.priority<80 and row.priority>=55:
		stop()
	if row.priority>=80:
		queue=queue.filter(func(item): return item.row.priority>=50)
	var ttl=14.0 if scene=="result" or row.priority>=80 else (5.0 if row.priority>=50 else 2.0)
	queue.append({"row":row,"at":at,"deadline":clock+ttl})
	queue.sort_custom(func(a,b):return a.row.priority>b.row.priority)
	if queue.size()>5: queue.pop_back()
	if row.priority>=55: wait=0
	return true

func stop():
	if active:
		active.stop()
		active.stream=null
	active=null
	current={}
	current_path=""

func start(item):
	current=item.row
	age=0
	elapsed_silence=0
	var profile=cast[current.character]
	var slot=channel(current)
	locked[current.trigger]=clock+current.cooldown*(1.7 if quiet else 1.0)
	recent[current.trigger]=current.id
	var spatial=item.at is Vector3
	var pa=slot==3
	current_path=current.audio.get(LANG[language],"")
	var clip=get_clip(current_path)
	if not clip and language!=0:
		current_path=current.audio.get("mr","")
		clip=get_clip(current_path)
	if clip and audio.volumes[slot]>0 and audio.volumes[0]>0:
		active=space if spatial else dry
		active.stream=clip
		active.bus=PA_BUS if pa else "Master"
		active.volume_db=audio.volume(slot)+linear_to_db(profile.volume)
		if spatial:
			space.position=item.at
			space.unit_size=34 if pa else 14
			space.max_distance=98 if pa else 42
			space.panning_strength=.32 if pa else .75
		active.play()
	began.emit(current)

func advance(dt,paused):
	if active: active.stream_paused=paused
	if paused: return
	if not audio.enabled:
		if active or not current.is_empty(): stop()
		queue.clear()
		return
	clock+=dt
	wait=maxf(0,wait-dt)
	if not current.is_empty():
		age+=dt
		var done=age>=current.subtitle_duration
		if active: done=not active.playing and age>.08
		if not done: return
		var old=current
		stop()
		wait=.22 if old.priority>=70 or scene!="run" else .65
		ended.emit(old)
	else: elapsed_silence+=dt
	while wait<=0 and not queue.is_empty():
		var item=queue.pop_front()
		if item.deadline<clock: continue
		if item.at is Vector3 and channel(item.row)==6:
			var camera=get_viewport().get_camera_3d()
			if camera and camera.global_position.distance_to(item.at)>34: continue
		start(item)
		break

func busy():
	return not current.is_empty() or not queue.is_empty()
