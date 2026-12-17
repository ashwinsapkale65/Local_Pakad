extends RefCounted
const NAMES=["Beginner","Regular Commuter","Office Rush","Mumbai Veteran"]
const MODES=["Office Rush","Rush Hour Challenge","Monsoon Challenge"]

static func rank(selection,mode,completed,history):
	var bias=0
	if history.size()>=3:
		if history.count(1)==0: bias=-1
		elif completed>=5 and not history.has(0) and selection>0: bias=1
	return clampi(selection+bias+int(mode==1 and selection>0),0,3)

static func density(flow,rank):
	return clampf(.92+rank*.063+(.07 if flow==2 else 0.0),.74,1.18)

static func assistance(r):
	# Ease the pace penalty in a tight finish, never raise difficulty mid-run.
	return 1.07 if r.remaining<(r.END-r.distance)/8.1+2 and r.plan.rank<2 else 1.0
