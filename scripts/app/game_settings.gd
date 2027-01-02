extends Node

const SETTINGS_PATH := "user://settings.cfg"

var _values: Dictionary = {
	"language": "ru",
	"resolution": "1280x720",
	"display_mode": 1,
	"vsync": true,
	"fps_limit": 120,
	"render_scale": 0.85,
	"anti_aliasing": 1,
	"shadow_quality": 1,
	"pitch_detail": 2,
	"model_detail": 2,
	"animation_quality": 2,
	"show_fps": true,
	"fullscreen_default_applied": false
}


func _ready() -> void:
	load_settings()
	apply_settings()


func load_settings() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(SETTINGS_PATH)
	if load_error == OK:
		for key in _values.keys():
			_values[key] = config.get_value("settings", key, _values[key])
	# Existing 0.7.x installs defaulted to windowed mode. Migrate once so the
	# redesigned game opens fullscreen without overriding later user choices.
	if not bool(_values.get("fullscreen_default_applied", false)):
		_values["display_mode"] = 1
		_values["fullscreen_default_applied"] = true
		save_settings()


func save_settings() -> void:
	var config := ConfigFile.new()
	for key in _values.keys():
		config.set_value("settings", key, _values[key])
	config.save(SETTINGS_PATH)


func get_setting(key: String, fallback: Variant = null) -> Variant:
	return _values.get(key, fallback)


func set_setting(key: String, value: Variant) -> void:
	if not _values.has(key):
		return
	_values[key] = value
	save_settings()
	apply_settings()


func apply_settings() -> void:
	var mode := int(_values.get("display_mode", 0))
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if mode == 1 else DisplayServer.WINDOW_MODE_WINDOWED
	)
	if mode == 0:
		var resolution_parts := str(_values.get("resolution", "1280x720")).split("x")
		if resolution_parts.size() == 2:
			var size := Vector2i(int(resolution_parts[0]), int(resolution_parts[1]))
			DisplayServer.window_set_size(size)
			DisplayServer.window_set_position((DisplayServer.screen_get_size() - size) / 2)

	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if bool(_values.get("vsync", true)) else DisplayServer.VSYNC_DISABLED
	)
	Engine.max_fps = int(_values.get("fps_limit", 120))

	var root_viewport := get_tree().root
	if root_viewport != null:
		root_viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		root_viewport.scaling_3d_scale = clampf(float(_values.get("render_scale", 0.85)), 0.5, 1.0)
		root_viewport.screen_space_aa = (
			Viewport.SCREEN_SPACE_AA_FXAA
			if int(_values.get("anti_aliasing", 1)) == 1
			else Viewport.SCREEN_SPACE_AA_DISABLED
		)
		root_viewport.mesh_lod_threshold = 1.0 if int(_values.get("model_detail", 2)) >= 2 else 1.35
