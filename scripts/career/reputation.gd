extends RefCounted
static func award(d:Dictionary,office:int,commuter:int,community:int,career:int):
	var delta=[office,commuter,community,career]
	for i in 4:
		d.rep[i]+=delta[i]
		d.active.rep[i]+=delta[i]

static func bond(d:Dictionary,who:String,amount:int=1):
	d.people[who]=mini(20,d.people.get(who,0)+amount)
