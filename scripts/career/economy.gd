extends RefCounted
var prices:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/economy/balance.json"))
var data:Dictionary

func _init(profile:Dictionary):
	data=profile

func post(key:String,value:int)->bool:
	if key in data.ledger or data.wallet+value<0: return false
	data.ledger[key]=value
	data.wallet+=value
	if not data.active.is_empty():
		data.active.earned+=maxi(0,value)
		data.active.spent+=maxi(0,-value)
	return true

func payroll(amount:int)->bool:
	if not post("salary",amount): return false
	data.active.paid=true
	data.salaries.append([data.day,amount])
	post("rent",-prices.rent)
	return true

func put_aside(amount:int)->bool:
	if amount<=0 or amount>data.wallet or data.active.saving>0: return false
	data.wallet-=amount
	data.bank+=amount
	data.active.saving=amount
	return true

func upgrade():
	if not data.gear and post("gear",-prices.gear): data.gear=true
