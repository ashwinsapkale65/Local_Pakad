extends SceneTree

const Art=preload("res://scripts/environment/art.gd")
var failures=0
var count=0

func verify(ok,what):
	if not ok:
		push_error(what)
		failures+=1

func _initialize():
	call_deferred("test")

func test():
	for folder in ["characters","props","vehicles","trains","environments"]:
		var path="res://assets/"+folder+"/"
		for file in DirAccess.get_files_at(path):
			if not file.ends_with(".glb"): continue
			var scene=load(path+file).instantiate()
			root.add_child(scene)
			var meshes=scene.find_children("*","MeshInstance3D",true,false)
			verify(meshes.size()>0,"Empty model "+file)
			for m in meshes:
				var mesh=m.mesh
				var material=m.get_active_material(0)
				var box=mesh.get_aabb()
				verify(box.size.length()>0 and box.size.length()<40,"Invalid scale "+file)
				verify(mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_COLOR,"Missing colors "+file)
				verify(material is StandardMaterial3D and material.vertex_color_use_as_albedo,"Missing paint "+file)
				if folder=="characters":
					verify(m.skin!=null and box.size.y>1.91 and box.size.y<2.24,"Rig or scale "+file)
				elif file=="local.glb":
					verify(box.size.z>18 and box.size.z<19 and box.size.y>4,"Train scale")
			scene.free()
			count+=1
	for avatar in ["arjun","meera","dev","sahil"]:
		var person=Art.walker(root,Vector3.ZERO,0,avatar)
		person.enable_player()
		person.play("walk")
		for i in 10: person.pose(.05)
		var walking=person.cadence
		person.play("sprint")
		person.pose(.05)
		var transition=person.cadence
		for i in 10: person.pose(.05)
		verify(walking<transition and transition<person.cadence and person.cadence>16,"Gait blend "+avatar)
		verify(person.skeleton.get_bone_count()==(21 if avatar=="arjun" else 19),"Bone count "+avatar)
		for state in ["idle","run","sprint","walk","jump","land","slide","stumble","victory","late","phone","watch","dodge_left","dodge_right","stairs","fall","board","exhausted","recover","jog"]:
			person.play(state)
			person.pose(.161)
			verify(person.skeleton.get_bone_pose(person.joints.head).is_finite(),"Pose "+state)
		person.free()
	for file in DirAccess.get_files_at("res://assets/audio"):
		if file.ends_with(".wav"): verify(load("res://assets/audio/"+file).get_length()>.05,file)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://resources/dialogue.json"))
	for pair in data.values():
		for letter in pair[0]:
			verify(Art.FONT.has_char(letter.unicode_at(0)),letter)
	verify(count==46,"Expected full model set")
	print("Models ",count," validation failures ",failures)
	quit(failures)
