extends Node

var enabled=true
var cues={}
var pool=[]
var next=0
var step_clock=0.0
var volumes=[80,40,80,80,60,100,80]
var voice=preload("res://scripts/audio/voice.gd").new()
var duck=0.0
var wet_now=false
var thunder=6.0
const LAYERS={"engine":"traffic","fans":"trains","rails":"trains","road":"weather","hall":"ambience"}
const ACCENTS={"brake":"trains","indicator":"ui","thunder":"weather","splash":"weather","stepstone":"trains"}
var loops={}
var locators=[]
var position_index=0
var zone=""
var was_sprinting=false

func volume(slot):
	if not enabled: return -80.0
	return linear_to_db(maxf(.0001,volumes[0]*volumes[slot]*.0001))

func spatial(key,p):
	if not enabled: return
	var source=locators[position_index]
	position_index=(position_index+1)%locators.size()
	source.position=p
	source.stream=cues[key]
	source.volume_db=-8+volume(4)
	source.play()

func mix(d,wet,mode,dt):
	duck=move_toward(duck,9.0 if voice.active and voice.active.playing else 0.0,dt*(94 if voice.active else 19))
	wet_now=wet
	if wet and mode=="run":
		thunder-=dt
		if thunder<=0:
			play_effect("thunder")
			thunder=18.2
	zone="street" if d<310 else ("entrance" if d<340 else ("bridge" if d<393 else "platform"))
	if mode in ["won","board"]: zone="coach"
	for key in loops:
		var playing=(key==zone or (key=="rain" and wet) or (key=="music" and mode in ["menu","run"]))
		match key:
			"engine": playing=zone=="street" and mode=="run"
			"fans","rails": playing=zone=="coach"
			"road": playing=wet and zone=="street"
			"hall": playing=zone in ["entrance","platform","bridge"]
		var v=loops[key]
		var db=volume(1 if key=="music" else 4)
		var goal=db-duck+(-20 if key in LAYERS else (-16 if key=="music" else -10)) if playing and mode not in ["paused","intro"] and enabled else -80.0
		if goal>-70 and not v.playing: v.play()
		v.volume_db=move_toward(v.volume_db,goal,dt*103)
		if v.volume_db<=-79: v.stop()

func _ready():
	add_child(voice)
	for key in ACCENTS:
		cues[key]=load("res://assets/audio/%s/%s.ogg"%[ACCENTS[key],key])
	for key in LAYERS:
		var stream=load("res://assets/audio/%s/%s.ogg"%[LAYERS[key],key])
		stream.loop=true
		var node=AudioStreamPlayer.new()
		add_child(node)
		node.stream=stream
		node.volume_db=-80
		loops[key]=node
	for key in ["tap","coin","chai","pav","ride","time","focus","jump","step","trip","station","train","won","late","horn","ring","umbrella","smart","dash","final","miss"]:
		cues[key]=load("res://assets/audio/"+key+".wav")
	for key in ["music","street","entrance","bridge","platform","coach","rain"]:
		var v=AudioStreamPlayer.new()
		add_child(v)
		var sample=load("res://assets/audio/"+key+".wav")
		sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
		sample.loop_end=roundi(sample.get_length()*sample.mix_rate)
		v.stream=sample
		v.volume_db=-80
		loops[key]=v
	for i in 4:
		var source=AudioStreamPlayer3D.new()
		source.unit_size=15
		source.max_distance=65
		add_child(source)
		locators.append(source)
	for i in 10:
		var node=AudioStreamPlayer.new()
		add_child(node)
		pool.append(node)

func play_effect(key):
	if not enabled: return
	var cue=pool[next]
	next=(next+1)%pool.size()
	cue.stream=cues[key]
	var slot=3 if key in ["station","train","indicator"] else (1 if key in ["final","miss"] else 2)
	cue.volume_db=volume(slot)-duck*.6+(-24 if key in ["step","splash","stepstone"] else (-15 if key in ["coin","brake","thunder","indicator"] else -8))
	cue.pitch_scale=randf_range(.92,1.12) if key=="step" else 1.0
	cue.play()

func steps(delta,state):
	if not was_sprinting and state=="sprint": play_effect("dash")
	was_sprinting=state=="sprint"
	if state in ["run","jog","sprint","walk","stairs","exhausted","recover","board"]:
		step_clock-=delta
		if step_clock<=0:
			step_clock=.185 if state=="sprint" else .242
			play_effect("splash" if wet_now else ("stepstone" if zone=="platform" else "step"))

func _exit_tree():
	for track in loops.values(): track.stop()
	for cue in pool: cue.stop()
	for source in locators: source.stop()
