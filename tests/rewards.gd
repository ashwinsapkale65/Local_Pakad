extends SceneTree
var failures=0
func check(ok):
	if not ok: failures+=1
func _initialize():
	var r=load("res://scripts/gameplay/rush.gd").new()
	r.stamina=21
	for key in r.powers.duration:
		check(r.powers.take(key,r))
		check(not r.powers.take(key,r))
		check(r.powers.on(key))
	check(r.stamina==100 and r.remaining==65 and r.focus>0 and r.ride>0)
	r.powers.advance(24,24)
	for k in r.powers.duration: check(not r.powers.on(k))
	var stats=r.stats
	for j in 9:
		r.distance=r.rows[j][0]+4
		stats.update(r)
	check(stats.combo==9 and stats.multiplier==3)
	r.hits=1
	stats.update(r)
	check(stats.combo==0 and stats.maximum==9)
	check(r.Director.rank(1,0,6,[1,1,1])==2 and r.Director.rank(1,0,6,[0,0,0])==0)
	print("Reward failures ",failures)
	quit(failures)
