extends RefCounted

# Inspect the registered API without initializing the Steam client or opening a socket.

static func inspect_extension() -> bool:
	if not Engine.has_singleton("Steam"):
		return false
	var steam = Engine.get_singleton("Steam")
	if str(steam.get_godotsteam_version()) != "4.24":
		return false
	for method in [
		"createLobby", "joinLobby", "leaveLobby", "getLobbyOwner", "setLobbyData",
		"getLobbyData", "inviteUserToLobby", "activateGameOverlayInviteDialog",
		"initRelayNetworkAccess", "getRelayNetworkStatus", "steamInitEx", "steamShutdown",
		"getSteamID", "getAppID", "loggedOn", "run_callbacks", "isSteamRunning",
		"getNumLobbyMembers", "getLobbyMemberByIndex", "setLobbyJoinable",
		"getFriendCount", "getFriendByIndex", "getFriendPersonaState", "getFriendPersonaName",
		"isOverlayEnabled"
	]:
		if not steam.has_method(method):
			push_error("Missing Steam method " + method)
			return false
	for event in ["join_requested", "lobby_created", "lobby_joined", "lobby_chat_update"]:
		if not steam.has_signal(event):
			push_error("Missing Steam signal " + event)
			return false
	var peer = "SteamMultiplayerPeer"
	if not ClassDB.can_instantiate(peer) or not ClassDB.is_parent_class(peer, "MultiplayerPeer"):
		return false
	for method in [
		"create_host", "create_client", "host_with_lobby", "connect_to_lobby",
		"get_steam_id_for_peer_id", "get_peer_id_for_steam_id"
	]:
		if not ClassDB.class_has_method(peer, method):
			push_error("Missing peer method " + method)
			return false
	return true
