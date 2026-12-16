extends Node

var enabled=true
var cues={}
var pool=[]
var next=0
var step_clock=0.0

func _ready():
	for key in ["tap","coin","chai","pav","ride","time","focus","jump","step","trip","station","train","won","late"]:
		cues[key]=load("res://assets/audio/"+key+".wav")
	for i in 10:
		var node=AudioStreamPlayer.new()
		add_child(node)
		pool.append(node)

func play_effect(key):
	if not enabled: return
	var voice=pool[next]
	next=(next+1)%pool.size()
	voice.stream=cues[key]
	voice.volume_db=-25 if key=="step" else (-13 if key=="coin" else -8)
	voice.pitch_scale=randf_range(.92,1.12) if key=="step" else 1.0
	voice.play()

func steps(delta,state):
	if state in ["run","sprint","walk"]:
		step_clock-=delta
		if step_clock<=0:
			step_clock=.185 if state=="sprint" else .242
			play_effect("step")
