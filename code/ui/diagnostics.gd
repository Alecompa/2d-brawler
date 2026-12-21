extends RefCounted

var flags = {"Frame rate": false, "Network stats": false, "Simulation": false, "Inputs": false}


func draw(g):
	var lines = []
	if flags["Frame rate"]:
		lines.append(
			[
				"%d FPS  %d HZ" % [Engine.get_frames_per_second(), Engine.physics_ticks_per_second],
				g.MINT
			]
		)
	if flags["Network stats"]:
		var build = ProjectSettings.get_setting("application/config/version", "")
		if not build.is_empty():
			lines.append([build, g.MINT])
		var net = g.net
		var route = "STEAM" if net.steam.active() else "LAN"
		if net.role == "local":
			lines.append(["LOCAL", g.GOLD])
		else:
			lines.append(["%s %s  %d PKT/S" % [route, net.role, net.pps], g.GOLD])
			for i in g.devices.size():
				if g.devices[i] > net.REMOTE:
					continue
				var stats = net.reading(i)
				lines.append(["P%d %s  UP %s  DOWN %s" % [
					i + 1, net.Overlay.ping_text(stats.x),
					net.Overlay.percent(stats.y), net.Overlay.percent(stats.z)
				], g.COLORS[i]])
			lines.append(["JITTER %d MS  %d GAPS" % [net.jitter_ms(), net.skipped], g.MILK])
			lines.append(["RX %d B/S" % net.rate, g.MILK])
	if flags.Simulation:
		lines.append(["%.1f S  %d%%" % [g.sim.elapsed, roundi(g.camera.zoom * 100)], g.MILK])
		lines.append(["%d SHOTS  %d FX" % [g.sim.shots.size(), g.sparks.size()], g.MILK])
	if flags.Inputs:
		for i in g.devices.size():
			var keys = ""
			for k in 10:
				keys += "LRUDJGFDTM"[k] if g.bits[i] & (1 << k) else "."
			lines.append(["P%d " % (i + 1) + keys, g.COLORS[i]])
	for i in lines.size():
		var x = 312 - lines[i][0].length() * 4 if g.debug and g.menu_x < 160 else 3
		var y = 20 + i * 9
		g.box(x, y, lines[i][0].length() * 4 + 5, 8, Color(g.INK, 0.88))
		g.label(lines[i][0], x + 3, y + 1, lines[i][1])
