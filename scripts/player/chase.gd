extends Camera3D

var base_fov := 69.0
var reduced=false
var pace=8.0
var bias=1.0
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
	var damp=1.0 if snap else 1.0-exp(-dt*(5.7+.24*pace))
	var framing=smoothstep(300,326,d)-smoothstep(331,345,d)
	var platform=smoothstep(378,403,d)
	offset_x=lerpf(offset_x,x*.56+platform*.31*bias,damp)
	height=lerpf(height,floor_y+dy*.18,damp)
	tilt=lerpf(tilt,grade,damp)
	fov=lerpf(fov,base_fov+(0 if reduced else ((6 if boost else 0)+framing*3+platform*2)),damp)
	position=Vector3(offset_x,height+3.21+(.0 if reduced else sin(clock*2)*.012)+framing*.18-tilt*4.2,-d+5.08)
	rotation=Vector3(-.183+tilt*.8,0,0 if reduced else clampf((offset_x-x*.58)*.034,-.047,.047))
