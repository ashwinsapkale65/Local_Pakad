extends RefCounted
const VERSION=3
const Days=preload("res://scripts/story/schedule.gd")
const DEFAULTS={
	"life":{},"version":VERSION,"wallet":0,"best":[0,0,0],"completed":0,"caught":0,"missed":0,
	"fastest":0.0,"combo":0,"history":[],"mode":0,"rank":1,"ranks":[1,1,1],"flow":-1,"weather":-1,
	"quality":2,"effects":2,"language":0,"fov":1,"reduced":false,"audio":true,
	"speech_lang":0,"caption_lang":0,"captions":true,"caption_size":1,"quiet":false,"mute_chat":false,"intros":true,"volumes":[80,40,80,80,60,100,80],"preview":0
}
var data=DEFAULTS.duplicate(true)
var file="user://commute_v2.json"
var read_only=false

func _init(path="user://commute_v2.json"):
	file=path

func valid(record):
	if typeof(record)!=TYPE_DICTIONARY or record.get("version")!=VERSION: return false
	for key in DEFAULTS:
		if not record.has(key): return false
		match typeof(DEFAULTS[key]):
			TYPE_DICTIONARY:
				if typeof(record[key])!=TYPE_DICTIONARY: return false
				if not record[key].is_empty() and not Days.valid(record[key]): return false
			TYPE_ARRAY:
				if typeof(record[key])!=TYPE_ARRAY: return false
				for v in record[key]:
					if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or v<0: return false
			TYPE_BOOL:
				if typeof(record[key])!=TYPE_BOOL: return false
			_:
				if typeof(record[key]) not in [TYPE_FLOAT,TYPE_INT]: return false
	if record.ranks.size()!=3: return false
	for value in record.ranks:
		if value>3 or value!=floor(value): return false
	if record.best.size()!=3 or record.volumes.size()!=7 or record.history.size()>4: return false
	for key in ["wallet","caught","missed","completed","combo","fastest"]:
		if record[key]<0: return false
	for vol in record.volumes:
		if vol>100: return false
	for k in DEFAULT_MAX:
		if record[k]!=floor(record[k]) or record[k]<(-1 if k in ["weather","flow"] else 0) or record[k]>DEFAULT_MAX[k]: return false
	return true

const DEFAULT_MAX={"speech_lang":2,"caption_lang":2,"caption_size":2,"mode":2,"rank":3,"flow":4,"weather":5,"quality":2,"effects":2,"language":1,"fov":2,"preview":3}

func parse(path):
	var document=JSON.new()
	if document.parse(FileAccess.get_file_as_string(path))!=OK: return null
	var value=document.data
	if typeof(value)==TYPE_DICTIONARY:
		if value.get("version",0)==2:
			value.version=VERSION
			value.life={}
		for key in ["speech_lang","caption_lang","captions","caption_size","quiet","mute_chat","intros"]:
			if not value.has(key): value[key]=DEFAULTS[key]
		if typeof(value.get("volumes"))==TYPE_ARRAY and value.volumes.size()==5:
			value.volumes.append_array([100,80])
		value.erase("spoken")
		if not value.has("ranks") and value.has("rank"):
			value.ranks=[value.rank,value.rank,value.rank]
	return value

func read(legacy="user://local.cfg"):
	data=DEFAULTS.duplicate(true)
	for path in [file,file+".bak",file+".tmp"]:
		if not FileAccess.file_exists(path): continue
		var value=parse(path)
		if not valid(value): continue
		data=value
		for key in DEFAULTS:
			if typeof(DEFAULTS[key])==TYPE_INT: data[key]=int(data[key])
		for arr in [data.volumes,data.best,data.history,data.ranks]:
			for i in arr.size(): arr[i]=int(arr[i])
		return
	var cfg=ConfigFile.new()
	if FileAccess.file_exists(legacy) and cfg.load(legacy)==OK:
		for key in ["best","wallet","language","fov","audio","low"]:
			var section="run" if key in ["best","wallet"] else "pref"
			if not cfg.has_section_key(section,key): continue
			var v=cfg.get_value(section,key)
			if v==null: continue
			if key=="audio" and typeof(v)==TYPE_BOOL: data.audio=v
			if key=="low" and typeof(v)==TYPE_BOOL: data.quality=0 if v else 2
			if typeof(v)!=TYPE_INT: continue
			if key=="best": data.best[0]=maxi(v,0)
			elif key=="wallet": data.wallet=maxi(v,0)
			elif key in ["language","fov"]: data[key]=clampi(v,0,DEFAULT_MAX[key])

func write():
	if read_only: return true
	if not valid(data): return false
	var temp=file+".tmp"
	var output=FileAccess.open(temp,FileAccess.WRITE)
	if not output: return false
	output.store_string(JSON.stringify(data))
	output.flush()
	output.close()
	if not valid(parse(temp)): return false
	if FileAccess.file_exists(file) and valid(parse(file)):
		if DirAccess.copy_absolute(file,file+".bak")!=OK: return false
	return DirAccess.rename_absolute(temp,file)==OK

func record(r,won,mode):
	data.completed+=1
	data.wallet+=r.coins
	data.combo=maxi(data.combo,r.stats.maximum)
	if won:
		data.caught+=1
		if data.fastest<=0 or r.journey_time<data.fastest: data.fastest=r.journey_time
	else: data.missed+=1
	data.history.append(int(won))
	if data.history.size()>4: data.history.pop_front()
	var improved=r.score>data.best[mode]
	data.best[mode]=maxi(data.best[mode],r.score)
	return improved
