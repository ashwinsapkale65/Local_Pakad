extends SceneTree
var failures=0
const Game=preload("res://scenes/levels/office_rush.tscn")
const Art=preload("res://scripts/environment/art.gd")

func check(ok,label):
	if not ok:
		print("FAIL ",label)
		failures+=1

func _initialize():
	call_deferred("verify")

func verify():
	var game=Game.instantiate()
	root.add_child(game)
	game.hud.profile.read_only=true
	game.set_process(false)
	game.hud.set_process(false)
	game.reset()
	var v=game.audio.voice
	var rail=game.dialogue_director.rail
	var ids={}
	var originals={}
	var durations=JSON.parse_string(FileAccess.get_file_as_string("res://resources/dialogues/durations.json"))
	for line in v.lines:
		check(not ids.has(line.id),"unique ID")
		ids[line.id]=1
		originals[line.mr]=1
		for lang in v.LANG:
			for c in line[lang]:
				check(Art.FONT.has_char(c.unicode_at(0)),c)
			var stream=v.get_clip(line.audio[lang])
			check(stream is AudioStreamOggVorbis and absf(stream.get_length()-durations[line.id][lang])<.07,line.id)
	check(originals.size()>=150,"unique Marathi")
	print("Entries ",ids.size()," Marathi strings ",originals.size()," OGG streams ",ids.size()*3)
	check(v.peak_cache<=10,"cache bound")
	v.enter("run")
	game.rush.station.set_platform(2)
	rail.announce("change")
	v.advance(.02,false)
	check(v.current.trigger=="change2","change to PF2")
	v.stop()
	game.dialogue_director.follow_up({"trigger":"change2"})
	v.advance(.7,false)
	check(v.current.trigger=="heard","reaction to announcement")
	for language in 3:
		v.language=language
		v.enter("run",1)
		v.request("start",null,"",true)
		v.advance(.03,false)
		check(v.current.character=="woman" and v.current_path==v.current.audio[v.LANG[language]],"cast and language")
		check(v.dry.playing,"play")
		v.advance(.03,true)
		check(v.dry.stream_paused,"hold")
		v.advance(.03,false)
		check(not v.dry.stream_paused,"continue")
		check(not v.request("start",null,"",true),"cooldown")
	v.language=0
	v.enter("run")
	check(not rail.announce("station_id","vashi"),"inactive station")
	game.rush.distance=318
	game.cam.position=Vector3(0,3,-313)
	game.rush.station.set_platform(1)
	v.request("chat",Vector3(0,1,-318),"tea",true)
	v.advance(.03,false)
	check(v.space.playing and v.current.trigger=="chat","spatial")
	rail.announce("change")
	v.advance(.05,false)
	check(v.space.playing and v.space.bus=="Station PA" and v.current.trigger=="change1","preempt")
	check(not v.request("vendor",Vector3.ZERO),"no overlap")
	v.request("boss")
	check(v.current.trigger=="change1","protected PA")
	game.audio.mix(318,false,"run",.2)
	check(game.audio.duck>8,"duck")
	v.enter("menu")
	check(v.cache.is_empty() and not v.busy() and not v.space.playing,"unload")
	game.audio.mix(0,false,"menu",1)
	check(game.audio.duck==0,"duck release")
	v.enter("run")
	v.muted_chat=true
	check(not v.request("chat",Vector3.ZERO,"tea",true),"mute")
	v.quiet=true
	check(not v.request("coin"),"less frequent")
	v.enter("run")
	v.language=1
	var row=v.pick("boss")
	var paths=row.audio.duplicate()
	row.audio.en="res://absent.ogg"
	v.request("boss",null,row.id,true)
	v.advance(.1,false)
	check(v.current_path==paths.mr and v.active!=null,"mr fallback")
	v.enter("run")
	row.audio.mr="res://absent.ogg"
	v.request("boss",null,row.id,true)
	v.advance(.1,false)
	check(v.active==null and game.hud.showing_caption(),"timed text fallback")
	v.advance(15,false)
	check(not game.hud.showing_caption(),"clear timed text")
	row.audio=paths
	v.enter("home")
	game.mode="intro"
	game.audio.enabled=false
	game.hud.activate("skip")
	check(game.mode=="run" and game.rush.distance==0,"intro skip")
	game.audio.enabled=false
	v.enter("menu")
	game.audio.mix(0,false,"menu",1)
	await create_timer(.35).timeout
	print("Voice failures ",failures)
	quit(mini(1,failures))
