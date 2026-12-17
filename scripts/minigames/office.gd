extends RefCounted
const deck={
	"welcome":[["Two guests at reception. Start with…","Check their names","Hand over keys","Start lunch"],["Both names match. What next?","Issue visitor badges","Share a password","Send them home"],["Mira is expecting them. Where now?","Meeting room","Server room","Car park"]],
	"meeting":[["We promised 40 trays. We have 35. How many more?","5 trays","15 trays","35 trays"],["The client needs a price today. Bring…","Cost sheet","Holiday list","Office menu"],["Neela needs the agreed dates. Send…","Meeting notes","A blank form","A snack list"],["The date changed. Who needs to know?","The whole team","Just me","Nobody"]],
	"match":[["Match order K7 to its box.","Box K7","Box 7K","Box K1"],["Pair the invoice with DD-481.","481","418","841"],["Find the matching colour code. TEAL 18","TEAL 18","TEAL 81","BLUE 18"],["Match the last digits of 0915.","15","51","09"]],
	"email":[["Which message needs a reply first?","Delivery blocked now","Friday picnic","Old newsletter"],["Pick the email for payroll.","Missing payslip","Desk plants","Project sketches"],["Which needs Mira before noon?","11 AM approval","Cake tomorrow","Monthly quiz"],["File under travel.","Train receipt","Lunch order","Logo proof"]],
	"deadline":[["Choose the earliest dispatch.","18:10","18:40","18:30"],["3 parcels each for 4 desks. Total?","12","7","14"],["Pick the newest revision.","Draft 9","Draft 5","Draft 2"],["Choose the approved file.","Signed proof","Old proof","Blank proof"]],
	"presentation":[["Show slide 1","Need","Cost","Plan"],["Show slide 2","Plan","Need","Cost"],["Show slide 3","Cost","Plan","Need"],["Show slide 4","Questions","Cost","Need"]],
	"coffee":[["Neela takes chai with no sugar. Pick the base.","Tea leaves","Coffee","Soup"],["And the sweetener?","None","Sugar","Syrup"],["Your turn. Take a moment to…","Sit down together","Read work mail","Skip the break"]]}
var task:=""
var index:=0
var correct:=0
var options:Array
var question:String
var seconds:float
var easy:bool
var rng=RandomNumberGenerator.new()

func start(key:String,seed_value:int,assist:bool):
	task=key
	easy=assist
	index=0
	seconds=25 if key=="deadline" else 45
	rng.seed=seed_value
	deal()

func deal():
	var row=deck[task][index]
	question=row[0]
	options=row.slice(1)
	correct=rng.randi_range(0,2)
	options[0]=options[correct]
	options[correct]=row[1]

func answer(i:int)->bool:
	if i!=correct:
		seconds=maxf(.01,seconds-2)
		return false
	index+=1
	if index<deck[task].size(): deal()
	return true

func draw(p):
	p.card(637)
	p.label("%s    •    %d / %d    •    %s"%[task.capitalize(),index+1,deck[task].size(),"RELAXED" if easy else str(ceili(seconds))+"s"],360,690,32,p.MINT)
	p.bar(88,728,544,1 if easy else seconds/(25 if task=="deadline" else 45))
	p.para(question,791,32)
	for i in 3: p.button("answer"+str(i),options[i],80,903+i*88,560,p.BLUE,33,75)
	p.label(p.s.notice if p.s.notice!="" else "Tap the best answer",360,1197,25,p.GOLD)
