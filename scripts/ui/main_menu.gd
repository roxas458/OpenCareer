extends Control

const BG := Color("#0b1720")
const PANEL := Color("#132631")
const PANEL_LIGHT := Color("#1b3542")
const ACCENT := Color("#9be2bd")
const TEXT := Color("#f3f7f5")
const MUTED := Color("#a8bbc2")

var _content: VBoxContainer
var _status: Label
var _name_input: LineEdit
var _nationality_input: LineEdit
var _position_select: OptionButton


func _ready() -> void:
	_build_interface()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 64)
	margin.add_theme_constant_override("margin_right", 64)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_bottom", 42)
	add_child(margin)

	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 48)
	margin.add_child(layout)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 18)
	layout.add_child(left)

	left.add_child(_label("OPEN-SOURCE FOOTBALL SIMULATOR", 13, ACCENT))
	left.add_child(_label("OPENCAREER", 48, TEXT))
	left.add_child(_label("Your career. Your club. Your legacy.", 21, MUTED))
	var description := _label(
		"Build a football career from the first contract to the biggest stages. "
		+ "Create your player now. Take the pitch with friends in a future cooperative career.",
		17, TEXT
	)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(440, 84)
	left.add_child(description)
	left.add_child(_label("EARLY PRE-ALPHA  •  VERSION 0.1.0", 12, MUTED))

	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(390, 0)
	right_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_panel.add_theme_stylebox_override("panel", _panel_style(PANEL, 18))
	layout.add_child(right_panel)

	var panel_margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		panel_margin.add_theme_constant_override("margin_" + side, 28)
	right_panel.add_child(panel_margin)

	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 14)
	panel_margin.add_child(_content)
	_show_home()


func _show_home() -> void:
	_clear_content()
	_content.add_child(_label("MAIN MENU", 13, ACCENT))
	_content.add_child(_label("Start your story", 28, TEXT))
	_content.add_child(_label("Create a player profile and begin your career.", 14, MUTED))
	_add_button("NEW CAREER", _show_career_form, true)
	_add_button("LOAD CAREER", _show_profiles)
	_add_button("COOPERATIVE CAREER", _show_coop_info)
	_add_button("ABOUT THE PROJECT", _show_about)
	_status = _label("Career prototype • Local saves", 12, MUTED)
	_content.add_child(_status)


func _show_career_form() -> void:
	_clear_content()
	_content.add_child(_label("NEW CAREER", 13, ACCENT))
	_content.add_child(_label("Create your footballer", 25, TEXT))
	_content.add_child(_label("Your career begins with a name and a position.", 13, MUTED))
	_content.add_child(_label("PLAYER NAME", 11, MUTED))
	_name_input = LineEdit.new()
	_name_input.placeholder_text = "Enter player name"
	_name_input.max_length = 32
	_content.add_child(_name_input)
	_content.add_child(_label("NATIONALITY", 11, MUTED))
	_nationality_input = LineEdit.new()
	_nationality_input.placeholder_text = "e.g. Germany"
	_nationality_input.max_length = 40
	_content.add_child(_nationality_input)
	_content.add_child(_label("POSITION", 11, MUTED))
	_position_select = OptionButton.new()
	for position in ["ST", "LW", "RW", "CAM", "CM", "CDM", "LB", "CB", "RB", "GK"]:
		_position_select.add_item(position)
	_content.add_child(_position_select)
	_add_button("CREATE PLAYER", _create_player, true)
	_add_button("BACK", _show_home)
	_status = _label("", 12, MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_status)


func _create_player() -> void:
	var result := ProfileStore.create_profile(
		_name_input.text,
		_position_select.get_item_text(_position_select.selected),
		_nationality_input.text
	)
	if not result.get("ok", false):
		_status.text = str(result.get("error", "Could not create profile."))
		return
	_show_created_profile(result["profile"]["player"])


func _show_created_profile(player: Dictionary) -> void:
	_clear_content()
	_content.add_child(_label("CAREER CREATED", 13, ACCENT))
	_content.add_child(_label(str(player["name"]), 28, TEXT))
	_content.add_child(_label("Position: %s" % player["position"], 15, MUTED))
	var nationality := str(player["nationality"])
	if nationality.is_empty():
		nationality = "Not set"
	_content.add_child(_label("Nationality: %s" % nationality, 15, MUTED))
	_content.add_child(_label("Initial overall: %d" % player["overall_rating"], 15, MUTED))
	_content.add_child(_label("Your player profile has been saved locally.", 13, ACCENT))
	_add_button("MAIN MENU", _show_home, true)


func _show_profiles() -> void:
	_clear_content()
	_content.add_child(_label("LOAD CAREER", 13, ACCENT))
	_content.add_child(_label("Saved players", 25, TEXT))
	var profiles := ProfileStore.list_profiles()
	if profiles.is_empty():
		_content.add_child(_label("No career profiles found yet.", 14, MUTED))
	else:
		for profile in profiles:
			var player: Dictionary = profile.get("player", {})
			var profile_button := Button.new()
			profile_button.text = "%s  •  %s" % [
				str(player.get("name", "Unknown")),
				str(player.get("position", ""))
			]
			profile_button.disabled = true
			_content.add_child(profile_button)
	_content.add_child(_label("Opening a complete career session is planned for a later milestone.", 12, MUTED))
	_add_button("BACK", _show_home)


func _show_coop_info() -> void:
	_clear_content()
	_content.add_child(_label("COOPERATIVE CAREER", 13, ACCENT))
	_content.add_child(_label("Play your careers together.", 24, TEXT))
	_content.add_child(_label(
		"Co-op for 2–4 players is a core project goal. Networking, shared progression, "
		+ "session hosting, synchronization, and reconnect support are planned work. "
		+ "Online play is not available in this prototype.",
		14, MUTED
	))
	_add_button("BACK", _show_home)


func _show_about() -> void:
	_clear_content()
	_content.add_child(_label("ABOUT OPENCAREER", 13, ACCENT))
	_content.add_child(_label("Built in the open.", 25, TEXT))
	_content.add_child(_label(
		"OpenCareer is an independent open-source football career simulator. "
		+ "The project is being developed with Godot 4, with an engine-independent "
		+ "architecture planned to keep a future engine migration possible.",
		14, MUTED
	))
	_add_button("BACK", _show_home)


func _add_button(caption: String, callback: Callable, highlighted: bool = false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", BG if highlighted else TEXT)
	button.add_theme_color_override("font_hover_color", BG)
	button.add_theme_stylebox_override("normal", _panel_style(ACCENT if highlighted else PANEL_LIGHT, 9))
	button.add_theme_stylebox_override("hover", _panel_style(ACCENT, 9))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#75c99c"), 9))
	button.pressed.connect(callback)
	_content.add_child(button)


func _label(caption: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _panel_style(color: Color, corner_radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = corner_radius
	style.corner_radius_top_right = corner_radius
	style.corner_radius_bottom_left = corner_radius
	style.corner_radius_bottom_right = corner_radius
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _clear_content() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
