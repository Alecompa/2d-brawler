extends "res://code/gameplay/feature_settings.gd"

# The duel rules. Every rule has its own row and switch, so the old and the new
# behaviour can be compared while playing. Versus turns the set on. Arcade,
# Challenges and bare simulations keep the rules they were built for. Hot Potato
# takes only the slide and goes without the dash.
const ROWS = {
	"Shots %": [300, 100, 400, 25, "Fast shots"],
	"Queue ms": [150, 20, 300, 10, "Shot queue"],
	"Raise ms": [50, 0, 300, 10, "Level aim"],
	"Climb deg": [26, 5, 45, 1, "Climb"],
	"Hook deg": [45, 0, 90, 5, "Hook up"],
	"Blade px": [64, 48, 150, 2, "Short blade"],
	"Throw lift": [95, 0, 400, 5, "Y throws"],
	"Knock": [300, 100, 800, 20, "Disarm"],
	"Glide fall": [165, 60, 500, 5, "Glide"],
	"Crouch": [32, 22, 43, 1, "Crouch"],
	"Back %": [100, 50, 100, 5, "Walk back"],
	"Limp ms": [300, 100, 1500, 50, "Dive KO"],
	"Base gap": [60, 0, 200, 10, "Solid base"],
	"Refill s": [10, 2, 30, 1, "Far guns"],
	"Gun kinds": [4, 1, 4, 1, "Own guns"],
	"Win ms": [1650, 500, 4000, 50, "Win fuse"],
	"Rest ms": [5000, 2000, 9000, 250, "Long rest"],
	"Meow up %": [6, 0, 20, 1, "Free meow"],
	"See ms": [300, 0, 600, 20, "Fair bots"],
	"Hunt %": [55, 0, 100, 5, "Fair bots"],
	"Slide drag": [1400, 400, 4000, 100, "Easy slide"],
	"Slide fall %": [20, 0, 60, 5, "Easy slide"]
}
const BLASTER = 0
const BOW = 1
const RICO = 5
const BLADE = 6
const BAT = 7
const HOOK = 9
const ROCKET = 12
# Bullets fly at the full percentage. An arrow keeps its arc and a ricochet comes
# straight back at the shooter, so those two gain half of it.
const BULLETS = [BLASTER, 3, 4, RICO]
const HALF = [BOW, RICO]
# Thrown blades, bats, boomerangs and lids kill. Anything else only disarms.
const DEADLY = [BLADE, BAT, 10, 11]
# The gun whose barrel climbs while it is fired fast.
const CLIMBER = RICO
const LUNGE = 0.25  # Part of the blade's reach that comes from the step forward.
const STEP = 0.085
const MOVING = 20.0  # Slower than this is standing still.
const CREEP = 120.0  # A slide this slow is over.
const SHELTER = 0.65  # Seconds without a second dive after getting up.
const MEOW_TOP = 8
var active = false
var asleep = false  # Hot Potato is a chase without weapons.


func _init():
	super(ROWS)


func on(feature):
	return active and not asleep and not disabled.has(feature)


# The ways to move also hold in Hot Potato, which has no weapons.
func moves(feature):
	return active and not disabled.has(feature)


# The button that walks backwards was the air dash. It cannot be both.
func dashes(sim):
	return sim.movement.enabled("Dash") and not moves("Walk back")


# Down slides as soon as the cat moves on a floor. A dive that lands turns part
# of its fall into speed. Without a rest since the last slide there is no push,
# only the speed the cat already has.
func slide(sim, p, dx, fall):
	if absf(p.v.x) < MOVING:
		return
	var speed = absf(p.v.x)
	if p.slide == 0:
		speed = maxf(speed, sim.movement.values["Slide speed"] + fall * values["Slide fall %"] * 0.01)
	p.v.x = speed * (dx if dx else signf(p.v.x))
	p.slide = sim.movement.values["Slide ms"] * 0.001
	p.crouch = false


# A tap gives a short slide. Holding Down keeps it going until the speed is gone.
func glissade(sim, p, down, dt):
	p.v.x = move_toward(p.v.x, 0, values["Slide drag"] * dt)
	p.slide -= dt
	if absf(p.v.x) < CREEP or (p.slide <= 0 and not down):
		p.slide = -sim.movement.SLIDE_REST
	elif p.slide <= 0:
		p.slide = dt


