extends SceneTree

const Art=preload("res://scripts/environment/art.gd")
const Camera=preload("res://scripts/player/chase.gd")
const City=preload("res://scenes/environments/city.tscn")

func _initialize():
	call_deferred("preview")

func preview():
	var scene=City.instantiate()
	root.add_child(scene)
	var player=Art.walker(scene,Vector3.ZERO,PI)
	print(player.joints)
	var camera=Camera.new()
	root.add_child(camera)
	Art.model(scene,"vehicles/auto",Vector3(-2.28,0,-9),.07)
	Art.model(scene,"props/cart",Vector3(2.28,0,-15))
	for shot in [["street",0],["station",310],["train",394],["portrait",0],["bridge",380],["local",396]]:
		var d=shot[1]
		var h=scene.height(d)
		player.position=Vector3(0,h,-d)
		player.play("run")
		player.rotation.y=PI
		player.phase=-.15
		player.pose(.1)
		camera.follow(0,d,h,0,0,false,.1,true)
		if shot[0]=="portrait":
			player.rotation.y=.27
			player.play("idle")
			player.pose(.18)
			camera.position=Vector3(0,1.38,2.61)
			camera.rotation.x=-.087
		if shot[0]=="local":
			player.hide()
			camera.position=Vector3(1.26,1.46,-391.853)
			camera.look_at(Vector3(5.57,1.21,-400.627))
			camera.fov=61
		scene.advance(d,.13)
		for j in 4: await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.save_png("res://docs/screenshots/prototype_"+shot[0]+".png")
		print(shot[0]," ",img.get_size())
	quit()
