extends RefCounted

# Optional GodotSteam 4.24 adapter. Only Steam test exports opt into App ID 480.
const APP = 480
const GAME = "fuse-cats"
const KEY = "fuse_room"
const PRIVATE_LOBBY = 0
const IMMEDIATE_FRIENDS = 4
const TIMEOUT = 15000
const Wire = preload("res://code/network/snapshot.gd")

var net
var api
var build = ""
var initialized = false
var available = false
var status = "STEAM OFFLINE"
var account = 0
var lobby = 0
var owner = 0
var session = ""
var invitation = 0
var inviter = 0
var phase = ""
var deadline = 0
var next_check = 0
var advertised = ""
var identities = {}
var friends = []
var friend_page = 0
# Keep cancelled Steam calls outstanding until their callbacks arrive. A late
# result must never attach to a new session or leave us in an unseen room.
var creating = false
var joining = 0


func setup(network):
	net = network
	build = ProjectSettings.get_setting("application/config/version", "")
	if not build.begins_with("steam480-") or not Engine.has_singleton("Steam"):
		return
	api = Engine.get_singleton("Steam")
	if "--build-smoke" not in OS.get_cmdline_user_args():
		start()


func start():
	if not initialized:
		if not api.isSteamRunning():
			status = "START STEAM AND RETRY"
			return
		var result = api.steamInitEx(APP, false)
		if result.status != 0:
			status = "STEAM INIT FAILED"
			return
		initialized = true
		api.join_requested.connect(requested)
		api.lobby_created.connect(created)
		api.lobby_joined.connect(joined)
	if api.getAppID() != APP or not api.loggedOn() or api.getSteamID() == 0:
		status = "SIGN IN TO STEAM AND RETRY"
		return
	account = api.getSteamID()
	available = true
	status = "STEAM READY"
	api.initRelayNetworkAccess()


func shutdown():
	if initialized:
		clear()
		api.join_requested.disconnect(requested)
		api.lobby_created.disconnect(created)
		api.lobby_joined.disconnect(joined)
		api.steamShutdown()
		initialized = false
		available = false


func active():
	return lobby != 0 and net.role != "local"


func busy():
	return phase != ""


func wait_for(stage):
	phase = stage
	deadline = net.now() + TIMEOUT
	net.game.ui.open("Connecting")


func clear():
	var old = lobby
	lobby = 0
	owner = 0
	session = ""
	advertised = ""
	invitation = 0
	inviter = 0
	phase = ""
	identities.clear()
	friends.clear()
	if old:
		api.leaveLobby(old)


func fail(reason):
	net.leave(reason)
	net.game.ui.open("")


func host():
	if not available or busy() or net.role != "local" or net.game.mode != "lobby":
		return
	if net.game.devices.size() >= 4:
		net.say("FREE A SEAT FIRST")
		return
	if creating:
		net.say("WAIT FOR STEAM TO FINISH")
		return
	creating = true
	wait_for("CREATING LOBBY")
	api.createLobby(PRIVATE_LOBBY, 4)


func created(result, room):
	creating = false
	if phase != "CREATING LOBBY":
		if result == 1 and room and room != lobby:
			api.leaveLobby(room)
		return
	if result != 1 or not room:
		fail("COULD NOT CREATE LOBBY")
		return
	lobby = room
	owner = account
	session = Crypto.new().generate_random_bytes(12).hex_encode()
	if api.getLobbyOwner(room) != owner or not attach(true):
		fail("STEAM HOST FAILED")
		return
	phase = ""
	if publish():
		net.game.ui.open("Network")
		net.game.ui.index = 0


func requested(room, sender):
	if not available or not room or not sender or sender == account or invitation:
		return
	var g = net.game
	if net.role != "local" or busy() or g.mode != "lobby" or (g.roster.home.party and g.roster.home.screen != "lobby"):
		net.say("RETURN TO LOBBY FOR INVITES")
		return
	if net.panel or net.editing or g.debug or g.audio_panel.opened or g.ui.capturing:
		net.say("CLOSE SETTINGS AND ASK FOR A NEW INVITE")
		return
	invitation = room
	inviter = sender
	g.ui.open("Steam invite")


func accept(device):
	if not available or not invitation or busy() or net.role != "local" or net.game.mode != "lobby":
		return
	if joining:
		net.say("WAIT FOR STEAM TO FINISH")
		return
	var g = net.game
	if device not in g.devices:
		if g.devices.size() >= 4:
			net.say("FREE A SEAT FIRST")
			return
		g.roster.toggle(g, device)
	g.roster.home.go(g, "lobby")
	net.pad = device
	joining = invitation
	wait_for("JOINING LOBBY")
	api.joinLobby(joining)


func joined(room, _permissions, _locked, response):
	# A creator also receives LobbyEnter. A cancelled guest may still enter later.
	if room == joining:
		joining = 0
	if room == lobby or (phase == "CREATING LOBBY" and api.getLobbyOwner(room) == account):
		return
	if phase != "JOINING LOBBY" or room != invitation:
		if response == 1 and room:
			api.leaveLobby(room)
		return
	if response != 1:
		fail("LOBBY FULL OR UNAVAILABLE")
		return
	lobby = room
	owner = api.getLobbyOwner(room)
	if owner != inviter or not member(account) or not member(owner):
		fail("HOST CHANGED OR LEFT")
		return
	var error = read_room(api.getLobbyData(room, KEY))
	if error:
		fail(error)
		return
	wait_for("CONNECTING TO HOST")
	if not attach(false):
		fail("STEAM CONNECTION FAILED")


