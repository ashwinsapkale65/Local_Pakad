extends Control

const Art=preload("res://scripts/environment/art.gd")
const FACE=preload("res://assets/ui/fonts/Lilita.ttf")
const NAVY=Color("102442")
const INK=Color("132349")
const MILK=Color("fff9e5")
const SUN=Color("ffcd24")
const TEAL=Color("28f1c1")
const CORAL=Color("fa5036")
const PANEL=Color("0e2044ee")
const LIGHT=Color("bcd8ed")
const DARK=Color("0d183f")
const SPECIALS={"umbrella":"UMBRELLA","smart":"SMART COMMUTER","chai":"CUTTING CHAI","pav":"VADA PAV","ride":"AUTO RIDE","focus":"FOCUS MODE","time":"+5 SEC"}
var game
const Director=preload("res://scripts/managers/difficulty.gd")
var profile=preload("res://scripts/managers/save.gd").new()
var dialogue=preload("res://scripts/managers/dialogue.gd").new()
var popup=""
var audio_page=0
var new_best=false
var ending_line=""
var record_line=""
var context_seen={}
var save_issue=false
var best=0
var wallet=0
var language=0
var settings=false
var target=""
var buttons={}
var cards={}
var lines={}
var speech=""
var duration=0.0
var toast=""
var tint=0.0
var sparks=[]
var dust_time=0.0
var ui_time=0.0
var sound
var pressed_id=-5
var fov_idx=1
var preview_names=["ARJUN","MEERA","SAHIL","DEV"]
var test_mode=false

func setup(owner_game,audio):
	game=owner_game
	sound=audio
	lines=dialogue.lines
	test_mode="--test" in OS.get_cmdline_user_args()
	profile.read_only=test_mode
	if not test_mode: profile.read()
	var p=profile.data
	game.mode_id=p.mode
	best=p.best[p.mode]
	wallet=p.wallet
	language=p.language
	fov_idx=p.fov
	sound.enabled=p.audio
	sound.voice.language=p.speech_lang
	sound.voice.captions=p.caption_lang
	sound.voice.text_size=p.caption_size
	sound.voice.visible_text=p.captions
	sound.voice.quiet=p.quiet
	sound.voice.muted_chat=p.mute_chat
	sound.volumes=p.volumes
	game.city.quality(p.quality)
	game.city.weather.detail=p.effects
	game.selection=p.ranks[p.mode]
	game.forced_weather=p.weather
	game.forced_flow=p.flow
	game.preview=p.preview
	game.completed=p.completed
	game.history=p.history
	game.cam.reduced=p.reduced
	game.cam.base_fov=[64,69,75][fov_idx]

func save():
	var p=profile.data
	p.mode=game.mode_id
	p.preview=game.preview
	p.language=language
	p.quality=game.city.level
	p.effects=game.city.weather.detail
	p.fov=fov_idx
	p.audio=sound.enabled
	p.speech_lang=sound.voice.language
	p.caption_lang=sound.voice.captions
	p.caption_size=sound.voice.text_size
	p.captions=sound.voice.visible_text
	p.quiet=sound.voice.quiet
	p.mute_chat=sound.voice.muted_chat
	p.volumes=sound.volumes
	p.rank=game.selection
	p.ranks[p.mode]=game.selection
	p.flow=game.forced_flow
	p.weather=game.forced_weather
	p.reduced=game.cam.reduced
	save_issue=not profile.write()

func say(key,seconds=2.05):
	var value=dialogue.choose(key,language,ui_time,key in ["start","train","board","bridge"])
	if value!="":
		speech=value
		duration=seconds

func begin(play):
	context_seen.clear()
	popup=""
	settings=false
	target=""
	sparks.clear()
	toast=""
	duration=0
	tint=0
	if play: say("start")

func collect(kind):
	if kind=="coin":
		burst(13,SUN)
	else:
		toast=SPECIALS[kind]
		duration=1.48
		speech=""
		if kind=="chai": say("chai")
		burst(22,TEAL)

