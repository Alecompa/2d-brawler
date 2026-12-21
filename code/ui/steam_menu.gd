extends RefCounted

const PAGES = ["Connecting", "Steam invite", "Online friends"]
const PER_PAGE = 5


static func rows(g, screen):
	var s = g.net.steam
	match screen:
		"Steam invite":
			if g.devices.any(func(id): return id >= -2):
				return ["Join game", "Decline"]
			return (["Join with pad"] if g.has_pad() else []) + ["Join with WASD", "Join with arrows", "Decline"]
		"Connecting":
			return ["Cancel"]
		"Online friends":
			var first = s.friend_page * PER_PAGE
			var people = []
			for i in range(first, mini(first + PER_PAGE, s.friends.size())):
				people.append("Invite %d" % (i + 1))
			if s.friends.size() > PER_PAGE:
				people.append("Next friends")
			return people + ["Refresh", "Back"]
	if g.net.role == "local":
		if not s.api:
			return ["Host", "Join", "Diagnostics", "Back"]
		return ["Host on Steam" if s.available else "Retry Steam", "Host LAN", "Join LAN", "Diagnostics", "Back"]
	var actions = []
	if s.active() and g.net.role == "host" and g.devices.size() < 4 and g.mode == "lobby":
		actions = ["Invite friend", "Online friends"]
	return actions + ["Diagnostics", "Disconnect", "Back"]


static func act(g, row, device):
	var s = g.net.steam
	match row:
		"Retry Steam":
			s.start()
		"Host on Steam":
			s.host()
		"Invite friend":
			s.invite()
		"Online friends", "Refresh":
			s.list_friends()
			g.ui.open("Online friends")
		"Next friends":
			s.friend_page = (s.friend_page + 1) % ceili(float(s.friends.size()) / PER_PAGE)
			g.ui.open("Online friends")
		"Join game":
			s.accept(g.devices.filter(func(d): return d >= -2)[0])
		"Join with pad":
			s.accept(device if device in g.pads else g.pads[0])
		"Join with WASD":
			s.accept(-2)
		"Join with arrows":
			s.accept(-1)
		"Cancel", "Decline", "Back":
			g.ui.back(g)
		_:
			if row.begins_with("Invite "):
				s.invite(s.friends[row.substr(7).to_int() - 1])
			else:
				return false
	return true


static func name_for(s, id):
	var name = ""
	for ch in s.api.getFriendPersonaName(id).to_upper().left(26):
		name += ch if ch in s.net.game.FONT else " "
	name = name.strip_edges()
	return name if name else "Friend " + str(id).right(4)


static func draw(g, screen):
	var s = g.net.steam
	var label = ""
	match screen:
		"Network":
			if g.net.role != "local":
				label = ("STEAM" if s.active() else "LAN") + "  /  " + g.net.role.to_upper()
				if g.net.role == "host":
					label += "  /  %d OPEN" % (4 - g.devices.size())
			elif s.api:
				label = s.status
			if s.build:
				g.label(s.build, 160, 146, g.DIM, 1, true)
			if g.net.role != "local" and g.net.now() >= g.net.expires:
				g.label("IN MATCH   SELECT / TAB   PING", 160, 135, g.DIM, 1, true)
		"Steam invite":
			label = "FROM " + name_for(s, s.inviter)
		"Connecting":
			label = s.phase if s.busy() else "JOINING LAN HOST"
		"Online friends":
			if s.friends.is_empty():
				label = "NO FRIENDS ONLINE"
	if label:
		g.label(label, 160, 32, g.GOLD if label == s.status and not s.available else g.MINT, 1, true)
	if g.net.now() < g.net.expires:
		g.label(g.net.notice, 160, 136 if screen == "Network" else 151, g.GOLD, 1, true)
