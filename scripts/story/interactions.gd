extends RefCounted
static func apply(day:Dictionary,key:String)->String:
	match key:
		"lunch": day.lunch=not day.lunch
		"bag": day.bag=not day.bag
		"clothes": day.outfit=1-day.outfit
		"pass": day.pass_ok=not day.pass_ok
		"schedule": day.schedule=true
		"food": day.food=not day.food
		"early": day.early=not day.early
		"ready":
			day.bag=true
			day.lunch=true
			day.outfit=1
			day.pass_ok=true
			day.schedule=true
			day.early=true
	return {"clothes":"Office shirt earns a good first impression.","bag":"A water bottle in the bag helps stamina.","food":"Poha fills your stamina.","pass":"Without a pass use the left validation lane.","early":"An early start buys five seconds.","lunch":"A packed lunch saves ₹60."}.get(key,"Basics packed. Add breakfast for full stamina.")