func read_room(value):
	var fields = value.split("|")
	if fields.size() != 7 or fields[0] != GAME:
		return "NOT A FUSE CATS ROOM"
	if fields[1] != build or fields[2] != str(Wire.VERSION):
		return "GAME VERSION MISMATCH"
	if fields[3] != str(owner) or fields[4].length() != 24 or not fields[4].is_valid_hex_number():
		return "INVALID HOST OR SESSION"
	if fields[5] != "lobby":
		return "MATCH IN PROGRESS"
	if fields[6] not in ["1", "2", "3"]:
		return "LOBBY FULL"
	session = fields[4]
	return ""


func member(id):
	for i in api.getNumLobbyMembers(lobby):
		if api.getLobbyMemberByIndex(lobby, i) == id:
			return true
	return false


func publish():
	var slots = 4 - net.game.devices.size()
	var open = net.game.mode == "lobby" and slots > 0
	var data = "|".join([GAME, build, str(Wire.VERSION), str(owner), session, net.game.mode, str(slots)])
	if data == advertised:
		return true
	if not api.setLobbyData(lobby, KEY, data) or not api.setLobbyJoinable(lobby, open):
		fail("LOBBY UPDATE FAILED")
		return false
	advertised = data
	return true


func attach(server):
	var peer = ClassDB.instantiate("SteamMultiplayerPeer")
	if peer == null:
		return false
	peer.set_server_relay(false)
	var result = peer.create_host(0) if server else peer.create_client(owner, 0)
	if result != OK:
		peer.close()
		return false
	net.attach(server, peer, true)
	return true


func identity(id):
	return net.multiplayer.multiplayer_peer.get_steam_id_for_peer_id(id)


func allowed(id, steam_id):
	if not steam_id or steam_id == account or not member(steam_id) or api.getLobbyOwner(lobby) != owner:
		return false
	if net.role == "client":
		return id == 1 and steam_id == owner
	return id > 1 and not identities.values().has(steam_id) and net.game.mode == "lobby" and net.game.devices.size() < 4


# SceneMultiplayer keeps peers out of gameplay RPCs until both ends complete auth.
func hello():
	return "|".join([GAME, build, str(Wire.VERSION), str(owner), session]).to_utf8_buffer()


func authenticating(id):
	if not active():
		return
	if not allowed(id, identity(id)):
		net.multiplayer.disconnect_peer(id)
		return
	if net.role == "client":
		phase = "VERIFYING HOST"
		net.multiplayer.send_auth(id, hello())


func authenticate(id, payload):
	if not active():
		return
	var user = identity(id)
	if not allowed(id, user) or payload != hello():
		net.multiplayer.disconnect_peer(id)
		return
	identities[id] = user
	if net.role == "host":
		net.multiplayer.send_auth(id, hello())
	else:
		phase = "WAITING FOR ARENA"
	net.multiplayer.complete_auth(id)


func auth_failed(id):
	identities.erase(id)
	if active() and net.role == "client" and id == 1:
		net.reject("HOST REFUSED OR TIMED OUT")


func admitted(id):
	return (
		identities.has(id) and identities[id] == identity(id)
		and member(identities[id]) and api.getLobbyOwner(lobby) == owner
	)


func tick():
	if not initialized:
		return
	api.run_callbacks()
	if busy() and net.now() >= deadline:
		fail(phase + " TIMED OUT")
	if not available or net.now() < next_check:
		return
	next_check = net.now() + 400
	if not api.loggedOn() or api.getSteamID() != account:
		available = false
		status = "STEAM OFFLINE"
		if busy() or active() or invitation:
			fail(status)
		return
	if not active():
		return
	if api.getLobbyOwner(lobby) != owner or not member(owner) or not member(account):
		fail("STEAM HOST OR LOBBY LOST")
		return
	if net.role == "host":
		for id in net.links.keys():
			if not admitted(id):
				net.multiplayer.disconnect_peer(id)
		publish()


func list_friends():
	friends.clear()
	friend_page = 0
	for i in api.getFriendCount(IMMEDIATE_FRIENDS):
		var id = api.getFriendByIndex(i, IMMEDIATE_FRIENDS)
		if api.getFriendPersonaState(id) != 0 and not member(id):
			friends.append(id)


func invite(id = 0):
	if not active() or net.role != "host" or net.game.mode != "lobby" or net.game.devices.size() >= 4:
		net.say("NO OPEN SEATS")
		return
	if not publish():
		return
	if id:
		net.say("INVITE SENT" if api.inviteUserToLobby(lobby, id) else "INVITE FAILED")
	elif api.isOverlayEnabled():
		api.activateGameOverlayInviteDialog(lobby)
	else:
		list_friends()
		net.game.ui.open("Online friends")