func burst(n,c):
	n=mini(n,[6,12,22][game.city.level])
	var p=game.cam.unproject_position(game.hero.global_position+Vector3.UP)
	for i in n:
		var a=TAU*i/n
		sparks.append([p,Vector2(cos(a),sin(a))*randf_range(150,372),.421,c,0])

func finish(won):
	new_best=false if game.story.live else profile.record(game.rush,won,game.mode_id)
	game.completed=profile.data.completed
	wallet=profile.data.wallet
	best=profile.data.best[game.mode_id]
	ending_line=dialogue.choose("won" if won else "late",language,ui_time,true)
	record_line=dialogue.choose("record",language,ui_time,true) if new_best else ""
	save()
	if won:
		for i in [43,82,126][game.city.level]:
			sparks.append([Vector2(randf_range(0,720),randf_range(-560,-10)),Vector2(randf_range(-137,137),randf_range(140,460)),3.61,[SUN,TEAL,CORAL,Color("fffbed"),Color("ad64ff")][i%5],1])

func _process(delta):
	if not game: return
	if game.mode!="paused": ui_time+=delta
	if game.mode!="paused":
		duration-=delta
		if duration<=0:
			toast=""
			if game.mode=="run":
				var r=game.rush
				for tag in ["urgent","tired","rain","crowd"]:
					if context_seen.has(tag): continue
					if (tag=="urgent" and r.remaining<=10) or (tag=="tired" and r.stamina<18) or (tag=="rain" and r.wet) or (tag=="crowd" and r.plan.flow==2 and r.distance>64):
						context_seen[tag]=true
						say(tag)
						break
		tint=maxf(0,tint-delta)
		if game.mode=="run" and game.rush.state in ["run","jog","sprint"] and game.rush.ride==0 and not game.city.low:
			dust_time-=delta
			if dust_time<=0:
				dust_time=.048
				var p=game.cam.unproject_position(game.hero.position)
				sparks.append([p+Vector2(randf_range(-31,31),-13),Vector2(randf_range(-101,101),118),.312,Color("fbdeb5"),2])
		for i in range(sparks.size()-1,-1,-1):
			var fx=sparks[i]
			fx[0]+=fx[1]*delta
			fx[1].y+=delta*(127 if fx[4]==1 else 500)
			fx[2]-=delta
			if fx[2]<0: sparks.remove_at(i)
	queue_redraw()

func _input(ev):
	if not game: return
	if ev is InputEventKey and ev.pressed and (settings or popup!=""):
		if ev.keycode==KEY_ESCAPE:
			popup=""
			settings=false
			save()
		get_viewport().set_input_as_handled()
		return
	if not (ev is InputEventScreenTouch or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT)): return
	var id=ev.index if ev is InputEventScreenTouch else -1
	if ev.pressed:
		for key in buttons:
			if buttons[key].has_point(ev.position):
				if target=="":
					target=key
					pressed_id=id
					if key=="sprint": game.held=true
				get_viewport().set_input_as_handled()
				return
	elif id==pressed_id and target!="":
		var key=target
		target=""
		pressed_id=-5
		if key=="sprint": game.held=false
		elif buttons.has(key) and buttons[key].grow(16).has_point(ev.position): activate(key)
		get_viewport().set_input_as_handled()

