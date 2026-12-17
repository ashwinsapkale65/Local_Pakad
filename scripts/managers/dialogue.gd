extends RefCounted
var lines=JSON.parse_string(FileAccess.get_file_as_string("res://resources/dialogue.json"))
var last={}
var next={}
var variants={}

func _init():
	for key in lines:
		var tag=key.get_slice("_",0)
		if not variants.has(tag): variants[tag]=[]
		variants[tag].append(key)

func choose(key,language,clock,force=false):
	if clock<next.get(key,0) and not force: return ""
	var choices=variants[key].duplicate()
	if choices.size()>1: choices.erase(last.get(key,""))
	var picked=choices.pick_random()
	last[key]=picked
	next[key]=clock+8
	return lines[picked][language]
