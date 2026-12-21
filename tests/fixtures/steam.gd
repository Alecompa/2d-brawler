# Only the platform callbacks and Steam identities are simulated. The two
# processes use Godot SceneMultiplayer, real auth packets and normal game RPCs.
extends "res://code/network/steam_session.gd"

const HOST_ID = 76561198222222221
const GUEST_ID = 76561198222222223
const ROOM = 109775241001234567
const TOKEN = "0123456789abcdef01234567"


class Lobby:
	var host = HOST_ID
	var members = [HOST_ID, GUEST_ID]
	var left = []
	var joinable = true
	var data = "fuse-cats|steam480-test|%d|%d|%s|lobby|3" % [Wire.VERSION, HOST_ID, TOKEN]

	func getLobbyOwner(_room):
		return host

	func getNumLobbyMembers(_room):
		return members.size()

	func getLobbyMemberByIndex(_room, index):
		return members[index]

	func getLobbyData(_room, _key):
		return data

	func setLobbyData(_room, _key, value):
		data = value
		return true

	func setLobbyJoinable(_room, value):
		joinable = value
		return true

	func leaveLobby(room):
		left.append(room)

	func joinLobby(_room):
		pass

	func getFriendPersonaName(_id):
		return "Night Rider"


func setup(network):
	net = network
	api = Lobby.new()
	build = "steam480-test"
	available = true
	account = GUEST_ID
	status = "STEAM READY"


func identity(id):
	return HOST_ID if id == 1 else GUEST_ID


func attach(server):
	var transport = ENetMultiplayerPeer.new()
	var result = transport.create_server(net.PORT, 4) if server else transport.create_client("127.0.0.1", net.PORT)
	if result != OK:
		return false
	net.attach(server, transport, true)
	return true
