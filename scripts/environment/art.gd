extends RefCounted

const FONT = preload("res://assets/ui/fonts/Baloo2.ttf")
const ACTOR = preload("res://scenes/player/commuter.tscn")
static var assets = {}
static var cubes = {}
static var bold: FontVariation

static func font():
	if not bold:
		bold = FontVariation.new()
		bold.base_font = FONT
		bold.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("weight"):800 }
		bold.variation_embolden=.35
	return bold

static func group(parent, at=Vector3.ZERO):
	var node = Node3D.new()
	parent.add_child(node)
	node.position=at
	return node

static func model(parent, key, at, yaw=0.0, size=1.0):
	if not assets.has(key):
		assets[key]=load("res://assets/"+key+".glb")
	var obj = assets[key].instantiate()
	parent.add_child(obj)
	obj.position=at
	obj.rotation.y=yaw
	obj.scale=Vector3.ONE*size
	return obj

static func block(parent,at,d,c,shadow=true):
	if not cubes.has(c):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(c)
		mat.roughness=.85
		var mesh = BoxMesh.new()
		mesh.material=mat
		cubes[c]=mesh
	var a = MeshInstance3D.new()
	a.mesh=cubes[c]
	parent.add_child(a)
	a.position=at
	a.scale=d
	if not shadow: a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return a

static func signboard(parent,words,p,width,height,c="fffbe4",yaw=0.0):
	var a=Label3D.new()
	a.font=font()
	a.font_size=72
	a.text=words
	a.outline_size=0
	a.modulate=Color(c)
	a.pixel_size=minf(width/maxf(1,font().get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,72).x),height/79)
	a.rotation.y=yaw
	a.position=p
	a.double_sided=false
	a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(a)
	return a

# Batch repeating painted pieces locally to retain section visibility.
static func batch(parent):
	var groups={}
	for item in parent.get_children():
		if not item is MeshInstance3D or not item.mesh is BoxMesh: continue
		var key=[item.mesh,item.cast_shadow,floori(item.position.z/24.0)]
		if not groups.has(key): groups[key]=[]
		groups[key].append(item)
	for key in groups:
		var pieces=groups[key]
		if pieces.size()<3: continue
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=key[0]
		mesh.instance_count=pieces.size()
		for i in pieces.size():
			mesh.set_instance_transform(i,pieces[i].transform)
			pieces[i].free()
		var node=MultiMeshInstance3D.new()
		node.multimesh=mesh
		node.cast_shadow=key[1]
		parent.add_child(node)

static func walker(parent,p,yaw,style="arjun"):
	var person = ACTOR.instantiate()
	person.outfit=style
	person.rotation.y=yaw
	person.position=p
	parent.add_child(person)
	return person