func activate(k):
	sound.play_effect("tap")
	if k.begins_with("life_"):
		game.story.input(k.trim_prefix("life_"))
		return
	if k=="home" and game.story.live:
		game.story.leave()
		return
	if k.begins_with("volume"):
		var channel=int(k.right(1))
		sound.volumes[channel]=(int(sound.volumes[channel]/20)*20+20)%120
	elif k in ["mode0","mode1","mode2"]:
		if game.mode!="menu": game.reset("menu")
		game.mode_id=int(k.right(1))
		game.selection=profile.data.ranks[game.mode_id]
		best=profile.data.best[game.mode_id]
		popup="modes"
		game.preview_weather()
	match k:
		"modes","records": popup=k
		"rank": game.selection=(game.selection+1)%4
		"display": audio_page=0
		"audio_page": audio_page=1
		"voice_page": audio_page=2
		"speech_lang": sound.voice.language=(sound.voice.language+1)%3
		"caption_lang": sound.voice.captions=(sound.voice.captions+1)%3
		"caption_size": sound.voice.text_size=(sound.voice.text_size+1)%3
		"captions": sound.voice.visible_text=not sound.voice.visible_text
		"quiet": sound.voice.quiet=not sound.voice.quiet
		"mute_chat": sound.voice.muted_chat=not sound.voice.muted_chat
		"intros": profile.data.intros=not profile.data.intros
		"skip": game.reset()
		"motion": game.cam.reduced=not game.cam.reduced
		"flow":
			game.forced_flow=(game.forced_flow+2)%6-1
			game.preview_weather()
		"fx": game.city.weather.detail=(game.city.weather.detail+1)%3
		"weather":
			game.forced_weather=(game.forced_weather+2)%7-1
			game.preview_weather()
		"play": game.start_journey()
		"home": game.reset("menu")
		"pause": game.pause_game()
		"next": game.choose(1)
		"prev": game.choose(-1)
		"settings": settings=true
		"back":
			settings=false
			audio_page=0
			popup=""
		"gfx": game.city.quality((game.city.level+1)%3)
		"sound": sound.enabled=not sound.enabled
		"lang": language=1-language
		"fov":
			fov_idx=(fov_idx+1)%3
			game.cam.base_fov=[64,69,75][fov_idx]
	save()
	queue_redraw()

func pill(x,y,w,h,color,r=24,edge=0,stroke=INK):
	var key=[color,r,edge,stroke]
	if not cards.has(key):
		var style=StyleBoxFlat.new()
		style.bg_color=color
		style.set_corner_radius_all(r)
		style.border_color=stroke
		style.set_border_width_all(edge)
		cards[key]=style
	draw_style_box(cards[key],Rect2(x,y,w,h))

func text_at(msg,x,y,size,color=MILK,edge=0,outline=INK,font=FACE,limit=704):
	var fs=size
	var width=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if width>limit:
		fs=floori(fs*limit/width)
		width=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var origin=Vector2(roundf(x-width/2),roundf(y+(font.get_ascent(fs)-font.get_descent(fs))*.5))
	if edge>0: draw_string_outline(font,origin,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,edge,outline)
	draw_string(font,origin,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)

func poly(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)

func icon(key,x,y,k=1.0,c=MILK):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*k)
	match key:
		"coin":
			draw_circle(Vector2(0,2),21,Color("c47118"))
			draw_circle(Vector2.ZERO,20,SUN)
			draw_circle(Vector2.ZERO,15,Color("f29410"))
			draw_circle(Vector2(0,2),13,Color("ffbb19"))
			poly([Vector2(0,-11),Vector2(8,0),Vector2(0,11),Vector2(-8,0)],MILK)
		"pause":
			for i in [-1,1]: pill(i*10-6,-17,12,34,c,4)
		"settings":
			for i in 8:
				var v=Vector2.from_angle(i*PI/4)
				draw_line(v*14,v*23,c,9,true)
			draw_circle(Vector2.ZERO,18,c)
			draw_circle(Vector2.ZERO,8,INK)
		"prev","next":
			var s=-1 if key=="prev" else 1
			draw_polyline(PackedVector2Array([Vector2(-7*s,-17),Vector2(10*s,0),Vector2(-7*s,17)]),c,9,true)
		"home":
			poly([Vector2(-24,0),Vector2(0,-22),Vector2(24,0),Vector2(17,0),Vector2(17,18),Vector2(-17,18),Vector2(-17,0)],c)
			pill(-5,3,10,16,INK,2)
		"play": poly([Vector2(-13,-21),Vector2(22,0),Vector2(-13,21)],c)
		"bolt": poly([Vector2(0,-25),Vector2(17,-25),Vector2(5,-5),Vector2(18,-5),Vector2(-10,26),Vector2(-4,4),Vector2(-17,4)],c)
		"train":
			pill(-18,-21,36,37,c,8)
			pill(-14,-13,28,14,NAVY,3)
			for s in [-1,1]:
				draw_circle(Vector2(10*s,8),3,NAVY)
				draw_line(Vector2(8*s,14),Vector2(14*s,21),c,4,true)
		"cup":
			draw_arc(Vector2(0,-9),17,0,PI,24,c,5,true)
			pill(-12,-16,24,25,c,10)
			pill(-3,5,6,12,c,1)
			pill(-12,14,24,6,c,3)
	draw_set_transform(Vector2.ZERO)

