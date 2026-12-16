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
	game.audio.enabled=false
	for i in 20: await process_frame
	game.reset()
	first=Time.get_ticks_msec()
	started=true

func _process(dt):
	if not started: return false
	if game.mode=="run":
		var r=game.rush
		for row in Rush.ROWS:
			if r.distance>row[0]+4: continue
			if r.lane<row[4]: game.command("right")
			if r.lane>row[4]: game.command("left")
			break
		if r.distance>448: game.command("right")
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
