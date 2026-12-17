extends Node3D

const A=preload("res://scripts/environment/art.gd")
const Train=preload("res://scenes/trains/local.tscn")
const SHOPS=["श्री गणेश  •  वडापाव","KONKAN   CHEMIST","अमृततुल्य  चहा","METRO   MOBILE","साई  स्वीट्स","FRESH   MART"]
var train
var sun: DirectionalLight3D
var world: WorldEnvironment
var street=[]
var crowd=preload("res://scripts/managers/crowd.gd").new()
var traffic=preload("res://scripts/managers/traffic.gd").new()
var runner_x=0.0
var wave=""
var station_titles=[]
var signs=[]
var trees=[]
var shops=[]
var gate_boards=[]
var weather=preload("res://scripts/managers/weather.gd").new()
var level=2
var station: Node3D
var platform: Node3D
var low:=false
var elapsed:=0.0
var last_cell:=-100

static func height(d):
	return clampf(minf((d-340.0)*.25,(393.0-d)*.25),0,4)

func _ready():
	light()
	for i in range(-1,20):
		var chunk = A.group(self,Vector3(0,0,-8-16*i))
		street.append(chunk)
		build_block(chunk,i)
		A.batch(chunk)
	build_station()
	for z in [72,162,272,342,414,496,525]:
		for s in [-1,1]:
			for j in range(3):
				var y=14+(z*3+j*7+5*s)%16
				var x=(12+j*7)*s
				A.block(self,Vector3(x,y*.5,-z),Vector3(6,y,7),"8cacc6" if j%2 else "cedae4")
				for k in range(1,y/3):
					A.block(self,Vector3(x,k*3,-z+3.55),Vector3(5,1.5,.1),"6686aa")
	A.block(self,Vector3(0,-1.816,-420),Vector3(144,.412,230),"70aa54")
	for i in range(7):
		for s in [-1,1]:
			var at=Vector3(9.86*s,1.05,-388-i*20)
			A.block(self,at,Vector3(.374,5.564,20),"e3ac78")
			A.block(self,at+Vector3(0,2.746,0),Vector3(.45,.23,20),"da714f")
	A.batch(self)
	A.batch(station)
	A.batch(platform)
	add_child(crowd)
	crowd.populate()
	crowd.reset()
	add_child(traffic)
	advance(0,0)

func redeploy(plan):
	# Reassign the existing bays within each district. Crossings retain their signals.
	var batches={}
	var rng=RandomNumberGenerator.new()
	rng.seed=plan.seed_value
	for j in street.size():
		var d=(j-1)*16+8
		street[j].position.z=-d
		if plan.classic or j in [0,1,6,16,20]: continue
		var k=plan.segment(d)
		if not batches.has(k): batches[k]=[]
		batches[k].append(street[j])
	for slots in batches.values():
		for i in range(slots.size()-1,0,-1):
			var k=rng.randi_range(0,i)
			var prev=slots[i].position.z
			slots[i].position.z=slots[k].position.z
			slots[k].position.z=prev
	last_cell=-999

func light():
	world=WorldEnvironment.new()
	add_child(world)
	var env=Environment.new()
	world.environment=env
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("208cdd")
	sky.sky_horizon_color=Color("68d8ff")
	sky.sky_curve=.34
	sky.ground_horizon_color=Color("b4e7ff")
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c5d9ff")
	env.ambient_light_energy=.58
	env.fog_enabled=true
	env.fog_light_color=Color("b6dcf7")
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=7.0
	env.fog_depth_end=86.0
	env.fog_depth_curve=1.07
	env.fog_density=.96
	env.fog_sky_affect=.18
	env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure=.87
	env.adjustment_enabled=true
	env.adjustment_saturation=1.23
	env.adjustment_contrast=1.07
	sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-61,-26,0)
	sun.light_color=Color("ffe4bc")
	sun.light_energy=1.24
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=43
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_blur=1.5
	sun.shadow_bias=.045
	sun.shadow_normal_bias=1.1
	sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY

