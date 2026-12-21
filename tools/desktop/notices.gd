extends SceneTree


func _initialize():
	var file = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		file.store_line("\n" + component.name)
		for part in component.parts:
			file.store_line("\n".join(part.copyright))
			file.store_line(part.license)
	var licenses = Engine.get_license_info()
	for key in licenses:
		file.store_line("\n" + key + "\n" + licenses[key])
	file.close()
	quit()