func round_btn(key,x,y,r=38):
	buttons[key]=Rect2(x-r-4,y-r-4,2*r+8,2*r+8)
	draw_circle(Vector2(x,y+4),r+2,DARK)
	draw_circle(Vector2(x,y),r,TEAL if target==key else MILK)
	draw_circle(Vector2(x,y),r-4,INK)
	icon(key,x,y,.94)

func action_btn(key,title,y,w=408):
	var x=(720-w)*.5
	buttons[key]=Rect2(x,y,w,104)
	var push=7 if target==key else 0
	pill(x-5,y-5,w+10,122,DARK,56)
	pill(x,y+7,w,103,Color("ef7115"),51)
	pill(x,y+push,w,99,SUN,50,4,MILK)
	pill(x+35,y+11+push,w-70,6,Color("ffe678"),3)
	icon("play",x+59,y+49+push,.95,INK)
	text_at(title,388,y+47+push,61,INK,0,INK,FACE,w-133)

func logo(y):
	draw_set_transform(Vector2(360,y+sin(ui_time*2.7)*5),-.073,Vector2.ONE*(1+.009*sin(ui_time*3)))
	for s in [-1,1]:
		for i in 3:
			draw_line(Vector2(s*161,-51+i*21),Vector2(s*(268-i*19),-51+i*21),INK,18,true)
			draw_line(Vector2(s*161,-53+i*21),Vector2(s*(263-i*19),-53+i*21),SUN,8,true)
	for layer in [2,1,0]:
		text_at("LOCAL",0,-65+layer*7,122,[MILK,Color("74d4eb"),INK][layer],[1,9,21][layer],INK)
		text_at("PAKAD!",0,37+layer*7,148,[SUN,Color("ee6624"),INK][layer],[1,9,21][layer],INK)
	pill(-139,101,278,59,INK,26)
	pill(-134,99,268,53,CORAL,25,3,MILK)
	text_at("लोकल पकड!",0,128,39,MILK,0,INK,Art.font())
	draw_set_transform(Vector2.ZERO)

func menu():
	buttons.records=Rect2(27,26,183,77)
	pill(27,31,183,60,PANEL,30)
	icon("cup",62,60,1,SUN)
	text_at("BEST",125,49,19,LIGHT)
	text_at(str(best),126,73,27)
	pill(432,31,159,60,PANEL,30)
	icon("coin",467,60)
	text_at(str(wallet),535,60,29)
	round_btn("settings",652,61,35)
	logo(215)
	text_at("Every Second Matters, Mumbaikar!",360,397,29,MILK,7)
	round_btn("prev",122,720,41)
	round_btn("next",598,720,41)
	pill(261,934,198,51,PANEL,26)
	text_at(preview_names[game.preview],360,959,31)
	action_btn("play","PLAY",1012,410)
	chip("modes",Director.MODES[game.mode_id].to_upper()+"  ›",39,1155,309,70,INK,TEAL,28)
	chip("life_open","STORY MODE   ›",365,1155,316,70,TEAL,INK,32)
	text_at("KOPAR KHAIRANE   •   "+Director.NAMES[game.selection].to_upper(),360,1250,22,MILK,5)


