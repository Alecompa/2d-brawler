extends SceneTree

const Synth = preload("res://code/audio/synth.gd")
const OUT = "res://dist/phase4/media"


func _initialize():
	var directory = ProjectSettings.globalize_path(OUT)
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_error("Cannot create " + directory)
		quit(1)
		return
	for key in Synth.Effects.CUES:
		var path = directory.path_join(key + ".wav")
		if Synth.cue(key).save_to_wav(path) != OK:
			push_error("Could not export " + path)
			quit(1)
			return
	print("Exported %d game cues to %s" % [Synth.Effects.CUES.size(), directory])
	quit()
