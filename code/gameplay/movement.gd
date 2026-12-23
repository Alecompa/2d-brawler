extends "res://code/gameplay/feature_settings.gd"

# Default, minimum, maximum, increment, switch shared by related rows.
const ROWS = {
	"Dash speed": [1350, 600, 2400, 50, "Dash"],
	"Dash ms": [110, 40, 250, 5, "Dash"],
	"Cling ms": [290, 50, 900, 10, "Cling"],
	"Wall kick": [720, 200, 1400, 20, "Wall jump"],
	"Wall rise": [890, 400, 1400, 10, "Wall jump"],
	"Slide speed": [830, 400, 1600, 10, "Slide"],
	"Slide ms": [240, 80, 600, 10, "Slide"],
	"Fall speed": [1550, 600, 2500, 50, "Fast fall"],
	"Carry %": [90, 0, 100, 5, "Momentum"],
	"Recoil %": [100, 0, 250, 5, "Recoil"],
	"Echoes": [3, 1, 6, 1, "Trail"],
	"Dust": [6, 2, 12, 1, "Dust"],
	"Squash ms": [70, 20, 180, 5, "Squash"],
	"Perfect ms": [45, 15, 75, 5, "Perfect"],
	"Stomp ms": [175, 75, 300, 25, "Stomp"],
	"Flop ms": [1250, 400, 2000, 50, "Flop"],
	"Crush width": [84, 40, 84, 4, "Crush"]
}
# Seconds after a slide before Down can start another one.
const SLIDE_REST = 0.3
# Duck Game style inertia for running, the same on the ground and in the
# air. Run accel reaches full speed in about 0.16 s. Letting go stops a cat
# in about 0.19 s and steering the other way sheds speed much faster.
const FRICTION = 0.83
const TURN = 2.6
# Speed above a run from knockback, recoil, a dash or a slide still bleeds
# off at the original rates, so weapons keep their reach.
const SHED = 8200.0
const AIR_SHED = 3900.0
# Terminal fall speed, about 22 body heights per second. Fast fall is separate.
const MAX_FALL = 960.0


func _init():
	super(ROWS)


func recoil(p, gun):
	if not enabled("Recoil"):
		return
	var force = preload("res://code/gameplay/combat.gd").KICK[gun] * values["Recoil %"] * 0.01
	if force <= 0:
		return
	p.dash = 0.0
	p.slide = 0.0
	p.v -= p.aim * force
	p.v.x = clampf(p.v.x, -2400, 2400)
	p.lock = 0.085 if gun in [3, 4] else 0.025


static func horizontal_rate(tune, dx, vx, ground):
	var accel = tune["Run accel"]
	if absf(vx) > tune.Speed and dx * vx >= 0:
		return SHED if ground else AIR_SHED
	if dx == 0:
		return accel * FRICTION
	if dx * vx < 0:
		return accel * TURN
	return accel


func wall_side(p, width):
	if p.pos.x <= 16:
		return -1
	if p.pos.x >= width - 16:
		return 1
	return 0


