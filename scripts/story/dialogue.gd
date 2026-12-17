extends RefCounted
static func tag(page:String,a:Dictionary,s)->String:
	if page in ["journal","career","week"]: return "life_"+page
	if a.is_empty(): return ""
	if page=="work": return "life_"+s.task.task
	if page=="bonus": return "life_extra"
	if page=="celebrate": return "life_diwali" if a.festival=="Diwali" else "life_festival"
	if page=="homecoming": return "life_dinner" if a.id==9 else "life_home"
	if page=="return": return "life_overtime" if a.id==9 else "life_evening"
	if page=="travel": return "life_night" if a.leg=="evening" else "life_regular"
	if page in ["missed","promotion","legend","transfer","pay"]: return "life_"+page
	if a.festival=="Diwali" and page in ["opening","lunch","summary","side","route"]:
		return "life_diwali_"+("open" if page=="opening" else page)
	if a.kind not in ["Story","Festival","Replay"]:
		if page=="opening": return "life_commute" if a.kind=="Daily Commute" else "life_life"
		if page=="office": return "life_"+s.chapter.tasks[a.tasks]
		if page=="summary": return "life_home"
		if page=="lunch": return "life_coffee"
		return {"alarm":"ch2_alarm","route":"life_auto","prep":"life_food","arrival":"life_career","close":"life_extra","side":"life_friend"}.get(page,"")
	if page=="arrival" and not a.on_time: return "life_career"
	if page=="lunch" and not a.lunch: return "life_coffee"
	if page=="close" and a.id==5: return "life_save"
	if page in ["opening","alarm","prep","side","route","arrival","office","lunch","close","summary"]:
		return "ch%d_%s"%[a.id,page]
	return ""

static func speak(s,tag_name:String):
	if tag_name=="": return
	var v=s.game.audio.voice
	v.enter("story",s.game.preview)
	v.request(tag_name,null,"",true)