func build_block(root,i):
	var asphalt=A.block(root,Vector3(0,-.11,0),Vector3(8,.22,16),"536277",false)
	asphalt.material_override=weather.road
	if i in [5,15]: return
	for s in [-1,1]:
		A.block(root,Vector3(s*5.894,.022,0),Vector3(3.908,.255,16),"d49b7d",false)
		A.block(root,Vector3(s*3.758,.007,0),Vector3(.097,.009,16),"ffc744",false)
		for j in range(16):
			A.block(root,Vector3(s*3.98,.101,7.5-j),Vector3(.268,.237,.999),"212b46" if j%2 else "ffb92a",false)
		if i%4==2:
			for j in range(5):
				A.block(root,Vector3(s*(.395+j*.726),.005,4.9),Vector3(.411,.006,2.712),"f6ead1",false)
		for j in range(4):
			A.block(root,Vector3(s*1.147,.004,5.8-j*4),Vector3(.097,.005,2.18),"fff3d2",false)
		if i==19: continue
		for j in range(2):
			var sty=posmod(i*5+(2 if s<0 else 0)+j*3+(i/3),6)
			var bay=A.model(root,"environments/bay"+str(sty),Vector3(7.447*s,.15,4-8*j),-s*PI/2)
			shops.append(A.signboard(bay,SHOPS[sty],Vector3(0,3.135,.542),6.89,.872))
		var z=5.6 if s==1 else -3.6
		trees.append(A.model(root,"environments/palm" if posmod(i+s,4)<=1 else "environments/tree",Vector3(4.671*s,.15,z),i*.84,.86+posmod(3*i+s,5)*.106))
		if posmod(i+s,3)==1:
			var market=A.model(root,"props/cart" if s<0 else "props/chai_stall",Vector3(s*5.141,.15,z*.25-2),-s*1.04)
			if s>0: A.signboard(market,"कटिंग चहा",Vector3(0,.712,.468),1.537,.467)
		else:
			A.model(root,"vehicles/bike" if s>0 else "vehicles/scooter",Vector3(s*4.596,.15,z*.25-2),-s*.426)
		if (i+s)%4==2: A.model(root,"props/signal",Vector3(4.241*s,.15,6.67))
		if (i+s)%3==0: A.model(root,"vehicles/auto",Vector3(4.919*s,.15,-z*.64),-s*.239)
	if i%2==0: A.model(root,"environments/festival",Vector3(0,0,-2))
	if i%4==1:
		A.block(root,Vector3(0,5.183,0),Vector3(10,.153,.143),"344969")
		for s in [-1,1]: A.block(root,Vector3(s*4.769,2.646,0),Vector3(.154,5.3,.131),"455773")
		A.block(root,Vector3(0,5.311,.18),Vector3(6.816,1.448,.16),"fff4ce")
		A.block(root,Vector3(0,5.311,.276),Vector3(6.694,1.323,.074),"087563")
		A.signboard(root,"STATION   |   रेल्वे स्थानक   ↑",Vector3(0,5.304,.334),6.144,1.034)

