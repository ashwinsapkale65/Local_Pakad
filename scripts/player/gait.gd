extends AnimationTree

# Mix pose parameters before the rig controller adds lean, impacts and facial motion.
func setup():
	var player=AnimationPlayer.new()
	player.name="GaitClips"
	get_parent().add_child(player)
	var library=AnimationLibrary.new()
	var space=AnimationNodeBlendSpace1D.new()
	space.min_space=0
	space.max_space=3
	for i in 4:
		var clip=Animation.new()
		clip.length=1
		clip.loop_mode=Animation.LOOP_LINEAR
		for property in ["stride","cadence"]:
			var track=clip.add_track(Animation.TYPE_VALUE)
			clip.track_set_path(track,NodePath(".:"+property))
			var levels=[.43,.69,.842,1.03] if property=="stride" else [7.8,11.9,13.4,16.5]
			clip.track_insert_key(track,0,levels[i])
		var key=["walk","jog","run","sprint"][i]
		library.add_animation(key,clip)
		var node=AnimationNodeAnimation.new()
		node.animation=key
		space.add_blend_point(node,i,-1,key)
	player.add_animation_library("",library)
	anim_player=get_path_to(player)
	tree_root=space
	callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	active=true

func sample(value,dt):
	set("parameters/blend_position",value)
	advance(dt)
