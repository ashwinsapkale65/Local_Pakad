extends SceneTree
const Driver=preload("res://tests/driver.gd")
const Rush=preload("res://scripts/gameplay/rush.gd")
var errors=0
func check(ok,reason):
	if not ok:
		errors+=1
		if errors<12: print("FAILED ",reason)
func _initialize():
	call_deferred("verify")

func verify():
	var coverage={}
	var min_left=999.0
	var count=96
	var r
	for i in count:
		var opts={"seed":i+204,"mode":i%3,"rank":i%4}
		r=Rush.new(opts)
		r.live_route=true
		var twin=Rush.new(opts)
		check(r.rows==twin.rows and r.plan.events.selected==twin.plan.events.selected,"seed")
		var last=-100
		for e in r.plan.events.selected:
			check(e.min_rank<=opts.rank and e.probability>0 and e.probability<=1,"event eligibility")
			check(r.plan.events.selected.count(e)==1,"duplicate event")
			coverage[e.id]=coverage.get(e.id,0)+1
			check(e.at-last>28,"event spacing")
			last=e.at
		for frame in 800:
			var direction=Driver.lane(r)
			if r.lane!=direction: r.action("right" if r.lane<direction else "left")
			r.tick(.10,frame%60<21,true)
			if r.phase!="run": break
		check(r.phase=="board" and r.hits==0,[i,r.phase,r.distance,r.hits,r.plan.events.encountered])
		min_left=minf(r.remaining,min_left)
	print("Seeds ",count," minimum spare time ",min_left," events ",coverage)
	check(coverage.size()==10,"missing events")
	print("Generation failures ",errors)
	quit(mini(errors,1))