func build_station():
	station=A.group(self)
	A.block(station,Vector3(0,-.144,-330),Vector3(59,.288,20),"d7b799")
	A.model(station,"environments/station",Vector3(0,0,-330))
	station_titles.append(A.signboard(station,"कोपरखैरणे    KOPAR KHAIRANE",Vector3(0,5.62,-325.134),11.354,1.643,"201630"))
	for s in [-1,1]:
		A.signboard(station,"तिकीट    TICKETS",Vector3(s*8.258,2.978,-325.57),6.619,.704)
		A.signboard(station,"CENTRAL RAILWAY",Vector3(s*7.912,5.6,-325.155),2.061,.391)
		A.model(station,"environments/tree",Vector3(13.941*s,0,-323))
		A.model(station,"vehicles/bus",Vector3(10.67*s,0,-316),-s*1.41)
		for z in range(0,12):
			A.model(station,"environments/tree",Vector3(s*(10+z%3),-.13,-337-5*z),z,1.64)
	for steps in [340,377]:
		for j in range(32):
			var d=steps+j*.5+.25
			var h=height(d)
			A.block(station,Vector3(0,h-.18,-d),Vector3(7.8,.36,.5),"bdb5a9")
			A.block(station,Vector3(0,h,.202-d),Vector3(7.744,.016,.085),"ffbf2f",false)
	A.block(station,Vector3(0,3.801,-366.5),Vector3(7.8,.398,21),"dbbfa4")
	for s in [-1,1]:
		for i in range(54):
			var h=height(340+i)
			var p=Vector3(s*3.793,h+.517,-340-i)
			A.block(station,p,Vector3(.084,1.24,.084),"195489")
			if i<53:
				var h2=height(341+i)
				for j in [0,.54]:
					var rail=A.block(station,p+Vector3(0,(h2-h)/2+j,-.5),Vector3(.085,.08,1.06),"167fb6")
					rail.rotation.x=atan(h2-h)
	for i in [360,368,376]:
		A.model(station,"environments/shelter",Vector3(0,4,-i))
	indicator(station,Vector3(0,8.1,-359))
	for side in [-1,1]:
		A.block(station,Vector3(1.182*side,.519,-326.8),Vector3(.233,1.068,.996),"197080")
		A.block(station,Vector3(1.182*side,1.073,-326.8),Vector3(.241,.079,.84),"18ffb1")
		for start in [340,377]:
			for j in 17:
				var h=height(start+j)
				A.block(station,Vector3(.63*side,h+.49,-start-j),Vector3(.065,1.16,.071),"254a83")
				if j<16:
					var slope=height(start+j+1)-h
					var bar=A.block(station,Vector3(.63*side,h+1+slope*.5,-start-j-.5),Vector3(.11,.12,1.05),"f19c28")
					bar.rotation.x=atan(slope)
		for d in [338,375]:
			var p=Vector3(2.077*side,height(d)+4.041,-d)
			A.block(station,p+Vector3(0,0,-.048),Vector3(3.777,.902,.128),"172d51")
			var label=A.signboard(station,"",p+Vector3(0,0,.041),3.55,.799)
			gate_boards.append([label,side])
	A.block(station,Vector3(-2.28,.013,-318.7),Vector3(1.94,.032,1.638),"149e98",false)
	A.signboard(station,"PASS    /    TICKETS",Vector3(0,4.215,-325.043),5.93,.681,"163453")
	platform=A.group(self)
	A.block(platform,Vector3(0,-.624,-453),Vector3(8.177,1.247,120),"dcbfa1")
	for s in [-1,1]:
		A.block(platform,Vector3(s*3.463,.016,-453),Vector3(.222,.026,120),"ffbb0c",false)
		A.block(platform,Vector3(s*3.944,.007,-453),Vector3(.222,.023,120),"fcf0d7",false)
		for j in range(60):
			A.block(platform,Vector3(s*2.011,.001,-394-2*j),Vector3(4,.012,.029),"b69277",false)
		for j in range(13):
			var d=398+j*9
			A.model(platform,"environments/tree" if j%2 else "environments/palm",Vector3(s*(11+j%3),-1,-d),j,1.384)
			if j%3==0 and s<0:
				A.model(platform,"props/bench",Vector3(-3.56,0,-d),PI/2)
		A.block(platform,Vector3(s*6,-1.555,-453),Vector3(4,.56,120),"514256")
		for q in [-1,1]:
			A.block(platform,Vector3(s*6+q*.884,-1.191,-453),Vector3(.107,.163,120),"8797a2")
			A.block(platform,Vector3(s*6+q*.391,4.918,-453),Vector3(.034,.034,120),"2b3145")
		for j in range(120):
			A.block(platform,Vector3(s*6,-1.269,-393-j),Vector3(2.331,.106,.241),"6a4a46",false)
	for i in range(8):
		A.block(platform,Vector3(0,7.416,-396-16*i),Vector3(17,.179,.189),"44526a")
		for s in [-1,1]:
			A.block(platform,Vector3(s*8.199,3,-396-16*i),Vector3(.191,9,.191),"44526a")
			A.block(platform,Vector3(s*6,6.231,-396-16*i),Vector3(.071,2.582,.07),"44526a")
	for i in [413,421,429,437,445,453,477,485]:
		A.model(platform,"environments/shelter",Vector3(0,0,-i))
		if i%16==13: indicator(platform,Vector3(0,4.09,-i))
	for i in [401,452,489]:
		A.block(platform,Vector3(-3.411,1.546,-i),Vector3(.132,3.156,.151),"322945")
		A.block(platform,Vector3(-3.411,2.571,-i),Vector3(3.221,1.281,.159),"ffbe21")
		station_titles.append(A.signboard(platform,"कोपरखैरणे\nKOPAR KHAIRANE",Vector3(-3.411,2.571,.099-i),2.926,.622,"151631"))
	train=Train.instantiate()
	platform.add_child(train)
	train.changed.connect(func(_state): crowd.last=-999)
	show_platform(2)

