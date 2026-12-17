extends RefCounted
# Only these locations currently have a playable station scene.
const IMPLEMENTED=["kopar_khairane","thane","ghansoli"]
const SPEAKERS=[306,328,356,385,414,444,466]
var station="kopar_khairane"
var game
var voice

func _init(owner_game,manager):
	game=owner_game
	voice=manager

func announce(tag,location=""):
	if location=="": location=station
	if location not in IMPLEMENTED or station!=location: return false
	if tag=="next" and game.city.train.schedule.display!="09:15": return false
	if game.city.train.schedule.destination!="THANE" and tag not in ["station_id","safety","close","depart"]: return false
	if tag=="station_id": return voice.request(tag,source(),location)
	if tag in ["change","platform"]: tag+=str(game.rush.station.platform)
	if tag=="next" and not game.passed: return false
	# On-board announcements follow the coach, not a platform speaker.
	return voice.request(tag,null if tag=="next" else source())

func source():
	var d=game.rush.distance
	var at=SPEAKERS[0]
	for pos in SPEAKERS:
		if absf(d-pos)<absf(d-at): at=pos
	if d<278: return null
	return Vector3(game.rush.station.side*2.6,game.city.height(at)+3.6,-at)
