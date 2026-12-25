extends RefCounted

# Replay mode: load a file, or pick one of the newest matches played here. The
# number at the left is the name to use when talking about one.
const Tape = preload("res://code/replay/tape.gd")
const MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
const SHOWN = 7
const LOAD = "Load file"
const FOLDER = "Open folder"
var files = []
var from_home = false
var picker = null


func enter(g, home):
	from_home = home
	refresh(g)
	g.ui.open("Replays")
	if not files.is_empty():
		g.ui.index = 1


func refresh(g):
	g.tape.cut()
	files = []
	for path in Tape.list(g.tape.folder):
		var info = Tape.scan(path)
		if info != null and info.rounds > 0:
			files.append(info)
		if files.size() == SHOWN:
			break


static func title(info):
	var t = info.head.get("time", {})
	if not t is Dictionary or not t.has_all(["day", "month", "hour", "minute"]):
		return "%d" % info.number
	return "%d   %d %s %02d:%02d" % [
		info.number, t.day, MONTHS[clampi(t.month - 1, 0, 11)], t.hour, t.minute
	]


func rows():
	return [LOAD] + files.map(title) + [FOLDER, "Back"]


func value(row):
	for info in files:
		if title(info) == row:
			var text = "%d ROUND%s  %s" % [
				info.rounds, "" if info.rounds == 1 else "S", Tape.clock(info.ticks).get_slice(".", 0)
			]
			if info.marks:
				text += "  %d MARK%s" % [info.marks, "" if info.marks == 1 else "S"]
			return text
	return ""


func hint(g):
	if g.ui.message:
		return g.ui.message
	return "OR DROP A .FUSE FILE ON THE WINDOW"


func act(g, row):
	if row == LOAD:
		browse(g)
	elif row == FOLDER:
		var place = ProjectSettings.globalize_path(g.tape.folder)
		DirAccess.make_dir_recursive_absolute(place)
		OS.shell_open(place)
	else:
		for info in files:
			if title(info) == row:
				watch(g, info.path)


func watch(g, path):
	if g.theater.open(g, path):
		return true
	g.play("ui_back")
	g.ui.message = "THIS FILE IS NOT A REPLAY OR IS TOO OLD"
	return false


# The system's own file window, or the engine's where there is none.
func browse(g):
	if picker == null:
		picker = FileDialog.new()
		picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		picker.access = FileDialog.ACCESS_FILESYSTEM
		picker.filters = PackedStringArray(["*.fuse ; Fuse Cats replay"])
		picker.use_native_dialog = true
		picker.title = "Load a replay"
		picker.file_selected.connect(func(path): watch(g, path))
		var place = ProjectSettings.globalize_path(g.tape.folder)
		DirAccess.make_dir_recursive_absolute(place)
		picker.current_dir = place
		if not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
			# The game draws 320 x 180 pixels, too few for a file list.
			g.get_window().gui_embed_subwindows = false
		g.add_child(picker)
	picker.popup_centered(Vector2i(900, 600))


# A file dropped on the window opens at once, except in the middle of a round.
func dropped(g, paths):
	if g.net.role != "local" or g.arcade or g.mode == "sprint" or (g.mode not in ["lobby", "over"] and not g.paused):
		return
	for path in paths:
		if path.get_extension().to_lower() == "fuse":
			if g.ui.page != "Replays":
				enter(g, g.roster.title)
			watch(g, path)
			return


# Start straight into a replay:  -- --watch FILE [--round N] [--at SECONDS]
func start(g, args):
	var i = args.find("--watch")
	if i < 0:
		return
	var word = args[i + 1] if i + 1 < args.size() else "latest"
	enter(g, true)
	if not watch(g, Tape.find(word, g.tape.folder)):
		return
	var number = option(args, "--round").to_int()
	var at = option(args, "--at").to_float()
	for n in g.theater.info.parts.size():
		if g.theater.info.parts[n].round == number:
			g.theater.select(g, n)
			break
	if at > 0:
		g.theater.seek(g, at * Tape.Codec.RATE)
		g.theater.playing = false


static func option(args, name):
	var i = args.find(name)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else ""
