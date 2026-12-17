extends Node3D
const A=preload("res://scripts/environment/art.gd")
var mum

func _ready():
	var light=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-38,28,0)
	light.light_color=Color("fff1d4")
	light.light_energy=.98
	add_child(light)
	var clock=Vector3(0,2.96,-.84)
	for i in 2:
		var face=MeshInstance3D.new()
		face.mesh=CylinderMesh.new()
		face.mesh.top_radius=.25-i*.03
		face.mesh.bottom_radius=.25-i*.03
		face.mesh.height=.046
		face.rotation.x=PI/2
		face.material_override=StandardMaterial3D.new()
		face.material_override.albedo_color=Color("126266" if i==0 else "fff2d3")
		add_child(face)
		face.position=clock+Vector3(0,0,i*.038)
	A.block(self,clock+Vector3(-.053,0,.08),Vector3(.124,.025,.02),"203158")
	A.block(self,clock+Vector3(0,.08,.08),Vector3(.02,.171,.02),"203158")
	for i in 12:
		A.block(self,clock+Vector3(.192*cos(i*PI/6),.192*sin(i*PI/6),.068),Vector3(.019,.019,.01),"203158")
	A.block(self,Vector3(0,-.09,0),Vector3(7,.18,7),"e1ad71")
	for x in range(-5,6):
		A.block(self,Vector3(x*.46,.002,0),Vector3(.013,.005,6),"ae724d")
	A.block(self,Vector3(0,2,-1.15),Vector3(7,6,.12),"ffd690")
	A.block(self,Vector3(0,.53,-1.06),Vector3(7,1.06,.12),"268f91")
	A.block(self,Vector3(0,1.09,-.99),Vector3(7,.065,.11),"155769")
	A.block(self,Vector3(.71,1.3,-1.01),Vector3(1.43,2.6,.16),"663f30")
	A.block(self,Vector3(.71,1.25,-.89),Vector3(1.25,2.5,.11),"ad5940")
	for y in [.64,1.87]:
		A.block(self,Vector3(.71,y,-.82),Vector3(.99,.94,.058),"853e31")
		A.block(self,Vector3(.71,y,-.78),Vector3(.87,.83,.036),"b9653e")
	A.block(self,Vector3(.24,1.19,-.74),Vector3(.075,.29,.11),"ffc859")
	A.block(self,Vector3(-.98,1.98,-.96),Vector3(1.56,1.09,.13),"f5f1dc")
	A.block(self,Vector3(-.98,1.98,-.881),Vector3(1.38,.93,.04),"83cfe1")
	for j in 6:
		var h=.12+.088*(j*3%5)
		A.block(self,Vector3(-1.55+j*.228,1.52+h/2,-.85),Vector3(.215,h,.021),"478cba")
	for y in [1.69,2.02,2.31]:
		A.block(self,Vector3(-.98,y,-.81),Vector3(1.48,.026,.044),"27617f")
	for x in [-1.71,-.26]:
		for j in 4:
			A.block(self,Vector3(x+j*.067,2,-.76),Vector3(.082,1.3,.09),"c7484f" if j%2 else "fa6758")
	A.block(self,Vector3(-1.37,.46,.18),Vector3(.65,.92,.64),"97442c")
	A.block(self,Vector3(-1.37,.95,.18),Vector3(.74,.08,.7),"fee5a4")
	for i in 3:
		var tin=MeshInstance3D.new()
		tin.mesh=CylinderMesh.new()
		tin.mesh.top_radius=.126
		tin.mesh.bottom_radius=.126
		tin.mesh.height=.104
		tin.material_override=StandardMaterial3D.new()
		tin.material_override.albedo_color=Color("9bc5cc")
		tin.material_override.metallic=.36
		add_child(tin)
		tin.position=Vector3(-1.28,1.045+i*.115,.18)
	A.block(self,Vector3(-1.28,1.354,.18),Vector3(.102,.088,.11),"116877")
	mum=A.walker(self,Vector3(-.57,0,-.13),.78,"meera")
	mum.scale=Vector3.ONE*.96
	mum.play("idle")

func pose(hero,dt,time):
	mum.pose(dt)
	hero.position=Vector3(.58,0,.12)
	hero.rotation.y=lerp_angle(-1.01,-.3,smoothstep(3.3,5.1,time))
	hero.play("watch" if time<1.5 else "idle")
	hero.pose(dt)
