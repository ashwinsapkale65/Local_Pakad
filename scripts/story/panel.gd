extends RefCounted
const A=preload("res://scripts/environment/art.gd")
const Days=preload("res://scripts/story/schedule.gd")
const INK=Color("122447")
const PAPER=Color("fff7df")
const GOLD=Color("ffca22")
const MINT=Color("22edbf")
const BLUE=Color("2b4970")
const PALE=Color("c9dcf1")
const CORAL=Color("ff704d")
var h
var s
var d:Dictionary
var a:Dictionary
var c
var name_edit=LineEdit.new()

func setup(story):
	s=story
	h=s.hud
	name_edit.position=Vector2(120,850)
	name_edit.size=Vector2(480,75)
	name_edit.max_length=18
	name_edit.alignment=HORIZONTAL_ALIGNMENT_CENTER
	name_edit.add_theme_font_override("font",A.font())
	name_edit.add_theme_font_size_override("font_size",36)
	name_edit.placeholder_text="Name"
	name_edit.hide()
	h.add_child(name_edit)

func label(msg,x,y,size,col=PAPER,w=584):
	h.text_at(str(msg),x,y,size,col,0,INK,A.font(),w)

func button(id,title,x,y,w,col=BLUE,size=29,height=68):
	var k="life_"+id
	h.buttons[k]=Rect2(x,y,w,height)
	h.pill(x,y+5,w,height,Color("091832"),20)
	h.pill(x,y,w,height,PAPER if h.target==k else col,20)
	label(title,x+w*.5,y+height*.5,size,INK if h.target==k or col in [GOLD,MINT,PAPER] else PAPER,w-24)

func bar(x,y,w,ratio):
	h.pill(x,y,w,12,BLUE,6)
	h.pill(x,y,maxf(10,clampf(ratio,0,1)*w),12,MINT,6)

func main(id,title,y=1129):
	button(id,title,72,y,576,GOLD,38,85)

func card(y):
	h.pill(29,y+7,662,1243-y,Color("091833"),42)
	h.pill(29,y,662,1243-y,INK,42,3,PAPER)

func para(msg,y,size=30,col=PAPER,width=555):
	var part=""
	for word in msg.split(" "):
		var trial=(part+" "+word).strip_edges()
		if part!="" and A.font().get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
			label(part,360,y,size,col,width)
			y+=size+7
			part=word
		else: part=trial
	label(part,360,y,size,col,width)

func header(title,info=""):
	h.pill(24,29,672,120,INK,36)
	label(title,306,73,39,GOLD,504)
	label(info,306,118,24,PALE,496)
	button("menu","×",590,52,81,BLUE,46,71)

func scene(title,msg,cta,id):
	card(798)
	label(title,360,867,45,MINT)
	para(msg,954,32)
	main(id,cta)

func draw():
	h.buttons.clear()
	a=s.day
	d=s.data
	c=s.chapter
	if s.page=="name":
		header("Your first job","AGE 23    •    NAVI MUMBAI")
		card(754)
		label("What should we call you?",360,805,35,MINT)
		button("prev","‹",105,956,94,BLUE,48)
		button("next","›",521,956,94,BLUE,48)
		label(h.preview_names[s.game.preview],360,993,30)
		main("accept","MOVE IN")
		return
	header("DAY %02d   •   %s"%[d.day,d.name],"KOPAR KHAIRANE     ›     THANE")
	match s.page:
		"dashboard":
			card(723)
			label("CHAPTER %02d    •    %s"%[c.number,c.english],360,777,28,GOLD)
			label(c.title,360,845,49,MINT)
			para(c.main,927)
			button("menu","QUICK PLAY",72,1030,278)
			button("go","RESUME" if not a.is_empty() else "START",370,1030,278,GOLD)
		"opening": scene(c.title,c.opening,"SKIP   ›","opening")
		"alarm": scene("8:30 AM","Your alarm is ringing. Stop it within eight seconds for an early start.","STOP ALARM","alarm")
		"prep":
			card(660)
			label("Before you go",360,708,39,MINT)
			for i in 8:
				var key=["clothes","bag","lunch","pass","food","schedule","early","ready"][i]
				var val=[a.outfit,a.bag,a.lunch,a.pass_ok,a.food,a.schedule,a.early,false][i]
				var caption=["Office shirt","Backpack","Tiffin box","Railway pass","Breakfast","Check time","Leave early","Pack basics"][i]
				button("prep_"+key,caption,69+299*(i%2),759+78*(i/2),283,MINT if val else BLUE)
			label(s.notice if s.notice!="" else "Breakfast fills stamina. No pass? Use the left ticket lane.",360,1095,23,PALE)
			main("route","LEAVE HOME")
		"route": scene("09:15   •   Thane",c.main,"CATCH THE LOCAL","depart")
		"missed": scene("Another chance","No rush across the tracks. The next service gives you more time.","TRY AGAIN","retry")
		"arrival": scene("Dabba Design","Mira, your manager, waves from reception. You made it at "+Days.display(a.arrival)+".","MEET MIRA","office")
		"office":
			var kind=c.tasks[a.tasks]
			card(723)
			label(kind.capitalize()+"   •   Dabba Design",360,784,42,MINT)
			para("Remember this order. Need, Plan, Cost, Questions." if kind=="presentation" else "Help Mira with the "+kind+" challenge. Pick the right response on each card.",868)
			label(s.notice,360,977,24,CORAL)
			button("easy","RELAXED   •   NO TIMER" if d.easy else "TIMED   •   TAP FOR RELAXED",86,1029,548)
			main("work","START")
		"work": s.task.draw(self)
		"lunch":
			card(763)
			label("Lunch with Neela",360,827,44,MINT)
			para("Two lunches, two new friends. Neela saved you a seat." if a.lunch else "Forgot lunch? The canteen has a thali.",903)
			button("coffee","Chai break  + energy",74,1031,572)
			main("lunch","SHARE TIFFIN" if a.lunch else "LUNCH")
		"close": scene("Good work","Your first shift is done.","FINISH THE DAY","close")
		"summary": scene("Day complete","+%d XP     •     ₹%d earned     •     %d coins"%[a.xp,a.earned,a.coins],"NEXT DAY","nextday")