func seconds(name):
	return values[name] * 0.001


static func fresh():
	return {glide = 0.0, crouch = false, strafe = false, limp = false, climb = 0.0, queue = 0.0, purr = 0}


func shot_scale(gun):
	if not on("Fast shots"):
		return 1.0
	var full = values["Shots %"] * 0.01
	return (1.0 + full) * 0.5 if gun in HALF else full if gun in BULLETS else 1.0


# Runs before the cat moves, on the host and in a guest's own prediction.
func prepare(sim, p, keys, press, dt):
	p.queue = maxf(0, p.queue - dt)
	if press & sim.FIRE and p.cd > 0 and p.gun >= 0 and on("Shot queue"):
		p.queue = seconds("Queue ms")
	# The barrel drops back once the gun is ready again.
	if p.cd <= 0:
		p.climb = maxf(0, p.climb - dt * 5.0 * values["Climb deg"])
	p.strafe = bool(keys & sim.DASH) and on("Walk back")


# Shots go level. Gliding turns the gun straight up by itself.
func aim(sim, p, keys):
	if p.gun == ROCKET and keys & sim.DOWN and keys & sim.FIRE:
		return Vector2.DOWN
	if p.glide > seconds("Raise ms") and p.gun not in [BLADE, BAT]:
		return Vector2.UP
	var side = Vector2(p.face, 0)
	if p.gun == HOOK and on("Hook up"):
		return side.rotated(-p.face * deg_to_rad(values["Hook deg"]))
	if p.gun == CLIMBER and on("Climb") and p.climb > 0:
		return side.rotated(-p.face * deg_to_rad(minf(90, p.climb)))
	return side


func climbs(p):
	if p.gun == CLIMBER and on("Climb") and on("Level aim"):
		p.climb = minf(90, p.climb + values["Climb deg"])


# Loose gear that flies a little before it rests on the ground.
func fling(sim, pos, gun, ammo, v):
	var before = sim.loot.size()
	sim.combat.loose(sim, pos, gun, ammo)
	if gun >= 0 and ammo > 0 and before <= sim.loot.size():
		sim.loot.back().vy = v.y
		sim.loot.back().vx = v.x


func disarm(sim, shot, q, spot):
	var side = signf(shot.v.x) if shot.v.x else float(-q.face)
	sim.combat.clear_action(q)
	fling(sim, q.pos - Vector2(0, 26), q.gun, q.ammo, Vector2(side * 230, -430))
	q.gun = -1
	q.ammo = 0
	sim.combat.launch(q, Vector2(side, -0.5) * values["Knock"], 0.1)
	fling(sim, spot, shot.gun, shot.ammo, Vector2(-side * 90, -200))
	sim.emit("bonk", spot, q.id)


# A dive on the head leaves the victim limp, with the gun lying beside it.
func floor_cat(sim, q):
	sim.combat.clear_action(q)
	fling(sim, q.pos - Vector2(0, 20), q.gun, q.ammo, Vector2(-q.face * 110, -220))
	q.gun = -1
	q.ammo = 0
	q.limp = true
	q.flop = 0.001
	q.stun = 0.0
	q.slide = 0.0
	q.crouch = false
	q.glide = 0.0
	q.stomp_guard = SHELTER


func gets_up(sim, p, keys, press, dt):
	var wait = seconds("Limp ms")
	return p.flop >= wait and (press & sim.JUMP or (keys & sim.JUMP and p.flop - dt < wait))


# A floor with nothing under it is solid, so nobody drops out of the arena.
func solid(sim, p):
	if not on("Solid base"):
		return false
	for f in sim.machines.surfaces:
		if not sim.machines.on_floor(p.pos, f):
			continue
		for under in sim.machines.surfaces:
			if under[1] > f[1] + 4 and minf(f[2], under[2]) - maxf(f[0], under[0]) > values["Base gap"]:
				return false
		return true
	return false


# Seconds that the result stays up, so a round starts "Rest ms" after the last kill.
func result_time(sim, normal, ready):
	if not on("Long rest"):
		return normal
	var burned = seconds("Win ms") if on("Win fuse") and sim.winner >= 0 else 0.0
	return maxf(normal, seconds("Rest ms") - burned - ready)