func show_platform(pf):
	for sign_text in signs:
		sign_text.text="%s    %s    •    PF  %d"%[train.schedule.display,train.schedule.destination,pf]
	for board in gate_boards:
		var n=2 if board[1]>0 else 1
		board[0].text=("PF %d   %s"%[n,train.schedule.destination] if pf==n else "PF %d"%n)
		board[0].modulate=Color("2dffbe" if pf==n else "d8dde8")

func indicator(parent,p):
	A.block(parent,p,Vector3(5.401,.863,.16),"152030")
	signs.append(A.signboard(parent,"09:15    THANE    •    PF  2",p+Vector3(0,0,.099),5.06,.696,"ffae25"))
	for s in [-1,1]:
		A.block(parent,p+Vector3(s*2,.689,0),Vector3(.053,.64,.053),"343240")
		A.block(parent,p+Vector3(s*3.265,0,0),Vector3(.855,.883,.161),"1650b5")
		A.signboard(parent,"2" if s>0 else "1",p+Vector3(s*3.265,0,.099),.76,1.12)

func quality(basic):
	level=(0 if basic else 2) if typeof(basic)==TYPE_BOOL else int(basic)
	crowd.quality=level
	crowd.last=-999
	low=level==0
	basic=low
	last_cell=-100
	sun.shadow_enabled=not basic
	sun.directional_shadow_max_distance=43 if level==2 else 24
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if level<2 else Viewport.MSAA_2X

func advance(d,dt):
	elapsed+=dt
	if level>0:
		for tree in trees:
			if not tree.is_visible_in_tree(): continue
			tree.rotation.z=(.019+.021*weather.intensity)*sin(elapsed*1.82+tree.position.z*.415)
		for sign_node in shops:
			if not sign_node.is_visible_in_tree(): continue
			var glow=.5+.5*sin(2*elapsed+sign_node.global_position.z*.38)
			sign_node.modulate=Color("ffdf77").lerp(Color("fffde6"),glow)
	traffic.update(d,dt)
	var cell=floori(d/4)
	if cell!=last_cell:
		last_cell=cell
		for block in street:
			var gap=-block.position.z-d
			block.visible=gap> -20 and gap<(58 if low else 89)
		station.visible=d>231 and d<419
		platform.visible=d>308
	if d>=train.schedule.approach_m: train.called=true
	train.advance(dt)
	wave="exiting_train" if train.phase=="passengers_exiting" else ("boarding_train" if train.phase=="boarding" and train.timer<train.schedule.passenger_seconds else "")
	if wave=="boarding_train" and train.timer<=dt or wave=="" and train.phase=="boarding" and train.timer-dt<train.schedule.passenger_seconds: crowd.last=-999
	crowd.update(d,dt,runner_x,wave)
