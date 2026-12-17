extends RefCounted
const NAMES=["Clear morning","Sunny afternoon","Overcast","Light rain","Monsoon","Evening"]
const SKY=["208cdd","047fe1","6891af","507599","203e64","563b87"]
const HORIZON=["68d8ff","a1e9ff","c2d2df","9fbdd2","6896b8","fe9670"]
const SUN=["ffe4bc","fff0c6","ccddff","d1e0ff","9fc5eb","ff9952"]
var index=0
var intensity=0.0
var detail=2
var dry=1.0
var road=ShaderMaterial.new()

func _init():
	road.shader=preload("res://assets/materials/wet_road.gdshader")

func apply(city,kind):
	index=kind
	var env=city.world.environment
	var sky=env.sky.sky_material
	sky.sky_top_color=Color(SKY[index])
	sky.sky_horizon_color=Color(HORIZON[index])
	env.fog_light_color=Color(HORIZON[index]).lerp(Color.WHITE,.32)
	env.fog_depth_end=[86,93,72,66,52,78][kind]
	env.ambient_light_color=Color("a1bae2" if kind>=3 else "c5d9ff")
	env.ambient_light_energy=[.58,.65,.82,.88,.91,.67][kind]
	city.sun.light_color=Color(SUN[index])
	city.sun.light_energy=[1.24,1.52,.63,.57,.41,1.22][kind]
	city.sun.rotation_degrees.x=[-61,-78,-60,-57,-58,-29][kind]
	city.traffic.night=kind>=3
	intensity=[0,0,0,.48,1,0][kind]
	road.set_shader_parameter("wetness",intensity)
	city.crowd.rain=1 if intensity>0 else 0
	city.crowd.last=-999

func exposed(d):
	return d<325 or (d>335 and d<356) or (d>380 and d<409) or (d>458 and d<473)

func rain_draw(canvas,time,d,level):
	if intensity<=0 or not exposed(d): return
	var count=int([39,82,146][mini(level,detail)]*intensity)
	for i in count:
		var speed=728+i%4*111
		var p=Vector2(fposmod(179*i-time*speed*.21,740)-10,fposmod(337*i+time*speed,1325)-40)
		canvas.draw_line(p,p+Vector2(-4,18+9*(i%2)),Color(.83,.94,1,.36),1.74,true)
