extends RefCounted
# The build tool writes only explicitly allowed public settings into mobile.cfg.
# Tests put their own values here, so that they do not depend on which keys this computer has.
static var pretend := {}


static func value(key: String, fallback: Variant) -> Variant:
	if pretend.has(key):
		return pretend[key]
	var config := ConfigFile.new()
	if config.load("res://mobile.cfg") == OK and config.has_section_key("potehavn", key):
		return config.get_value("potehavn", key)
	return ProjectSettings.get_setting("potehavn/" + key, fallback)
