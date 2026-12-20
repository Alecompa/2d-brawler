extends RefCounted

# A series starts on Play and lasts through direct rematches.
var games = 0
var wins = [0, 0, 0, 0]
var points = [0, 0, 0, 0]
var leader = -1
var streak = 0


func reset():
	games = 0
	wins.fill(0)
	points.fill(0)
	leader = -1
	streak = 0


func record(scores, winner):
	if winner < 0:
		return
	games += 1
	for i in scores.size():
		points[i] += scores[i]
	wins[winner] += 1
	streak = streak + 1 if leader == winner else 1
	leader = winner


func snapshot():
	return [games, wins.duplicate(), points.duplicate(), leader, streak]


func restore(data):
	games = data[0]
	wins = data[1]
	points = data[2]
	leader = data[3]
	streak = data[4]
