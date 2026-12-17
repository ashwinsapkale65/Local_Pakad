extends Node3D

# All bind axes are parallel. Local pose targets blend over the previous state.
var skin: Node3D
var skeleton: Skeleton3D
var joints = {}
var phase := 0.0
var motion := "idle"
var age := 0.0
var shift := 0.0
var outfit := "arjun"
var active := true
var cadence:=13.4
var stride:=.82
var gait
var phone
var gait_level:=1.0

func enable_player():
	gait=preload("res://scripts/player/gait.gd").new()
	add_child(gait)
	gait.setup()
	phone=MeshInstance3D.new()
	phone.mesh=BoxMesh.new()
	phone.mesh.size=Vector3(.099,.184,.016)
	phone.material_override=StandardMaterial3D.new()
	phone.material_override.albedo_color=Color("122037")
	add_child(phone)
	phone.hide()

func _ready():
	skin = load("res://assets/characters/%s.glb" % outfit).instantiate()
	add_child(skin)
	skeleton = skin.find_children("*", "Skeleton3D", true, false)[0]
	for i in skeleton.get_bone_count():
		joints[skeleton.get_bone_name(i)] = i
	pose(0.1)

func play(state: String):
	if motion != state:
		motion = state
		age = 0.0

func turn(part, x, y=0.0, z=0.0):
	var i = joints[part]
	var target = Quaternion.from_euler(Vector3(x,y,z))
	skeleton.set_bone_pose_rotation(i, skeleton.get_bone_pose_rotation(i).slerp(target, blend))

var blend := 1.0

func pose(dt):
	if not active or not is_visible_in_tree(): return
	age += dt
	blend = 1.0 - exp(-20 * dt)
	var running = motion in ["run","sprint","walk","jog","dodge_left","dodge_right","stairs","board","recover","exhausted"]
	var sprint = motion == "sprint"
	var walk = motion in ["walk","board"]
	var celebration = motion == "victory"
	var sad = motion == "late"
	var target_gait=0.0 if walk else (3.0 if sprint else (1.0 if motion in ["jog","exhausted","recover"] else 2.0))
	gait_level=lerpf(gait_level,target_gait,1-exp(-10*dt))
	if gait:
		gait.sample(gait_level,dt)
	else:
		cadence=7.8 if walk else 13.4
		stride=.46 if walk else .82
	phase+=dt*(cadence if running else 3.0)
	var cycle = sin(phase)
	var lean = (0.32 if sprint else (0.186 if not walk else 0.046)) if running else 0.01
	var lift = abs(cycle)*(.096 if not walk else .026) if running else .012*cycle
	var nod = 0.0
	var tilt = 0.0
	if motion=="slide":
		lean=-1.12
		lift=-.645
	elif motion=="stumble" or sad:
		lean=.54 if not sad else .219
		nod=.38 if not sad else .302
		lift=-.082
		tilt=.2*cycle if not sad else 0.0
	elif motion=="land":
		lean=.51
		lift=-.175
	elif celebration:
		lean=-.08
		lift=.245*abs(sin(age*6.8))
		tilt=.14*sin(age*7)
	elif not running:
		nod=.096*cycle
	if motion in ["watch","phone"]:
		nod=.53
		tilt=.09
	elif motion in ["exhausted","recover"]:
		lean=.34+.047*cycle
		nod=.28 if motion=="exhausted" else .12
	elif motion=="stairs": lift+=.04*absf(cycle)
	if joints.has("pack"):
		turn("pack",-.068*absf(cycle) if running else -.012,0,.026*cycle)
		turn("badge",-.32*absf(cycle) if running else -.065,0,.144*cycle)
	skin.position.y = lerpf(skin.position.y, lift, blend)
	turn("spine",lean,cycle*.178 if running else .066*cycle,tilt-shift*.16)
	turn("head",nod-lean*.62,-cycle*.137 if running else sin(phase*.5)*.161,0)
	for side in ["L","R"]:
		var s = 1.0 if side=="R" else -1.0
		var blink=clampf(absf(fmod(age+.9,3.08)-1.42)*14.0,.075,1.0)
		skeleton.set_bone_pose_scale(joints["eye"+side],Vector3(1,blink,1))
		turn("smile"+side,0,0,-s*.821 if sad else 0.0)
		turn("brow"+side,0,0,-s*.282 if sad else (s*.14 if running else 0.0))
		var wave = cycle*s
		var hip = -.043
		var knee = .08
		var arm = .06+.092*wave
		var elbow = -.21
		var out = .062
		if running:
			hip = -wave*stride-.22
			knee = .24+maxf(0.0,-s*cos(phase))*(.59 if walk else 1.28)
			arm = wave*(.94 if not walk else .423)+.31
			elbow = -1.35 if not walk else -.46
		elif motion in ["jump","fall","stumble"]:
			hip = -1.03-.59*s
			knee = 1.21
			arm = -.31*s
			elbow = -.726
			out = 1.08
		elif motion=="slide":
			hip=-1.63
			knee=.395 if s>0 else .664
			out=.753
		elif motion=="land" or sad:
			hip=-.741 if not sad else -.43
			knee=-2.0*hip
			arm=.43
		elif celebration:
			out=2.435+.38*sin(age*7)
			elbow=-.525
			hip=-.23
			knee=.386
		if motion=="stairs":
			knee+=maxf(wave,0)*.38
			hip-=.26
		elif motion=="fall":
			hip=-.46
			knee=.73
			out=.81
		elif motion in ["watch","phone"] and s<0:
			arm=-.64
			elbow=-1.88
			out=-.50
		elif motion.begins_with("dodge"): out=.41+shift*s*.33
		elif motion=="exhausted": elbow=-.66
		turn("leg"+side,hip)
		turn("knee"+side,knee)
		turn("shoe"+side,-knee*.45-hip*.44)
		turn("arm"+side,arm,0,s*out)
		turn("elbow"+side,elbow)
	if phone:
		phone.visible=motion=="phone" and age>.14
		if phone.visible:
			var elbow_pose=skeleton.get_bone_global_pose(joints.elbowL)
			phone.position=skin.position+elbow_pose*Vector3(0,-.34,.035)
			phone.rotation.x=-.51
