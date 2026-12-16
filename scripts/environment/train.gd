extends Node3D

const Art = preload("res://scripts/environment/art.gd")
var panels = []
var openness := 1.0
var speed := 0.0
var leaving := false
const BERTH = Vector3(5.92,-1.12,-464.0)

func _ready():
	for i in range(-2,4):
		var car = Art.model(self,"trains/local",Vector3(0,0,18.6*i))
		if i < 3: Art.block(car,Vector3(0,2.384,9.305),Vector3(2.452,2.381,.481),"383952")
		Art.signboard(car,"THANE",Vector3(0,3.433,9.228),1.82,.335,"ffbe24")
		for j in [-6,0,6]:
			for s in [-1,1]:
				var door = Art.model(car,"trains/door",Vector3(-1.665,2.291,j+s*1.39))
				panels.append([door,j,s])
				Art.model(car,"trains/door",Vector3(1.647,2.291,j+s*.46))
		Art.signboard(car,"SECOND CLASS    II",Vector3(-1.765,1.512,3),3.52,.45,"ffffff",-PI/2)
	reset()

func reset():
	leaving=false
	position=BERTH
	speed=0
	openness=1
	move_doors()

func can_board():
	return not leaving and speed==0 and openness>=.999 and position==BERTH

func move_doors():
	for item in panels:
		item[0].position.z=item[1]+item[2]*(.46+openness*.921)

func advance(dt):
	if not leaving: return
	if openness>0:
		openness=maxf(0,openness-dt*1.48)
		move_doors()
	else:
		speed=minf(15,speed+dt*3)
		position.z+=speed*dt
