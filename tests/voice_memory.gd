extends SceneTree

func _initialize():
	call_deferred("measure")

func measure():
	var sound=load("res://scripts/managers/sound.gd").new()
	root.add_child(sound)
	var v=sound.voice
	v.enter("menu")
	await process_frame
	var before=OS.get_static_memory_usage()
	var count=0
	for row in v.lines:
		if not v.get_clip(row.audio.mr):
			quit(1)
			return
		count+=1
		if count==10: break
	await process_frame
	var warm=OS.get_static_memory_usage()
	v.enter("menu")
	await process_frame
	print("Engine static bytes before ",before," ten streams ",warm," delta ",warm-before," after release ",OS.get_static_memory_usage())
	sound.queue_free()
	await process_frame
	quit(0)