func advance(sim, p, keys, press, dx, dt):
	var t = sim.tune
	var down = keys & sim.DOWN
	var wall = wall_side(p, sim.bounds.x)
	var was_dashing = p.dash > 0
	var can_dash = sim.duel.dashes(sim)
	var easy = sim.duel.moves("Easy slide")
	var airborne = not p.ground
	p.dash = maxf(0, p.dash - dt) if can_dash else 0.0
	if was_dashing and p.dash <= 0:
		p.v.x = clampf(p.v.x, -t.Speed, t.Speed)
	# A positive timer counts down a slide. A negative one counts down the rest
	# after it, so tapping Down cannot chain slides into one endless glide.
	if not enabled("Slide"):
		p.slide = 0.0
	elif p.slide > 0 and easy:
		sim.duel.glissade(sim, p, down, dt)
	elif p.slide > 0:
		p.slide = -SLIDE_REST if p.slide <= dt else p.slide - dt
	else:
		p.slide = minf(0, p.slide + dt)
	p.lock = maxf(0, p.lock - dt)
	p.drop -= dt
	p.buffer -= dt
	p.coyote = t["Coyote ms"] * 0.001 if p.ground else p.coyote - dt
	if not wall or p.ground:
		p.cling = 0.0
	if press & sim.JUMP:
		if down and p.ground and p.slide <= 0 and not sim.duel.solid(sim, p):
			p.drop = 0.11
			p.coyote = -1
			p.buffer = -1
			p.slide = 0.0
		else:
			p.buffer = t["Buffer ms"] * 0.001
	if p.buffer >= 0 and (p.coyote >= 0 or (wall and enabled("Wall jump") and p.lock <= 0)):
		if p.coyote >= 0:
			p.v.y = -t.Jump * (1.2 if p.boost > 0 else 1.0) * sim.machines.fan_jump(sim, p)
			if p.slide > 0 and not enabled("Momentum"):
				p.v.x = clampf(p.v.x, -t.Speed, t.Speed)
		else:
			p.face = -wall
			p.v = Vector2(-wall * values["Wall kick"], -values["Wall rise"])
			p.lock = 0.105
		p.slide = 0.0
		p.dash = 0.0
		p.ground = false
		p.coyote = -1
		p.buffer = -1
		sim.emit("jump", p.pos, p.id)
	if easy:
		if p.ground and p.slide <= 0 and p.drop <= 0 and press & sim.DOWN and enabled("Slide"):
			sim.duel.slide(sim, p, dx, 0.0)
	elif (
		p.ground
		and p.slide == 0
		and press & sim.DOWN
		and not keys & sim.JUMP
		and dx
		and abs(p.v.x) > t.Speed * 0.35
		and enabled("Slide")
	):
		p.slide = values["Slide ms"] * 0.001
		p.v.x = dx * values["Slide speed"]
	p.crouch = p.ground and down and p.slide <= 0 and sim.duel.on("Crouch")
	if p.crouch:
		dx = 0
	# A second press in the air that nothing else used starts the glide.
	if p.ground or down or not keys & sim.JUMP or not sim.duel.on("Glide"):
		p.glide = 0.0
	elif p.glide > 0 or (press & sim.JUMP and p.buffer >= 0):
		p.glide += dt
	if not p.ground and press & sim.DASH and not p.spent and can_dash:
		p.spent = true
		p.dash = values["Dash ms"] * 0.001
		p.dash_start = p.pos
		p.v = Vector2(p.face * values["Dash speed"] * (1.35 if p.boost > 0 else 1.0), 0)
		p.coyote = -1
		p.lock = 0.0
	p.clinging = false
	p.diving = false
	if p.dash <= 0:
		if (
			not keys & sim.JUMP
			and p.v.y < -340
			and p.hook <= 0
			and p.swing <= 0
			and p.slam <= 0
			and p.launch_time <= 0
		):
			p.v.y = -340
		if p.slide <= 0 and p.lock <= 0:
			var rate = horizontal_rate(t, dx, p.v.x, p.ground)
			# Preserve excess speed only while steering with the impulse.
			if not p.ground and dx * p.v.x > t.Speed and enabled("Momentum"):
				rate *= 1.0 - values["Carry %"] * 0.01
			var pace = sim.duel.values["Back %"] * 0.01 if p.strafe and dx == -p.face else 1.0
			p.v.x = move_toward(p.v.x, dx * t.Speed * pace, dt * rate)
		p.diving = not p.ground and down and p.v.y >= 0 and p.drop <= 0 and enabled("Fast fall")
		p.v.y = minf(
			(
				p.v.y
				+ (
					dt
					* t.Gravity
					* sim.machines.gravity(sim, p.pos.x, p.pos.y - 22)
					* (0.5 if sim.party.glitch == 1 else 1.0)
				)
			),
			MAX_FALL
		)
		if p.glide > 0:
			p.v.y = minf(p.v.y, sim.duel.values["Glide fall"])
		if p.diving:
			p.v.y = values["Fall speed"]
		elif (
			not p.ground
			and wall
			and dx == wall
			and p.v.y >= 0
			and p.cling < values["Cling ms"] * 0.001
			and enabled("Cling")
		):
			p.clinging = true
			p.cling += dt
			p.v.y = 55
	var travel = p.v * dt
	if sim.map == sim.Arenas.RAIN:
		travel.x *= sim.machines.Variants.travel_scale(sim, p)
	var dest = p.pos + travel
	dest.x = clampf(dest.x, 16, sim.bounds.x - 16)
	if dest.x == 16 or dest.x == sim.bounds.x - 16:
		p.v.x = 0
		p.dash = 0.0
		p.slide = 0.0
	# The sky is open. Gravity brings every cat back, so a full jump from the
	# highest ledge may pass behind the score strip without hitting a ceiling.
	var y =sim.land_y(p.pos, dest) if p.drop <= 0 and p.dash <= 0 else 10000
	p.ground = y < 10000
	if p.ground:
		# Down held through the landing goes straight into a slide.
		if airborne and down and easy and p.slide <= 0 and enabled("Slide"):
			sim.duel.slide(sim, p, dx, p.v.y)
		if p.v.y > 420:
			p.land = 0.18
			p.land_pos = Vector2(dest.x, y)
		p.stride += abs(dest.x - p.pos.x) / 15.0
		dest.y = y
		p.v.y = 0
		p.spent = false
		p.clinging = false
		p.diving = false
		p.glide = 0.0
	else:
		p.slide = minf(0, p.slide) if easy else 0.0
		p.crouch = false
	p.pos = dest
