extends SceneTree
# Render a real-time commute. No accelerated audio clock.
var game
var mic=AudioEffectCapture.new()
var played=[]
var capture=""
var started=false
var fail=0
var seen={}
var max_bytes=0
var high=0
var peak=0.0
var max_duck=0.0
var loss=false
var waiting=0.0
var audio_clip=PackedVector2Array()
var quiet_mix=false

func check(ok,label):
	if not ok:
		print("FAILED ",label)
		fail+=1

func _initialize():
	call_deferred("run")

func run():
	loss="--loss" in OS.get_cmdline_user_args()
	mic.buffer_length=2
	AudioServer.add_bus_effect(0,mic)
	game=load("res://scenes/levels/office_rush.tscn").instantiate()
	root.add_child(game)
	game.hud.profile.read_only=true
	game.audio.voice.began.connect(line)
	game.journey={"seed":839 if loss else 837,"mode":0 if loss else 2,"rank":2,"flow":2,"weather":5 if loss else 4,"platform":2,"force":["signal","delay","pass"] if loss else ["boss","platform","last"]}
	game.mode_id=game.journey.mode
	game.hud.activate("settings")
	game.hud.activate("voice_page")
	await process_frame
	await RenderingServer.frame_post_draw
	if not loss: root.get_texture().get_image().save_png("res://docs/screenshots/voice_settings.png")
	game.hud.activate("back")
	game.audio.voice.rng.seed=420 if loss else 719
	game.hud.test_mode=false
	game.start_journey()
	game.hud.test_mode=true
	started=true

func line(row):
	var v=game.audio.voice
	print("Voice ",row.id," at ",snappedf(game.rush.distance,.1)," ",game.mode)
	check(v.current_path.begins_with("res://assets/audio/voiceovers/mr/") and v.active!=null,row.id)
	played.append(row.trigger)
	seen[row.trigger]=true
	if (not loss or row.trigger in ["miss","delay","safety"]) and row.trigger in ["home","boss","change1","chat","board","miss","safety","delay"]:
		capture="speech_"+row.trigger
	var total=0
	for path in v.order:
		var file=FileAccess.open(path,FileAccess.READ)
		if file: total+=file.get_length()
	max_bytes=maxi(max_bytes,total)
	high=maxi(high,v.cache.size())

func _process(dt):
	if not started: return false
	var v=game.audio.voice
	max_duck=maxf(max_duck,game.audio.duck)
	if mic.get_frames_available()>0:
		var chunk=mic.get_buffer(mic.get_frames_available())
		if not loss and audio_clip.size()<AudioServer.get_mix_rate()*9: audio_clip.append_array(chunk)
		for i in range(0,chunk.size(),16): peak=maxf(peak,absf(chunk[i].x))
	if v.dry.playing and v.space.playing: fail+=1
	if capture!="" and v.age>.4 and DisplayServer.get_name()!="headless":
		root.get_texture().get_image().save_png("res://docs/screenshots/"+capture+".png")
		capture=""
	if game.mode=="intro":
		check(game.rush.distance==0,"intro clock")
	if game.mode=="run" and not loss:
		preload("res://tests/driver.gd").steer(game)
		game.held=fmod(game.rush.elapsed,6)<1.7
	if game.mode in ["late","won"]:
		waiting+=dt
		if waiting>(9 if loss else 22):
			started=false
			check(game.mode==("late" if loss else "won"),"outcome")
			check(seen.has("home") and seen.has("leave") and seen.has("start"),"home sequence")
			check(seen.has("miss") if loss else seen.has("board") and seen.has("change1"),"result calls")
			check(high<=10 and peak>.004 and max_duck>8.5,"mix")
			print("Real time ",game.mode," hits ",game.rush.hits," calls ",played.size()," cached ",high," compressed bytes ",max_bytes," master peak ",peak," duck ",max_duck," failures ",fail)
			if not loss:
				var sample=AudioStreamWAV.new()
				sample.mix_rate=AudioServer.get_mix_rate()
				sample.stereo=false
				sample.format=AudioStreamWAV.FORMAT_16_BITS
				var data=PackedByteArray()
				data.resize(2*audio_clip.size())
				for j in audio_clip.size(): data.encode_s16(j*2,clampi(roundi(audio_clip[j].x*30000),-32768,32767))
				sample.data=data
				sample.save_to_wav("res://.dev/game_mix.wav")
			AudioServer.remove_bus_effect(0,0)
			quit(mini(fail,1))
	return false