func run_ui():
	var r=game.rush
	if not game.cam.reduced and (r.sprint or r.ride>0 or r.boost>0):
		for i in 22:
			var p=Vector2(360,518)
			var n=Vector2.from_angle(i*2.399)
			var offset=294+fmod(i*111+ui_time*627,569)
			draw_line(p+n*offset,p+n*(offset+104),Color(1,1,.88,.44),4,true)
	if r.focus>0: draw_rect(Rect2(0,0,720,1280),Color(.1,.68,.98,.145))
	if tint>0: draw_rect(Rect2(0,0,720,1280),Color(1,.16,.04,tint))
	pill(24,28,315,107,PANEL,30)
	icon("train",68,71,1.12,SUN)
	text_at(game.city.train.schedule.destination,168,64,38,MILK,0,INK,FACE,128)
	pill(240,46,77,39,TEAL,12)
	text_at("PF %d"%r.station.platform,279,65,24,INK)
	text_at("%d m LEFT"%ceili(r.END-r.distance),111,108,25,LIGHT)
	pill(196,103,119,9,Color("3d567b"),5)
	pill(196,103,maxf(9,119*r.distance/r.END),9,SUN,5)
	pill(353,28,240,107,PANEL,29)
	text_at("%06d"%r.score,473,61,40)
	icon("coin",435,106,.835)
	text_at(str(r.coins),496,105,30,SUN)
	round_btn("pause",655,72,36)
	pill(258,151,204,74,INK,37,4,SUN if r.remaining>10 else CORAL)
	text_at(game.city.train.schedule.display+"  LOCAL",579,188,24,MILK,6)
	if r.plan.events.active.get("id","")=="last":
		draw_arc(Vector2(360,187),105,0,TAU,48,Color(1,.22,.04,.55+.4*sin(ui_time*8)),6,true)
	var t=ceili(r.remaining)
	text_at("%02d:%02d"%[t/60,t%60],360,187,52,MILK if t>10 else Color("ff785f"))
	if r.stats.combo>=2:
		pill(30,160,178,51,PANEL,22)
		text_at("%d COMBO   x%d"%[r.stats.combo,r.stats.multiplier],119,185,23,TEAL)
	for k in r.powers.active:
		if r.powers.on(k):
			var n=0
			for key in r.powers.duration:
				if key==k: break
				if r.powers.on(key): n+=1
			pill(29,1093-55*n,276,47,PANEL,22)
			text_at("%s    %.1f"%[SPECIALS[k],r.powers.active[k]],167,1116-55*n,24,SUN)
	if r.distance>5 and r.distance<44: text_at("40 COINS   +300",178,1129,24,SUN,6)
	if duration>0 and not showing_caption():
		if speech!="" and (sound.voice.visible_text or not r.plan.events.active.is_empty()):
			pill(85,249,550,62,PANEL,31)
			text_at(speech,360,280,34,MILK,0,INK,Art.font(),520)
		if toast!="": text_at(toast,360,349,41,SUN,8)
	var nav=r.station.navigation_lane(r.distance)
	var hint="LEFT LANE   <<" if nav==-1 else "RIGHT LANE   >>"
	if r.station.request=="valid": hint="PASS VERIFIED"
	elif nav==-1 and not r.station.paid and r.station.forgotten: hint="TICKET   •   WAIT ON LEFT"
	elif r.station.request=="wrong": hint="WRONG PLATFORM   •   "+hint
	elif r.station.request=="wait": hint="WAIT FOR OPEN DOORS"
	elif nav!=9 and r.distance<393: hint="PF %d   •   "%r.station.platform+hint
	elif nav==9 or r.lane==nav: hint=""
	if r.traffic_hold: hint="WAIT   •   RED SIGNAL"
	if hint!="": text_at(hint,360,1034,36,TEAL,7)
	pill(27,1164,385,76,PANEL,38)
	icon("bolt",72,1203,.983,SUN)
	pill(107,1190,273,26,Color("405373"),13)
	if r.stamina>1: pill(107,1190,r.stamina*2.73,26,CORAL if r.tired else TEAL,13)
	buttons.sprint=Rect2(512,1054,184,193)
	draw_circle(Vector2(607,1157),88,INK)
	draw_circle(Vector2(607,1151),81,MILK)
	draw_circle(Vector2(607,1151),76,Color("ed8417"))
	draw_circle(Vector2(607,1146),71,TEAL if r.sprint else SUN)
	icon("bolt",605,1127,1.464,INK)
	text_at("SPRINT",607,1186,29,INK)

