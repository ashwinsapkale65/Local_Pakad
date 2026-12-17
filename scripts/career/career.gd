extends RefCounted
const Rep=preload("res://scripts/career/reputation.gd")
const Economy=preload("res://scripts/career/economy.gd")
var grades:Array=JSON.parse_string(FileAccess.get_file_as_string("res://resources/career/grades.json"))
var d:Dictionary
var cash:Economy

func _init(profile:Dictionary):
	d=profile
	cash=Economy.new(d)

func xp(value:int):
	d.xp+=value
	if not d.active.is_empty(): d.active.xp+=value

func grade(offset:int=0)->Array:
	return grades[mini(7,d.level+offset)]

func ride(a:Dictionary):
	xp(cash.prices.ride_xp)
	Rep.award(d,0,2 if a.last.hits==0 else 1,0,0)
	if a.leg=="morning":
		cash.post("fare",-int(cash.prices.pass if a.pass_ok else cash.prices.ticket))
		if a.auto: cash.post("auto",-cash.prices.auto)
	elif a.leg=="evening": cash.post("return",-cash.prices.pass)

func arrive(a:Dictionary):
	d.visits+=1
	if a.on_time:
		d.ontime+=1
		xp(cash.prices.time_xp)
	Rep.award(d,int(a.on_time)+int(a.outfit),0,0,1)
	Rep.bond(d,"mira")

func assignment():
	d.assignments+=1
	xp(cash.prices.work_xp)
	Rep.award(d,2,0,0,2)

func promote()->bool:
	var previous=d.level
	while d.level<7 and d.xp>=grade(1)[1] and d.rep[0]>=grade(1)[2]:
		d.level+=1
		d.cosmetics.append(grade()[5])
	return d.level>previous

func end_day(a:Dictionary,reward:int):
	if "shift" in d.ledger: return
	xp(cash.prices.chapter_xp if a.kind=="Story" else 20)
	cash.post("shift",reward)
	if promote(): a.badges.append(grade()[0])
	Rep.bond(d,"asha")
	if a.coffee: Rep.bond(d,"nila")
	if "evening" in a.rides: Rep.bond(d,"baba")
