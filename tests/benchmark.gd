extends SceneTree
# Run with the real renderer and clock, without writing the test score to the profile.
const Game=preload("res://scenes/levels/office_rush.tscn")
const Rush=preload("res://scripts/gameplay/rush.gd")
var game
var samples=[]
var calls=0
var first
var started=false

func _initialize():
	call_deferred("begin")

func begin():
	game=Game.instantiate()
	root.add_child(game)
	game.hud.profile.read_only=true
	game.audio.enabled=false
	for i in 20: await process_frame
	game.journey={"seed":835,"mode":1,"rank":2,"flow":2,"weather":4}
	var level=2
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--quality="): level=int(arg.substr(10))
	game.city.quality(level)
	game.reset()
	print("Quality ",level," scenario ",game.rush.plan.weather," crowd ",game.rush.plan.flow)
	first=Time.get_ticks_msec()
	started=true

func _process(dt):
	if not started: return false
	if game.mode=="run":
		var r=game.rush
		preload("res://tests/driver.gd").steer(game)
		game.held=fmod(r.elapsed,6)<1.7
		if game.age>.5: samples.append(dt*1000.0)
		calls=maxi(calls,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		return false
	var secs=(Time.get_ticks_msec()-first)*.001
	samples.sort()
	print("Viewport ",root.size," mode ",game.mode," s ",secs," score ",game.rush.score," hits ",game.rush.hits)
	print("Frames ",samples.size()," p50 ms ",samples[samples.size()/2]," p95 ms ",samples[int(.95*samples.size())]," max draw calls ",calls)
	if game.mode!="board" or game.rush.hits: quit(1)
	else: quit(0)
	return false
