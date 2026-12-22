extends RefCounted

# Plain JSON views of a simulation for headless clients. Positions use
# simulation units: four per art pixel, x to the right and y downward.
const Arenas = preload("res://assets/maps/arenas.gd")
const Combat = preload("res://code/gameplay/combat.gd")


static func weapon(gun):
	if gun == Combat.BOX:
		return "Box"
	return Combat.NAMES[gun] if gun >= 0 and gun < Combat.NAMES.size() else null


static func arena(sim):
	return {"id": sim.map, "name": Arenas.NAMES[sim.map] if sim.map >= 0 else ""}


static func players(sim):
	var result = []
	for p in sim.players:
		result.append(
			{
				"id": p.id,
				"pos": plain(p.pos),
				"velocity": plain(p.v),
				"facing": p.face,
				"alive": p.alive,
				"on_ground": p.ground,
				"weapon": weapon(p.gun),
				"ammo": p.ammo,
				"aim": plain(p.aim),
				"dashing": p.dash > 0,
				"sliding": p.slide > 0,
				"stunned": p.stun > 0,
				"in_bubble": p.bubble > 0,
				"clinging": p.clinging
			}
		)
	return result


static func loot(sim):
	var result = []
	for item in sim.loot:
		result.append(
			{
				"pos": plain(item.pos),
				"weapon": weapon(item.gun),
				"ammo": item.ammo,
				"ready": item.wait <= 0,
				"gold": item.get("gold", false)
			}
		)
	return result


static func shots(sim):
	var result = []
	for shot in sim.shots:
		result.append(
			{
				"pos": plain(shot.pos),
				"velocity": plain(shot.v),
				"weapon": weapon(shot.gun),
				"owner": shot.owner
			}
		)
	return result


# Ledges are [left x, top y, right x]. Surfaces add moving machinery.
static func geometry(sim):
	return {
		"arena": arena(sim),
		"bounds": plain(sim.bounds),
		"ledges": plain(sim.floors.map(func(f): return [f[0], f[1], f[2]])),
		"surfaces": plain(sim.machines.surfaces.map(func(f): return [f[0], f[1], f[2]])),
		"units": "4 simulation units per art pixel, y grows downward"
	}


static func event(e, tick):
	return {"tick": tick, "kind": e[0], "pos": plain(e[1]), "player": e[2]}


static func plain(value):
	match typeof(value):
		TYPE_VECTOR2, TYPE_VECTOR2I:
			return [snappedf(value.x, 0.01), snappedf(value.y, 0.01)]
		TYPE_FLOAT:
			return snappedf(value, 0.001) if is_finite(value) else null
		TYPE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_VECTOR2_ARRAY:
			var items = []
			for item in value:
				items.append(plain(item))
			return items
		TYPE_DICTIONARY:
			var fields = {}
			for key in value:
				fields[str(key)] = plain(value[key])
			return fields
	return value
