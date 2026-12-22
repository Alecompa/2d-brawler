extends RefCounted

const Traffic = preload("res://code/network/traffic.gd")


static func ping_text(ms):
	if ms == -2:
		return "STALE"
	return "%d MS" % ms if ms >= 0 else "-- MS"


static func percent(value):
	return "%d%%" % value if value >= 0 else "--"


static func draw_players(g, net):
	var height = 19 + 16 * g.devices.size()
	var x = 183
	var y = 22
	g.plate(x, y, 132, height, g.VIOLET, Color(g.INK, 0.95))
	g.label("STEAM" if net.steam.active() else "LAN", x + 7, y + 5, g.MINT)
	g.label("TO HOST", x + 96, y + 5, g.DIM)
	g.box(x + 5, y + 13, 122, 1, g.VIOLET)
	var first_local = g.devices.find_custom(func(d): return d >= -2)
	for i in g.devices.size():
		var top = y + 16 + 16 * i
		var device = g.devices[i]
		var tint = g.COLORS[i]
		g.cat_icon(Vector2(x + 11, top + 7), g.sim.party.skins[i], tint, g.collection.looks[i])
		g.label(("B" if device == g.BOT else "P") + str(i + 1), x + 22, top + 5, tint)
		var who = "BOT" if device == g.BOT else "GUEST"
		if device >= -2:
			who = "HOST" if i == first_local else "COUCH"
		if net.role == "client" and i == net.own:
			who = "YOU"
		g.label(who, x + 36, top + 5, g.MILK)
		if device > net.REMOTE:
			if device != g.BOT:
				g.label("LOCAL", x + 104, top + 5, g.DIM)
			continue
		var stats = net.reading(i)
		var bars = Traffic.bars(stats)
		var color = [g.DIM, g.PINK, g.GOLD, g.MINT, g.MINT][bars]
		for k in 4:
			g.box(x + 73 + k * 4, top + 8 - k * 2, 3, 2 + k * 2, color if k < bars else g.VIOLET)
		var text = ping_text(stats.x)
		g.label(text, x + 125 - text.length() * 4, top + 5, color)


static func debug_lines(g, net):
	var title = "STEAM" if net.steam.active() else "LAN"
	var build = ProjectSettings.get_setting("application/config/version", "")
	var lines = [title + "  " + net.role.to_upper() + "  " + build]
	if net.role == "local":
		lines[0] = "LOCAL  /  UDP " + str(net.PORT)
		return lines
	if net.role == "host" and not net.steam.active():
		for ip in net.addresses.slice(0, 2):
			lines.append("HOST " + ip)
	if net.role == "client" and not net.steam.active():
		lines.append("HOST " + net.address)
	for i in g.devices.size():
		if g.devices[i] > net.REMOTE:
			continue
		var stats = net.reading(i)
		lines.append("P%d   %7s   EST LOSS  UP %4s  DOWN %4s" % [
			i + 1, ping_text(stats.x), percent(stats.y), percent(stats.z)
		])
	lines.append("RX %d/S   %d B/S   %d GAPS" % [net.pps, net.rate, net.skipped])
	lines.append("RTT JITTER %d MS   %s" % [
		net.jitter_ms(),
		"PEAK %d B" % net.peak if net.role == "host" else "CORRECTION %.1f PX" % net.error_px
	])
	if net.role == "host":
		var queued = 0
		for link in net.links.values():
			queued = maxi(queued, link.get("queue", {}).size())
		lines.append("INPUT QUEUE   %d MS MAX" % roundi(queued * net.STEP * 1000))
	else:
		lines.append("INPUTS AWAITING ACK   %d" % net.pending.size())
	return lines
