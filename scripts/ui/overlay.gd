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
const SPECIALS={"chai":"CUTTING CHAI","pav":"VADA PAV","ride":"AUTO RIDE","focus":"FOCUS MODE","time":"+5 SEC"}
var game
var cfg=ConfigFile.new()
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
	lines=JSON.parse_string(FileAccess.get_file_as_string("res://resources/dialogue.json"))
	test_mode="--test" in OS.get_cmdline_user_args()
	if not test_mode: cfg.load("user://local.cfg")
	best=cfg.get_value("run","best",0)
	wallet=cfg.get_value("run","wallet",0)
	language=cfg.get_value("pref","language",0)
	fov_idx=cfg.get_value("pref","fov",1)
	sound.enabled=cfg.get_value("pref","audio",true)
	game.city.quality(cfg.get_value("pref","low",false))
	game.cam.base_fov=[64,69,75][fov_idx]

func save():
	if test_mode: return
	cfg.set_value("run","best",best)
	cfg.set_value("run","wallet",wallet)
	cfg.set_value("pref","language",language)
	cfg.set_value("pref","low",game.city.low)
	cfg.set_value("pref","fov",fov_idx)
	cfg.set_value("pref","audio",sound.enabled)
	cfg.save("user://local.cfg")

func say(key,seconds=2.05):
	speech=lines[key][language]
	duration=seconds

func begin(play):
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
	var p=game.cam.unproject_position(game.hero.global_position+Vector3.UP)
	for i in n:
		var a=TAU*i/n
		sparks.append([p,Vector2(cos(a),sin(a))*randf_range(150,372),.421,c,0])

func finish(won):
	wallet+=game.rush.coins
	best=maxi(best,game.rush.score)
	save()
	if won:
		for i in 126:
			sparks.append([Vector2(randf_range(0,720),randf_range(-560,-10)),Vector2(randf_range(-137,137),randf_range(140,460)),3.61,[SUN,TEAL,CORAL,Color("fffbed"),Color("ad64ff")][i%5],1])

func _process(delta):
	if not game: return
	ui_time+=delta
	if game.mode!="paused":
		duration-=delta
		if duration<=0: toast=""
		tint=maxf(0,tint-delta)
		if game.mode=="run" and game.rush.state in ["run","sprint"] and game.rush.ride==0 and not game.city.low:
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
	if ev is InputEventKey and ev.pressed and settings:
		if ev.keycode==KEY_ESCAPE:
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
	match k:
		"play": game.reset()
		"home": game.reset("menu")
		"pause": game.pause_game()
		"next": game.choose(1)
		"prev": game.choose(-1)
		"settings": settings=true
		"back": settings=false
		"gfx": game.city.quality(not game.city.low)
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
	text_at("KOPAR KHAIRANE",360,1171,37,MILK,8)
	text_at("OFFICE RUSH",360,1211,28,SUN,6)

func run_ui():
	var r=game.rush
	if r.sprint or r.ride>0 or r.boost>0:
		for i in 22:
			var p=Vector2(360,518)
			var n=Vector2.from_angle(i*2.399)
			var offset=294+fmod(i*111+ui_time*627,569)
			draw_line(p+n*offset,p+n*(offset+104),Color(1,1,.88,.44),4,true)
	if r.focus>0: draw_rect(Rect2(0,0,720,1280),Color(.1,.68,.98,.145))
	if tint>0: draw_rect(Rect2(0,0,720,1280),Color(1,.16,.04,tint))
	pill(24,28,315,107,PANEL,30)
	icon("train",68,71,1.12,SUN)
	text_at("THANE",168,64,38)
	pill(240,46,77,39,TEAL,12)
	text_at("PF 2",279,65,24,INK)
	text_at("%d m LEFT"%ceili(r.END-r.distance),111,108,25,LIGHT)
	pill(196,103,119,9,Color("3d567b"),5)
	pill(196,103,maxf(9,119*r.distance/r.END),9,SUN,5)
	pill(353,28,240,107,PANEL,29)
	text_at("%06d"%r.score,473,61,40)
	icon("coin",435,106,.835)
	text_at(str(r.coins),496,105,30,SUN)
	round_btn("pause",655,72,36)
	pill(258,151,204,74,INK,37,4,SUN if r.remaining>10 else CORAL)
	var t=ceili(r.remaining)
	text_at("%02d:%02d"%[t/60,t%60],360,187,52,MILK if t>10 else Color("ff785f"))
	if duration>0:
		if speech!="":
			pill(85,249,550,62,PANEL,31)
			text_at(speech,360,280,34,MILK,0,INK,Art.font(),520)
		if toast!="": text_at(toast,360,349,41,SUN,8)
	if r.distance>446 and r.lane!=1: text_at("RIGHT LANE   >>",360,1037,39,TEAL,7)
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

func modal():
	buttons.clear()
	draw_rect(Rect2(0,0,720,1280),Color("071534a8"))
	pill(62,267,596,736,INK,51,5,MILK)
	text_at("SETTINGS" if settings else "PAUSED",360,357,68,SUN)
	if settings:
		var opts=[["sound","Sound","ON" if sound.enabled else "OFF"],["gfx","Graphics","LOW" if game.city.low else "HIGH"],["lang","Dialogue",["मराठी","English"][language]],["fov","Field of view",["64°","69°","75°"][fov_idx]]]
		for j in 4:
			var item=opts[j]
			var y=471+j*86
			buttons[item[0]]=Rect2(93,y-39,533,78)
			text_at(item[1],232,y,34)
			pill(373,y-32,223,64,TEAL,27)
			text_at(item[2],484,y,34,INK,0,INK,Art.font())
		action_btn("back","DONE",844)
	else:
		text_at("Swipe or use the arrow keys",360,463,34)
		text_at("Left / Right     Change lanes",360,545,30,LIGHT)
		text_at("Up     Jump       Down     Slide",360,603,30,LIGHT)
		text_at("Hold Shift or SPRINT to boost",360,661,30,LIGHT)
		text_at("Board on the right at Platform 2",360,735,30,TEAL)
		action_btn("pause","RESUME",816)
		round_btn("home",118,945,34)

func results():
	var won=game.passed
	if game.age<(.98 if won else .74): return
	text_at("CAUGHT IT!" if won else "MISSED IT!",360,169,95,SUN if won else Color("ff7454"),14)
	pill(66,244,588,72,PANEL,30)
	text_at(lines["won" if won else "late"][language],360,281,38,MILK,0,INK,Art.font(),557)
	pill(62,795,596,407,INK,44)
	pill(67,789,586,399,MILK,41)
	pill(67,789,586,68,TEAL if won else SUN,33)
	text_at("THANE     /     PLATFORM 2",360,823,32,INK)
	for i in 22: draw_line(Vector2(98+i*24,996),Vector2(110+i*24,996),Color("91a3b4"),3)
	for i in 3:
		var x=186+174*i
		text_at(["SCORE","COINS","TIME"][i],x,898,26,Color("416280"))
		text_at([str(game.rush.score),"+%d"%game.rush.coins,"%.1fs"%game.rush.remaining][i],x,946,46,INK)
	action_btn("play","REPLAY" if won else "RETRY",1035,355)
	round_btn("home",141,1089,35)

func _draw():
	if not game: return
	buttons.clear()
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
		"run": run_ui()
		"paused": modal()
		_: results()
	if settings: modal()