func chip(key,title,x,y,w,h=64,fill=TEAL,fg=INK,fs=29):
	buttons[key]=Rect2(x,y,w,h)
	pill(x,y+4,w,h,DARK,24)
	pill(x,y,w,h,MILK if target==key else fill,24)
	text_at(title,x+w*.5,y+h*.5,fs,fg,0,INK,FACE,w-24)

func mode_panel():
	buttons.clear()
	draw_rect(Rect2(0,0,720,1280),Color("071534aa"))
	pill(41,157,638,966,INK,47,4,MILK)
	text_at("CHOOSE YOUR RUN",360,241,52,SUN)
	var detail=["Beat the clock to Thane","More commuters and surprise events","Wet roads and umbrella pickups"]
	for j in 3:
		var y=314+161*j
		var selected=game.mode_id==j
		buttons["mode"+str(j)]=Rect2(80,y,560,143)
		pill(80,y,560,143,TEAL if selected else Color("284569"),27)
		text_at(Director.MODES[j].to_upper(),360,y+34,36,INK if selected else MILK)
		text_at(detail[j],360,y+78,25,INK if selected else LIGHT)
		text_at("BEST    %d"%profile.data.best[j],360,y+111,24,INK if selected else SUN)
	text_at("DIFFICULTY",360,838,24,LIGHT)
	chip("rank",Director.NAMES[game.selection]+"   ›",122,863,476,70)
	chip("records","RECORDS",83,993,251,74,Color("344f77"),MILK)
	chip("back","DONE",359,993,272,74,SUN)

func records_panel():
	buttons.clear()
	draw_rect(Rect2(0,0,720,1280),Color("071534aa"))
	pill(50,174,620,924,INK,44,4,MILK)
	text_at("MY RECORDS",360,254,62,SUN)
	var v=profile.data
	var names=["Journeys","Caught","Missed","Best time","Best combo","Coins"]
	var values=[v.completed,v.caught,v.missed,"%.1fs"%v.fastest if v.fastest>0 else "–",v.combo,v.wallet]
	for i in 6:
		var x=216+288*(i%2)
		var y=363+119*(i/2)
		text_at(names[i],x,y,27,LIGHT)
		text_at(str(values[i]),x,y+44,47,TEAL)
	for j in 3:
		text_at(Director.MODES[j],282,757+j*63,28)
		text_at(str(v.best[j]),544,757+j*63,32,SUN)
	chip("back","DONE",184,953,352,78,SUN)

