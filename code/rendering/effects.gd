extends RefCounted

const Contacts = preload("res://code/rendering/contacts.gd")
const MAX_SPARKS = 320


static func update(g, dt):
	# Compact in drawing order so overlapping particles keep their layers.
	var kept = 0
	for i in g.sparks.size():
		var s = g.sparks[i]
		s.life -= dt
		if s.life <= 0:
			continue
		var dest = s.p + s.v * dt
		if s.kind != "ghost":
			if s.v.y > 0:
				var y = g.sim.land_y(s.p, dest)
				if y < 10000:
					dest.y = y - 1
					s.v *= Vector2(0.65, -0.45)
			s.v.y += 1050 * dt
		s.p = dest
		if kept != i:
			g.sparks[kept] = s
		kept += 1
	g.sparks.resize(kept)
	for i in range(g.rings.size() - 1, -1, -1):
		var ring = g.rings[i]
		ring.life -= dt
		if ring.life <= 0:
			g.rings.remove_at(i)


static func spawn(g, e):
	var sim = g.sim
	var kind = e[0]
	if kind in ["break", "collapse"]:
		debris(g, e)
		return
	if kind in ["empty", "dry", "alarm"]:
		return
	if kind == "heart":
		g.sparks.append({kind = kind, p = e[1], v = Vector2(0, -280), life = 0.46, c = g.PINK})
		return
	if kind == "magnet":
		g.rings.append(
			{
				kind = kind,
				p = e[1],
				end = e[3],
				gun = e[4],
				radius = sim.combat.values["Magnet dist"],
				life = Contacts.LIFE
			}
		)
	if kind == "burst":
		g.rings.append({kind = kind, p = e[1], outgoing = e[3], life = Contacts.LIFE})
	if kind == "swap":
		for point in [e[1], e[3]]:
			g.rings.append({kind = kind, p = point, life = Contacts.LIFE})
	if kind in ["boom", "detonate"]:
		var radius = e[3] if kind == "detonate" else sim.tune["Blast radius"]
		g.rings.append({p = e[1], life = 0.24, radius = radius})
		for particle in g.sparks:
			var delta = particle.p - e[1]
			if delta.length() < radius and particle.kind != "ghost":
				particle.v += delta.normalized() * 420
	if not sim.combat.enabled("Sparks"):
		return
	if (
		kind in ["catch", "perfect", "stomp", "bonk", "bank", "block", "return"]
		and sim.combat.values["Sparks %"] > 0
	):
		var outgoing = e[3] if e.size() > 3 else Vector2.UP
		g.rings.append({kind = kind, p = e[1], life = Contacts.LIFE, outgoing = outgoing})
	if kind == "shell":
		g.sparks.append(
			{kind = kind, p = e[1], v = Vector2(-e[3] * 150, -240), life = 0.82, c = g.GOLD}
		)
		return
	var tint = g.GOLD if e[2] < 0 else g.COLORS[e[2]]
	if kind in ["blop", "bubble", "trap"]:
		tint = Color("7bfaff")
	if kind in ["unbox", "shock", "sizzle", "perfect", "riposte", "stomp", "crush"]:
		tint = g.GOLD
	if kind == "ko":
		g.sparks.append({p = e[1], v = Vector2(0, -95), kind = "ghost", life = 0.68, c = tint})
	var big = kind in ["unbox", "ko", "boom", "detonate", "bonk"]
	var count = roundi((24 if big else 6) * sim.combat.values["Sparks %"] * 0.01)
	for i in count:
		var v = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(70, 420 if big else 160)
		if kind == "unbox":
			v.y = -absf(v.y) - 80
			tint = [g.GOLD, g.MINT, g.PINK, g.MILK][i % 4]
		elif kind in ["boom", "detonate"]:
			v *= 1.5
			tint = g.GOLD if i % 2 else Color("ff6230")
		elif kind in ["catch", "steal", "hook", "stomp", "perfect", "crush"]:
			v.y = -abs(v.y) - 90
		elif kind == "bank":
			v.y = -abs(v.y) * 1.5
		elif kind == "fire":
			v += sim.players[e[2]].aim * 260
		g.sparks.append(
			{
				kind = kind,
				p = e[1],
				v = v,
				life = randf_range(0.1, 0.44),
				c = g.MILK if i % 3 == 0 else tint
			}
		)


static func debris(g, e):
	var sim = g.sim
	var collapse = e[0] == "collapse"
	var material = sim.scenery.CRATE if collapse else e[3]
	if not sim.combat.enabled("Sparks"):
		return
	var count = 36 if collapse else 16
	for i in roundi(count * sim.combat.values["Sparks %"] * 0.01):
		var offset = randf_range(-0.5, 0.5) * e[3] if collapse else 0.0
		var v = Vector2(randf_range(-310, 310), randf_range(-470, -80))
		var c = g.MILK if i % 4 == 0 else sim.scenery.COLORS[material]
		g.sparks.append(
			{
				p = e[1] + Vector2(offset, 0),
				v = v,
				c = c,
				life = randf_range(0.35, 0.82),
				kind = "debris",
				material = material
			}
		)
