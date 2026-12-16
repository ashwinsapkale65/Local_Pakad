extends SceneTree

func _initialize():
	var file=FileAccess.open("res://docs/GODOT_NOTICES.txt",FileAccess.WRITE)
	file.store_string(Engine.get_license_text()+"\n\n")
	for part in Engine.get_copyright_info():
		file.store_line(part["name"])
		for item in part["parts"]:
			file.store_line("\n".join(item["copyright"]))
			file.store_line(item["license"]+"\n")
	var licenses=Engine.get_license_info()
	for key in licenses:
		file.store_line(key+"\n"+licenses[key]+"\n")
	file.close()
	quit()