func settings_panel():
	pill(41,129,638,1011,INK,46,4,MILK)
	text_at(["SETTINGS","VOLUMES","VOICES"][audio_page],360,204,59,SUN)
	var w=game.city.weather
	var rows=[
		["gfx","Graphics",["Low","Medium","High"][game.city.level]],
		["lang","Dialogue",["मराठी","English"][language]],
		["fov","Field of view",["64°","69°","75°"][fov_idx]],
		["motion","Camera","Steady" if game.cam.reduced else "Dynamic"],
		["flow","Crowds","Auto" if game.forced_flow<0 else game.city.crowd.data.flows[game.forced_flow][0]],
		["weather","Weather","Auto" if game.forced_weather<0 else w.NAMES[game.forced_weather]],
		["fx","Rain detail",["Low","Medium","High"][w.detail]],
		["sound","Audio","On" if sound.enabled else "Off"]]
	if audio_page==1:
		rows=[]
		var names=["Master","Music","Effects","Station PA","Ambience","Characters","Conversations"]
		for i in [0,1,5,3,6,4,2]:
			rows.append(["volume"+str(i),names[i],str(sound.volumes[i])+"%"])
		text_at("Tap a level to change it in 20% steps.",360,892,26,LIGHT)
	if audio_page==2:
		var voice=sound.voice
		var languages=["मराठी","English","हिन्दी"]
		rows=[
			["speech_lang","Speech",languages[voice.language]],
			["caption_lang","Subtitle text",languages[voice.captions]],
			["captions","Subtitles","On" if voice.visible_text else "Off"],
			["caption_size","Text size",["Small","Medium","Large"][voice.text_size]],
			["quiet","Dialogue","Less often" if voice.quiet else "Normal"],
			["mute_chat","Conversations","Muted" if voice.muted_chat else "On"],
			["intros","Home scene","Play" if profile.data.intros else "Skip"]]
		text_at("Voice clips play offline.",360,890,27,LIGHT)
	for j in rows.size():
		var item=rows[j]
		var y=321+j*82
		buttons[item[0]]=Rect2(73,y-36,574,72)
		text_at(item[1],216,y,32,MILK,0,INK,FACE,284)
		pill(365,y-30,263,60,TEAL,24)
		text_at(item[2],496,y,32,INK,0,INK,Art.font(),234)
	for j in 3:
		chip(["display","audio_page","voice_page"][j],["DISPLAY","VOLUMES","VOICES"][j],72+j*195,952,185,58,TEAL if audio_page==j else Color("344f77"),INK if audio_page==j else MILK,25)
	chip("back","DONE",226,1033,268,68,SUN)

func modal():
	buttons.clear()
	draw_rect(Rect2(0,0,720,1280),Color("071534a8"))
	if settings:
		settings_panel()
		return
	pill(62,267,596,736,INK,51,5,MILK)
	text_at("PAUSED",360,357,68,SUN)
	text_at("Swipe or use the arrow keys",360,463,34)
	text_at("Left / Right     Change lanes",360,541,30,LIGHT)
	text_at("Up     Jump       Down     Slide",360,601,30,LIGHT)
	text_at("Hold Shift or SPRINT to boost",360,661,30,LIGHT)
	text_at("PF 1 on the left   •   PF 2 on the right",360,735,28,TEAL)
	action_btn("pause","RESUME",816)
	round_btn("home",118,945,34)

func results():
	var won=game.passed
	if game.age<(.98 if won else .74): return
	var r=game.rush
	var a=r.stats
	draw_set_transform(Vector2(0,-90*(1-smoothstep(.74,1.27,game.age))))
	text_at("CAUGHT IT!" if won else "MISSED IT!",360,106,84,SUN if won else Color("ff7454"),13)
	pill(56,171,608,67,PANEL,31)
	text_at(ending_line,360,205,36,MILK,0,INK,Art.font(),557)
	text_at(a.rating.to_upper(),360,283,39,TEAL,8)
	if new_best: text_at(record_line,360,343,30,SUN,6,INK,Art.font(),600)
	draw_set_transform(Vector2.ZERO)
	var offset=151*(1-smoothstep(.83,1.33,game.age))
	draw_set_transform(Vector2(0,offset))
	pill(38,691,644,555,INK,38)
	pill(43,687,634,548,MILK,35)
	pill(43,687,634,62,TEAL if won else SUN,31)
	text_at("%s   /   PF %d       •       BEST %d"%[game.city.train.schedule.destination,r.station.platform,best],360,718,30,INK,0,INK,FACE,570)
	var labels=["SCORE","TIME TAKEN","LEFT","COINS","MAX COMBO","AVOIDED","ACCURACY","ROUTE","STAMINA"]
	var values=[str(r.score),"%.1fs"%r.journey_time,"%.1fs"%r.remaining,"+%d"%r.coins,str(a.maximum),str(a.avoided),str(a.accuracy)+"%",str(a.efficiency)+"%",str(roundi(r.stamina))+"%"]
	for j in 9:
		var x=161+(j%3)*199
		var y=778+76*(j/3)
		text_at(labels[j],x,y,20,Color("496882"))
		text_at(values[j],x,y+32,36,INK)
	var names=[]
	for e in r.plan.events.selected:
		if e.id in r.plan.events.encountered: names.append(e.name)
	text_at("  •  ".join(names) if names else "No disruptions",360,1001,22,Color("45648b"),0,INK,FACE,590)
	text_at("SEED  %d     /     %s"%( [r.plan.seed_value,Director.MODES[game.mode_id].to_upper()] ),360,1038,20,INK)
	if game.story.live:
		chip("life_menu","SAVE & EXIT",64,1071,590,56,Color("294766"),MILK,24)
		chip("life_resume","CONTINUE",133,1140,454,73,SUN,INK,40)
		draw_set_transform(Vector2.ZERO)
		return
	chip("home","HOME",64,1071,142,56,Color("294766"),MILK,24)
	chip("records","RECORDS",217,1071,211,56,Color("294766"),MILK,24)
	chip("modes","CHANGE MODE",439,1071,216,56,Color("294766"),MILK,23)
	chip("play","REPLAY" if won else "RETRY",133,1140,454,73,SUN,INK,40)
	draw_set_transform(Vector2.ZERO)

