extends Camera3D

var base_fov := 69.0
var clock := 0.0
var offset_x:=0.0
var height:=0.0
var tilt:=0.0

func _ready():
	current=true
	near=.08
	far=130

func follow(x,d,floor_y,dy,grade,boost,dt,snap=false):
	clock+=dt*13.4
	var damp=1.0 if snap else 1.0-exp(-dt*7)
	offset_x=lerpf(offset_x,x*.58,damp)
	height=lerpf(height,floor_y+dy*.18,damp)
	tilt=lerpf(tilt,grade,damp)
	fov=lerpf(fov,base_fov+(6 if boost else 0),damp)
	position=Vector3(offset_x,height+3.21+sin(clock*2)*.017-tilt*4.2,-d+5.08)
	rotation=Vector3(-.183+tilt*.8,0,clampf((offset_x-x*.58)*.034,-.047,.047))
