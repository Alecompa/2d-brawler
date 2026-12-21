extends RefCounted

# A read-only presentation of a recorded frame for the regular world renderer.
# The separate match owns its geometry. No input, AI or combat ticks run here.
var sim = preload("res://code/gameplay/match.gd").new()
var collection = {"looks":[]}
var sky
var hitboxes = false
var mode = "play"
var clock_time = 0.0
var sparks = []
var lifts = []
var rings = []
var origin = Vector2.ZERO
var zoom = 1.0
var bots = 0


func seat_tag(id):
	return ("B" if bots & (1 << id) else "P") + str(id + 1)


func render_fraction():
	return 1.0


func screen_pos(body):
	return (body.pos * 0.25).round()


func load_frame(g, frame, focus, push):
	sky = g.sky
	bots = frame.get("bots", 0)
	sim.teams.restore(frame.get("teams", []))
	sim.potato.restore(frame.get("potato", []))
	sim.party.glitch = frame.get("glitch", 0)
	sim.party.rules = g.sim.party.rules
	sim.party.skins = frame.get("skins",g.sim.party.skins)
	collection.looks = frame.get("looks",g.collection.looks)
	sim.party.toy_ready = frame.toy
	sim.combat.preview = frame.get("preview", g.sim.combat.preview)
	sim.movement.values = frame.get("movement_values", g.sim.movement.values)
	sim.movement.disabled = frame.get("movement_disabled", g.sim.movement.disabled)
	sim.tune = g.sim.tune
	sim.combat.values = frame.get("combat_values", g.sim.combat.values)
	if sim.map != frame.map:
		sim.map = frame.map
		sim.machines.reset(sim)
		sim.scenery.reset(sim)
	sim.scenery.broken = frame.broken
	sim.machines.restore(sim, frame.machines)
	sim.players = frame.players
	sim.shots = frame.shots
	sim.loot = frame.loot
	sim.elapsed = frame.elapsed
	sparks = frame.sparks
	rings = frame.rings
	lifts = frame.lifts
	clock_time = frame.clock
	# Keep the approach in the recorded composition, then follow the contact.
	zoom = frame.zoom
	origin = frame.origin
	if g.camera.dynamic and push > 0:
		var size = sim.bounds * 0.25
		# Keep the surviving shooter in frame as well as the victim.
		var low = focus
		var high = focus
		for p in sim.players:
			if p.alive:
				var pos = screen_pos(p) - Vector2(0, 7)
				low = low.min(pos)
				high = high.max(pos)
		var span = (high - low).max(Vector2.ONE)
		var close = clampf(minf(260 / span.x, 106 / span.y), 320 / size.x, 1.75)
		var half = Vector2(160, 90) / close
		var target = ((low + high) * 0.5).clamp(half, size - half)
		origin = origin.lerp(Vector2(160, 90) - target * close, push)
		zoom = lerpf(zoom, close, push)