func showing_caption():
	return sound.voice.visible_text and not sound.voice.current.is_empty()

func subtitles():
	var v=sound.voice
	var line=v.current
	var lang=v.LANG[v.captions]
	var who=v.cast[line.character]
	var label=who.name[lang]
	if line.character in ["man","woman"]: label=preview_names[game.preview].capitalize()
	if line.trigger=="boss": label="☎  "+label if Art.FONT.has_char(9742) else label
	var size=[27,32,38][v.text_size]
	var font=Art.font()
	var words=line.get(lang,line.mr).split(" ")
	var wrapped=[]
	var part=""
	for word in words:
		var longer=(part+" "+word).strip_edges()
		if part!="" and font.get_string_size(longer,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>548:
			wrapped.append(part)
			part=word
		else: part=longer
	wrapped.append(part)
	var h=59+wrapped.size()*(size+9)
	var y=172 if game.mode=="life" else 255 if game.mode=="run" else (1063-h if game.mode=="intro" else 404)
	var accent=Color(who.subtitle.colour)
	pill(57,y,606,h,Color("081930f2"),23,2,Color("344d71"))
	pill(72,y+16,6,h-32,accent,3)
	if who.subtitle.show_name: text_at(label,360,y+26,24,accent,0,INK,font,540)
	for j in wrapped.size():
		text_at(wrapped[j],360,y+53+(size+9)*(.5+j),size,MILK,0,INK,font,549)

func intro_panel():
	pill(184,82,352,66,INK,33)
	text_at("KOPAR KHAIRANE",360,115,33,SUN)
	text_at("सकाळची लगबग",360,193,49,MILK,6,INK,Art.font())
	chip("skip","SKIP   ›",481,1150,185,64,PANEL,MILK)

func _draw():
	if not game: return
	buttons.clear()
	if game.mode=="life":
		game.story.panel.draw()
		if showing_caption(): subtitles()
		if save_issue: text_at("Save unavailable",360,184,30,CORAL,5)
		return
	if game.rush and game.mode in ["run","menu"]: game.city.weather.rain_draw(self,ui_time,game.rush.distance,game.city.level)
	for fx in sparks:
		var c=fx[3]
		c.a=clampf(fx[2]*4,0,1)
		if fx[4]==2:
			c.a*=.4
			draw_circle(fx[0],8+(.31-fx[2])*32,c)
		else:
			draw_set_transform(fx[0],fx[2]*6+fx[0].x*.036)
			draw_rect(Rect2(-5,-9,10,18),c)
			draw_set_transform(Vector2.ZERO)
	match game.mode:
		"menu": menu()
		"intro": intro_panel()
		"run": run_ui()
		"paused": modal()
		_: results()
	if game.mode not in ["paused","menu"] and showing_caption(): subtitles()
	if settings: modal()
	elif popup=="modes": mode_panel()
	elif popup=="records": records_panel()
	if save_issue: text_at("Save unavailable",360,106,30,CORAL,5)
