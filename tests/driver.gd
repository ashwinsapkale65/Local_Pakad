extends RefCounted

static func lane(r):
	var decision=r.station.navigation_lane(r.distance)
	if decision!=9: return decision
	for row in r.rows:
		if r.distance<=row[0]+4: return row[4]
	return r.station.side

static func steer(game):
	var target=lane(game.rush)
	if game.rush.lane!=target:
		game.command("right" if game.rush.lane<target else "left")
