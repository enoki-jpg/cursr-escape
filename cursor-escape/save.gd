class_name Save
extends RefCounted

static func read(key, fallback):
	var file = ConfigFile.new()
	file.load("user://save.cfg")
	return file.get_value("game", key, fallback)
	
static func write(key, value):
	var file = ConfigFile.new()
	file.load("use://save.cfgr")
	file.set_value("game", key, value)
	file.save("user://save.cfg")
