extends SceneTree
const Save=preload("res://scripts/managers/save.gd")
var failures=0
func check(ok):
	if not ok: failures+=1

func _initialize():
	var path="user://test_%d.json"%Time.get_ticks_usec()
	var legacy=path+".old"
	var c=ConfigFile.new()
	c.set_value("run","wallet",81)
	c.set_value("run","best",7070)
	c.set_value("pref","low",true)
	c.save(legacy)
	var s=Save.new(path)
	s.read(legacy)
	check(s.data.wallet==81 and s.data.best==[7070,0,0] and s.data.quality==0)
	s.data.mode=2
	s.data.speech_lang=1
	s.data.caption_lang=2
	s.data.volumes[5]=40
	s.data.mute_chat=true
	s.data.quiet=true
	s.data.captions=false
	s.data.ranks=[0,1,3]
	s.data.rank=3
	s.data.best[2]=8200
	s.data.volumes[1]=60
	check(s.write())
	var t=Save.new(path)
	t.read(legacy)
	check(t.data.ranks==[0,1,3])
	check(t.data.speech_lang==1 and t.data.caption_lang==2 and t.data.volumes[5]==40 and t.data.quiet and t.data.mute_chat and not t.data.captions)
	check(t.data.mode==2 and t.data.best==[7070,0,8200] and t.data.volumes[1]==60)
	t.data.wallet+=20
	check(t.write())
	var broken=FileAccess.open(path,FileAccess.WRITE)
	broken.store_string("{")
	broken.close()
	t.read(legacy)
	check(t.data.wallet==81 and t.data.mode==2)
	check(t.write())
	t.read(legacy)
	check(t.data.best[2]==8200)
	var early=t.data.duplicate(true)
	early.erase("ranks")
	early.spoken=false
	early.volumes.resize(5)
	early.erase("speech_lang")
	var out=FileAccess.open(path,FileAccess.WRITE)
	out.store_string(JSON.stringify(early))
	out.close()
	t.read(legacy)
	check(t.data.ranks==[3,3,3] and t.data.volumes.size()==7 and t.data.speech_lang==0)
	t.data.mode=1.5
	check(not t.write())
	for file in [path,path+".bak",legacy]: DirAccess.remove_absolute(file)
	print("Save failures ",failures)
	quit(failures)
