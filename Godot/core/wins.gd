extends RefCounted

const UNITY_KEY := "c495af72-66d8-49fb-b0c9-68fed6b8951d"

var path := "user://wins.cfg"
var earned := 0
var imported := 0
var readable := true


func load_total() -> int:
	var config := ConfigFile.new()
	var error := config.load(path)
	readable = error == OK or error == ERR_FILE_NOT_FOUND
	if error == OK:
		var count: Variant = config.get_value("wins", "earned", null)
		var baseline: Variant = config.get_value("wins", "unity", null)
		readable = count is int and count >= 0 and baseline is int and baseline >= 0
		if readable:
			earned = count
			imported = baseline
	if OS.get_name() == "Android" and imported == 0:
		# Keep native wins separate so a later successful read can recover the baseline.
		imported = maxi(0, _unity_wins())
	return imported + earned


func award() -> bool:
	earned += 1
	if not readable:
		return false
	var config := ConfigFile.new()
	config.set_value("wins", "earned", earned)
	config.set_value("wins", "unity", imported)
	if config.save(path + ".tmp") != OK:
		return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK


func _unity_wins() -> int:
	var runtime := Engine.get_singleton("AndroidRuntime")
	var bridge := Engine.get_singleton("JavaClassWrapper")
	if not runtime or not bridge:
		return -1
	var context: Variant = runtime.call("getApplicationContext")
	if bridge.call("get_exception") or not context:
		return -1
	var package: Variant = context.call("getPackageName")
	if bridge.call("get_exception") or not package is String:
		return -1
	var prefs: Variant = context.call("getSharedPreferences", package + ".v2.playerprefs", 0)
	if bridge.call("get_exception") or not prefs:
		return -1
	var count: Variant = prefs.call("getInt", UNITY_KEY, 0)
	if bridge.call("get_exception") or not count is int:
		return -1
	return count
