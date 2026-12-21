extends RefCounted

const Sprint = preload("res://tests/fixtures/sprint.gd")
const S = Sprint.S
const R = S.RIGHT
const L = S.LEFT
const J = S.JUMP
const RJ = R | J
const LJ = L | J
const LD = L | S.DASH
const DROP = RJ | S.DOWN
const G = S.GRAB
const H = S.FIRE

# Two ways back from the final guard. The dash skips the long approach.
const CLIMB = [
	[R,58],[R | G,1],[R,6],[RJ,70],[R,8],[R | G,1],[R,9],[RJ,63],[R,24],[R | G,1],[R,2]
]
const HEIST = CLIMB + [[L,35],[LJ,32],[LD,1],[L,71],[LJ,100]]
const STROLL = CLIMB + [[L,53],[LJ,98],[L,12],[LJ,100]]
const ALARM = [[R,58],[R | G,1],[0,5],[H,1]]

# Shoot from the floor, then the middle shelf and finally the top shelf.
const TOWERS = [[H,1],[R,15],[RJ,72],[H,1],[LJ,32]]
const BLITZ = TOWERS + [[0,44],[H,1],[0,20]]
const STEADY = TOWERS + [[0,145],[H,1],[0,20]]
const AMBUSH = [[S.DOWN,260]]

# Take the left guard in mid-air before dropping to the bottom right.
const VAULT = [
	[RJ,30],[RJ | G,1],[RJ,41],[R,15],[DROP,3],[R,138],[R | G,1],[R,28],
	[L,27],[LJ,65],[L,12],[RJ,75],[R,31],[R | G,1],[R,3],
	[L,27],[LJ,27],[LD,1],[L,68],[LJ,38],[LD,1],[L,37],[0,36],
	[DROP,4],[R,55],[DROP,4],[R,200]
]
const DETOUR = [
	[R,228],[R | G,1],[R,3],[L,35],[LJ,34],[LD,1],[L,60],[L | G,1],[L,43],
	[R,26],[RJ,40],[R,40],[RJ,11],[R,92],[R | G,1],[R,7],
	[L,30],[LJ,25],[LD,1],[L,74],[LJ,80],[0,30],[DROP,4],[R,55],[DROP,4],[R,200]
]
const SIREN = [[R,228],[R | G,1],[0,10],[L | H,1],[0,8]]

# Enemies expose the firing port for 94 ticks. Wait one more cycle for silver.
const DUEL = [[H,1],[R,15],[RJ,72],[0,70],[H,1],[LJ,25],[0,142],[J,99]]
const BREACH = DUEL + [[H,1],[0,20]]
const SECOND_CHANCE = DUEL + [[0,137],[J,99],[H,1],[0,24]]

const CASES = [
	[["heist", HEIST, 468, "Clear"], ["alarm", ALARM, 65, "Alarm!"], ["stroll", STROLL, 492, "Clear"]],
	[["blitz", BLITZ, 174, "Clear"], ["ambush", AMBUSH, 251, "Hit!"], ["steady", STEADY, 275, "Clear"]],
	[["vault", VAULT, 966, "Clear"], ["siren", SIREN, 241, "Alarm!"], ["detour", DETOUR, 1122, "Clear"]],
	[["breach", BREACH, 440, "Clear"], ["blocked", AMBUSH, 208, "Hit!"], ["second_chance", SECOND_CHANCE, 677, "Clear"]]
]


# Place live blaster shots inside hurtboxes to exercise same-tick arbitration.
# These forced states test verdicts only. Medal runs above use unedited inputs.
static func impact(s, source, target):
	var shot = s.combat.projectile(s, s.players[source], Vector2.ZERO, 1.0)
	shot.pos = s.players[target].pos - Vector2(0, 22)


static func verify(check: Callable):
	var Attempt = preload("res://code/gameplay/challenges/attempt.gd")
	var s = S.new()
	var a = Attempt.new(Attempt.Rivals.Nine)
	for tick in [1, a.room.LIMIT]:
		a.reset(s, 0)
		a.ticks = tick - 1
		for i in range(1, 4):
			impact(s, 0, i)
		a.step(s, R)
		check.call(a.verdict == "Clear" and a.crossings == [tick, tick, tick],
			"Simultaneous player shots score three KOs on tick %d" % tick)
	a.reset(s, 0)
	a.ticks = a.room.LIMIT - 1
	a.step(s, R)
	check.call(a.verdict == "Time up", "Nine Seconds expires on tick 1080 without a clear")
	a.reset(s, 0)
	impact(s, 1, 0)
	for i in range(1, 4):
		impact(s, 0, i)
	a.step(s, R)
	check.call(a.verdict == "Hit!" and not a.passed and s.players.all(func(p): return not p.alive),
		"A simultaneous trade voids the clear")
	a.reset(s, 0)
	impact(s, 1, 2)
	a.step(s, R)
	check.call(a.verdict == "Stray hit" and not a.passed, "A rival's shot earns no KO")
	a = Attempt.new(Attempt.Rivals.Burglar)
	a.reset(s, 0)
	var p = s.players[0]
	s.combat.loose(s, p.pos - Vector2(0, 16), 0, 1)
	a.step(s, G)
	check.call(p.gun == 0 and not a.passed, "A loose blaster earns no key")
	a = Attempt.new(Attempt.Rivals.ALTS[1])
	var start = a.room.FIRE_AT[0]
	var end = start + Attempt.Rivals.WINDOW
	for tick in [start - 1, start, end - 1, end]:
		a.reset(s, 0)
		a.ticks = tick - 1
		var q = s.players[1]
		var shot = s.combat.projectile(s, s.players[0], Vector2(3000, 0), 1.0)
		shot.pos = q.pos - Vector2(33, 22)
		a.step(s, R)
		var guarded = tick < start or tick >= end
		check.call(q.alive == guarded and a.passed == int(not guarded),
			"The first shield drops for exactly 94 ticks, boundary at tick %d" % tick)
