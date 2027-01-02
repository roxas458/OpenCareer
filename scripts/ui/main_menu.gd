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
var _club_select: OptionButton
var _creator_league_select: OptionButton
var _creator_age: SpinBox
var _creator_height: SpinBox
var _creator_weight: SpinBox
var _creator_number: SpinBox
var _creator_foot: OptionButton
var _creator_attribute_sliders: Dictionary = {}
var _creator_points_label: Label
var _creator_club_info: Label
var _main_tabs: TabBar
var _syncing_tabs := false
var _navigation_buttons: Array[Button] = []
var _active_profile: Dictionary = {}


func _ready() -> void:
	_build_interface()
	if get_tree().has_meta("return_career"):
		_active_profile = get_tree().get_meta("return_career")
		get_tree().remove_meta("return_career")
		_show_dashboard()


func _build_interface() -> void:
	GameSettings.apply_settings()
	var background := ColorRect.new()
	background.color = Color("#07131a")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var shell := HBoxContainer.new()
	shell.add_theme_constant_override("separation", 18)
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(shell)

	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size = Vector2(218, 0)
	sidebar.add_theme_stylebox_override("panel", _panel_style(Color("#0d202a"), 18))
	shell.add_child(sidebar)
	var side_body := VBoxContainer.new()
	side_body.add_theme_constant_override("separation", 12)
	sidebar.add_child(side_body)

	var brand := VBoxContainer.new()
	brand.add_theme_constant_override("separation", 3)
	brand.add_theme_constant_override("margin_left", 8)
	brand.add_theme_constant_override("margin_top", 8)
	side_body.add_child(brand)
	brand.add_child(_label("OPENCAREER", 23, TEXT))
	brand.add_child(_label("FOOTBALL CAREER SIMULATOR", 9, ACCENT))
	var season_tag := _label("WORLD FOOTBALL  •  2026 / 27", 10, MUTED)
	brand.add_child(season_tag)
	var nav_divider := HSeparator.new()
	side_body.add_child(nav_divider)

	_main_tabs = null
	_navigation_buttons.clear()
	var nav_labels := [
		"OVERVIEW",
		"NEW CAREER",
		"CLUB DIRECTORY",
		"SAVED CAREERS",
		"SETTINGS"
	]
	var nav_icons := ["01", "02", "03", "04", "05"]
	for i in range(nav_labels.size()):
		var button := Button.new()
		button.text = "%s     %s" % [nav_icons[i], GameLocalization.translate_text(nav_labels[i])]
		button.custom_minimum_size = Vector2(0, 52)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 13)
		button.add_theme_color_override("font_color", TEXT)
		button.add_theme_color_override("font_hover_color", ACCENT)
		button.add_theme_stylebox_override("normal", _panel_style(Color("#132a35"), 10))
		button.add_theme_stylebox_override("hover", _panel_style(Color("#1b3c43"), 10))
		button.add_theme_stylebox_override("pressed", _panel_style(Color("#9be2bd"), 10))
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_main_tab_changed.bind(i))
		side_body.add_child(button)
		_navigation_buttons.append(button)

	var side_spacer := Control.new()
	side_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_body.add_child(side_spacer)
	var side_status := PanelContainer.new()
	side_status.add_theme_stylebox_override("panel", _panel_style(Color("#132a35"), 10))
	side_body.add_child(side_status)
	var side_status_box := VBoxContainer.new()
	side_status_box.add_theme_constant_override("separation", 4)
	side_status.add_child(side_status_box)
	side_status_box.add_child(_label("OFFLINE CAREER", 10, ACCENT))
	side_status_box.add_child(_label("VERSION 0.8.0  •  PRE-ALPHA", 9, MUTED))

	var main_column := VBoxContainer.new()
	main_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_column.add_theme_constant_override("separation", 12)
	shell.add_child(main_column)

	var topbar := PanelContainer.new()
	topbar.custom_minimum_size.y = 58
	topbar.add_theme_stylebox_override("panel", _panel_style(Color("#102630"), 14))
	main_column.add_child(topbar)
	var topbar_row := HBoxContainer.new()
	topbar_row.add_theme_constant_override("separation", 12)
	topbar.add_child(topbar_row)
	var topbar_title := VBoxContainer.new()
	topbar_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar_title.add_theme_constant_override("separation", 1)
	topbar_row.add_child(topbar_title)
	topbar_title.add_child(_label("CAREER HUB", 16, TEXT))
	topbar_title.add_child(_label("YOUR CLUB. YOUR PLAYER. YOUR STORY.", 9, MUTED))
	topbar_row.add_child(_label("FULL SCREEN EXPERIENCE", 10, ACCENT))

	var page_frame := PanelContainer.new()
	page_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_frame.add_theme_stylebox_override("panel", _panel_style(Color("#0c1c25"), 16))
	main_column.add_child(page_frame)
	var page_margin := MarginContainer.new()
	page_margin.add_theme_constant_override("margin_left", 22)
	page_margin.add_theme_constant_override("margin_right", 22)
	page_margin.add_theme_constant_override("margin_top", 18)
	page_margin.add_theme_constant_override("margin_bottom", 18)
	page_frame.add_child(page_margin)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 12)
	page_margin.add_child(_content)
	_select_main_tab(0)
	_show_home()


func _select_main_tab(index: int) -> void:
	for i in range(_navigation_buttons.size()):
		var button := _navigation_buttons[i]
		var active := i == index
		button.add_theme_stylebox_override(
			"normal",
			_panel_style(Color("#214a43") if active else Color("#132a35"), 10)
		)
		button.add_theme_color_override("font_color", Color("#9be2bd") if active else TEXT)


func _on_main_tab_changed(index: int) -> void:
	match index:
		0:
			if _active_profile.is_empty():
				_show_home()
			else:
				_show_dashboard()
		1:
			_show_career_form()
		2:
			_show_clubs()
		3:
			_show_profiles()
		4:
			_show_settings()


func _show_home() -> void:
	_select_main_tab(0)
	_clear_content()

	var hero := _make_card(Color("#102b2e"))
	hero.custom_minimum_size.y = 154
	_content.add_child(hero)
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 20)
	hero.add_child(hero_row)

	var hero_text := VBoxContainer.new()
	hero_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_text.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_text.add_theme_constant_override("separation", 7)
	hero_row.add_child(hero_text)
	hero_text.add_child(_label("THE NEXT GENERATION OF FOOTBALL CAREER", 10, ACCENT))
	hero_text.add_child(_label("BUILD YOUR LEGACY.", 31, TEXT))
	hero_text.add_child(_label("Create a player. Earn your place. Take control on matchday.", 13, MUTED))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 9)
	hero_text.add_child(actions)
	_add_button_to(actions, "START NEW CAREER", _show_career_form, true, 42)
	_add_button_to(actions, "CONTINUE", _continue_latest, false, 42)

	var hero_stat := PanelContainer.new()
	hero_stat.custom_minimum_size = Vector2(180, 118)
	hero_stat.add_theme_stylebox_override("panel", _panel_style(Color("#173a3b"), 12))
	hero_row.add_child(hero_stat)
	var stat_box := VBoxContainer.new()
	stat_box.alignment = BoxContainer.ALIGNMENT_CENTER
	stat_box.add_theme_constant_override("separation", 4)
	hero_stat.add_child(stat_box)
	stat_box.add_child(_label("90:00", 35, ACCENT))
	stat_box.add_child(_label("MATCHDAY", 10, TEXT))
	stat_box.add_child(_label("11 v 11  •  LIVE TV", 9, MUTED))

	var league_card := _make_card(Color("#10232c"))
	_content.add_child(league_card)
	var league_body := VBoxContainer.new()
	league_body.add_theme_constant_override("separation", 8)
	league_card.add_child(league_body)
	var league_heading := HBoxContainer.new()
	league_body.add_child(league_heading)
	var league_title := _label("FEATURED LEAGUE  •  RUSSIAN PREMIER LEAGUE", 15, TEXT)
	league_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	league_heading.add_child(league_title)
	league_heading.add_child(_label("8 LEAGUES  •  148 CLUBS IN THE DATABASE", 10, ACCENT))
	var clubs_grid := GridContainer.new()
	clubs_grid.columns = 4
	clubs_grid.add_theme_constant_override("h_separation", 8)
	clubs_grid.add_theme_constant_override("v_separation", 7)
	league_body.add_child(clubs_grid)
	for club in ClubCatalog.get_league_clubs("rpl"):
		var tile := _make_card(Color("#172e37"))
		tile.custom_minimum_size = Vector2(0, 52)
		clubs_grid.add_child(tile)
		var tile_row := HBoxContainer.new()
		tile_row.add_theme_constant_override("separation", 8)
		tile.add_child(tile_row)
		var crest := PanelContainer.new()
		crest.custom_minimum_size = Vector2(36, 36)
		crest.add_theme_stylebox_override("panel", _panel_style(Color(str(club.get("primary_color", "#176d58"))), 7))
		tile_row.add_child(crest)
		var initials := _label(str(club.get("short", "FC")), 9, Color("#ffffff"))
		initials.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		crest.add_child(initials)
		var identity := VBoxContainer.new()
		identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		identity.alignment = BoxContainer.ALIGNMENT_CENTER
		identity.add_theme_constant_override("separation", 1)
		tile_row.add_child(identity)
		identity.add_child(_label(str(club.get("name", "Club")), 10, TEXT))
		identity.add_child(_label(str(club.get("city", "")), 8, MUTED))

	var quick_row := GridContainer.new()
	quick_row.columns = 3
	quick_row.add_theme_constant_override("h_separation", 9)
	quick_row.add_theme_constant_override("v_separation", 0)
	_content.add_child(quick_row)
	_add_feature_card(quick_row, "CAREER MODE", "Train, develop and earn contracts.")
	_add_feature_card(quick_row, "MATCHDAY", "Play a full 11 v 11 match.")
	_add_feature_card(quick_row, "WORLD FOOTBALL", "Explore 8 leagues and 148 real clubs.")

func _continue_latest() -> void:
	var profiles := ProfileStore.list_profiles()
	if profiles.is_empty():
		_show_career_form()
		return
	_load_profile(str(profiles[0].get("profile_id", "")))


func _show_clubs(league_id: String = "rpl") -> void:
	_select_main_tab(2)
	_clear_content()
	var selected_league := ClubCatalog.get_league_by_id(league_id)
	if selected_league.is_empty():
		selected_league = ClubCatalog.get_league_by_id("rpl")
		league_id = "rpl"
	var heading := HBoxContainer.new()
	_content.add_child(heading)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title_box)
	title_box.add_child(_label("WORLD FOOTBALL DATABASE  /  2026–27", 10, ACCENT))
	title_box.add_child(_label("CLUB DIRECTORY", 26, TEXT))
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 10)
	_content.add_child(filter_row)
	filter_row.add_child(_label("LEAGUE", 11, MUTED))
	var league_select := OptionButton.new()
	league_select.custom_minimum_size = Vector2(280, 38)
	for league in ClubCatalog.all_leagues():
		league_select.add_item("%s  •  %s" % [league.get("name", ""), league.get("country", "")])
		league_select.set_item_metadata(league_select.item_count - 1, str(league.get("id", "")))
		if str(league.get("id", "")) == league_id:
			league_select.select(league_select.item_count - 1)
	filter_row.add_child(league_select)
	filter_row.add_child(_label("%d CLUBS  •  %s" % [
		int(selected_league.get("team_count", 0)),
		str(selected_league.get("country", "")).to_upper()
	], 10, ACCENT))
	league_select.item_selected.connect(func(index: int) -> void:
		_show_clubs(str(league_select.get_item_metadata(index)))
	)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	_content.add_child(grid)
	for club in ClubCatalog.get_league_clubs(league_id):
		var tile := _make_card(Color("#132a35"))
		tile.custom_minimum_size = Vector2(0, 84)
		grid.add_child(tile)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		tile.add_child(row)
		var crest := PanelContainer.new()
		crest.custom_minimum_size = Vector2(50, 50)
		crest.add_theme_stylebox_override("panel", _panel_style(Color(str(club.get("primary_color", "#176d58"))), 10))
		row.add_child(crest)
		var short_label := _label(str(club.get("short", "FC")), 11, Color("#ffffff"))
		short_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		crest.add_child(short_label)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.alignment = BoxContainer.ALIGNMENT_CENTER
		details.add_theme_constant_override("separation", 2)
		row.add_child(details)
		details.add_child(_label(str(club.get("name", "")), 11, TEXT))
		details.add_child(_label(str(club.get("city", "")), 9, MUTED))
		details.add_child(_label("REP  •  %02d" % int(club.get("reputation", 50)), 8, ACCENT))
	_content.add_child(_label("Real club names and competition participants; generated player squads, staff, ratings and wages are gameplay placeholders. Official crests and likenesses are not bundled.", 9, MUTED))

func _show_settings() -> void:
	_select_main_tab(4)
	_clear_content()
	_content.add_child(_label("SETTINGS  /  GRAPHICS, DISPLAY & LANGUAGE", 10, ACCENT))
	_content.add_child(_label("MAKE THE GAME YOURS", 25, TEXT))

	var tabs := TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.custom_minimum_size.y = 0
	_content.add_child(tabs)

	var graphics_scroll := VBoxContainer.new()
	tabs.add_child(graphics_scroll)
	tabs.set_tab_title(0, GameLocalization.translate_text("GRAPHICS"))
	var graphics := VBoxContainer.new()
	graphics.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	graphics.add_theme_constant_override("separation", 10)
	graphics_scroll.add_child(graphics)
	_add_option_setting(graphics, "Rendering resolution", "Lower scales improve performance; higher scales look sharper.", "render_scale", [
		["50%", 0.5], ["67%", 0.67], ["75%", 0.75], ["85%", 0.85], ["100%", 1.0]
	])
	_add_option_setting(graphics, "Anti-aliasing", "FXAA smooths 3D edges with a small performance cost.", "anti_aliasing", [
		["Off", 0], ["FXAA", 1]
	])
	_add_option_setting(graphics, "Shadow quality", "Changes whether pitch and stadium lighting cast shadows.", "shadow_quality", [
		["Off", 0], ["Medium", 1], ["High", 2]
	])
	_add_option_setting(graphics, "Pitch detail", "Controls grass striping and additional stadium details.", "pitch_detail", [
		["Low", 0], ["Medium", 1], ["High", 2]
	])
	_add_option_setting(graphics, "Player model detail", "Toggles additional player model parts and kit details.", "model_detail", [
		["Low", 0], ["Medium", 1], ["High", 2]
	])
	_add_option_setting(graphics, "Animation quality", "Controls the amount of procedural gait animation.", "animation_quality", [
		["Low", 0], ["Medium", 1], ["High", 2]
	])

	var display_scroll := VBoxContainer.new()
	tabs.add_child(display_scroll)
	tabs.set_tab_title(1, GameLocalization.translate_text("DISPLAY"))
	var display := VBoxContainer.new()
	display.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	display.add_theme_constant_override("separation", 10)
	display_scroll.add_child(display)
	_add_option_setting(display, "Screen mode", "Switch between windowed and fullscreen presentation.", "display_mode", [
		["Windowed", 0], ["Fullscreen", 1]
	])
	_add_option_setting(display, "Window resolution", "Applied when the game is running in windowed mode.", "resolution", [
		["1280 × 720", "1280x720"], ["1600 × 900", "1600x900"], ["1920 × 1080", "1920x1080"]
	])
	_add_check_setting(display, "Vertical sync", "Reduces screen tearing; may limit the frame rate.", "vsync")
	_add_option_setting(display, "Frame rate limit", "Choose a frame limit or remove the cap.", "fps_limit", [
		["30 FPS", 30], ["60 FPS", 60], ["90 FPS", 90], ["120 FPS", 120], ["144 FPS", 144], ["240 FPS", 240], ["Unlimited", 0]
	])
	_add_check_setting(display, "Show FPS counter", "Display live frame rate in the match HUD.", "show_fps")

	var language_scroll := VBoxContainer.new()
	tabs.add_child(language_scroll)
	tabs.set_tab_title(2, GameLocalization.translate_text("LANGUAGE"))
	var language_box := VBoxContainer.new()
	language_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_box.add_theme_constant_override("separation", 10)
	language_scroll.add_child(language_box)
	_add_option_setting(language_box, "Language", "The interface can be switched between Russian and English.", "language", [
		["Русский", "ru"], ["English", "en"]
	])
	language_box.add_child(_label("Changes are saved automatically.", 12, MUTED))

	_add_button("RETURN TO MENU", _show_home)


func _add_feature_card(parent: Control, heading: String, description: String) -> void:
	var card := _make_card(Color("#10232c"))
	parent.add_child(card)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 7)
	card.add_child(body)
	body.add_child(_label(heading, 12, ACCENT))
	body.add_child(_label(description, 12, MUTED))


func _add_sidebar_button(parent: Control, caption: String, callback: Callable, highlighted: bool = false) -> void:
	var button := Button.new()
	button.text = GameLocalization.translate_text(caption)
	button.custom_minimum_size = Vector2(0, 44)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", TEXT)
	button.add_theme_color_override("font_hover_color", TEXT)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#163641") if highlighted else Color("#102832"), 8))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#205046"), 8))
	button.pressed.connect(callback)
	parent.add_child(button)


func _add_option_setting(parent: Control, heading: String, description: String, key: String, options: Array) -> void:
	var card := _make_card(Color("#102630"))
	parent.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 4)
	row.add_child(text_column)
	text_column.add_child(_label(heading, 13, TEXT))
	text_column.add_child(_label(description, 10, MUTED))
	var selector := OptionButton.new()
	selector.custom_minimum_size = Vector2(200, 38)
	for option_data in options:
		selector.add_item(GameLocalization.translate_text(str(option_data[0])))
		selector.set_item_metadata(selector.item_count - 1, option_data[1])
	var current_value: Variant = GameSettings.get_setting(key, options[0][1])
	for index in range(selector.item_count):
		if selector.get_item_metadata(index) == current_value:
			selector.select(index)
	selector.item_selected.connect(func(index: int) -> void:
		GameSettings.set_setting(key, selector.get_item_metadata(index))
		if key == "language":
			call_deferred("_show_settings")
	)
	row.add_child(selector)


func _add_check_setting(parent: Control, heading: String, description: String, key: String) -> void:
	var card := _make_card(Color("#102630"))
	parent.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 4)
	row.add_child(text_column)
	text_column.add_child(_label(heading, 13, TEXT))
	text_column.add_child(_label(description, 10, MUTED))
	var toggle := CheckButton.new()
	toggle.button_pressed = bool(GameSettings.get_setting(key, true))
	toggle.toggled.connect(func(enabled: bool) -> void:
		GameSettings.set_setting(key, enabled)
	)
	row.add_child(toggle)


func _show_career_form() -> void:
	_select_main_tab(1)
	_clear_content()
	_creator_attribute_sliders.clear()
	_content.add_child(_label("PLAYER CREATION  /  NEW CAREER", 10, ACCENT))
	_content.add_child(_label("CREATE YOUR FOOTBALLER", 25, TEXT))

	var tabs := TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.custom_minimum_size.y = 0
	_content.add_child(tabs)

	var identity_scroll := VBoxContainer.new()
	tabs.add_child(identity_scroll)
	tabs.set_tab_title(0, GameLocalization.translate_text("IDENTITY"))
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 10)
	identity_scroll.add_child(identity)
	identity.add_child(_label("PLAYER NAME", 11, MUTED))
	_name_input = LineEdit.new()
	_name_input.placeholder_text = "e.g. Alex Carter"
	_name_input.text = ClubCatalog.generate_player_name()
	_name_input.max_length = 32
	_name_input.custom_minimum_size.y = 40
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	name_row.add_child(_name_input)
	_add_button_to(name_row, GameLocalization.translate_text("GENERATE NAME"), _generate_player_name, false, 40)
	identity.add_child(name_row)
	identity.add_child(_label("NATIONALITY", 11, MUTED))
	_nationality_input = LineEdit.new()
	_nationality_input.text = "England"
	_nationality_input.max_length = 40
	_nationality_input.custom_minimum_size.y = 40
	identity.add_child(_nationality_input)

	_creator_age = _creator_spin(16, 40, 18)
	_add_creator_row(identity, "AGE", _creator_age)
	_position_select = OptionButton.new()
	for position in ["ST", "LW", "RW", "CAM", "CM", "CDM", "LB", "CB", "RB", "GK"]:
		_position_select.add_item(position)
		_position_select.set_item_metadata(_position_select.item_count - 1, position)
	_add_creator_row(identity, "PRIMARY POSITION", _position_select)
	_position_select.item_selected.connect(_on_creator_position_changed)

	var physical_scroll := VBoxContainer.new()
	tabs.add_child(physical_scroll)
	tabs.set_tab_title(1, GameLocalization.translate_text("PHYSICAL"))
	var physical := VBoxContainer.new()
	physical.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	physical.add_theme_constant_override("separation", 12)
	physical_scroll.add_child(physical)
	physical.add_child(_label("PLAYER BUILD", 16, ACCENT))
	physical.add_child(_label("Your body profile affects the on-pitch model proportions.", 12, MUTED))
	_creator_height = _creator_spin(150, 210, 180)
	_add_creator_row(physical, "HEIGHT (CM)", _creator_height)
	_creator_weight = _creator_spin(45, 120, 75)
	_add_creator_row(physical, "WEIGHT (KG)", _creator_weight)
	_creator_foot = OptionButton.new()
	_creator_foot.add_item("Right")
	_creator_foot.set_item_metadata(0, "Right")
	_creator_foot.add_item("Left")
	_creator_foot.set_item_metadata(1, "Left")
	_add_creator_row(physical, "PREFERRED FOOT", _creator_foot)
	_creator_number = _creator_spin(1, 99, 10)
	_add_creator_row(physical, "SHIRT NUMBER", _creator_number)
	var body_card := _make_card(Color("#102b2e"))
	physical.add_child(body_card)
	var body_note := _label("PROFILE PREVIEW  •  %d CM  /  %d KG" % [int(_creator_height.value), int(_creator_weight.value)], 14, TEXT)
	body_card.add_child(body_note)
	_creator_height.value_changed.connect(func(_value: float) -> void:
		body_note.text = "PROFILE PREVIEW  •  %d CM  /  %d KG" % [int(_creator_height.value), int(_creator_weight.value)]
	)
	_creator_weight.value_changed.connect(func(_value: float) -> void:
		body_note.text = "PROFILE PREVIEW  •  %d CM  /  %d KG" % [int(_creator_height.value), int(_creator_weight.value)]
	)

	var attributes_scroll := VBoxContainer.new()
	tabs.add_child(attributes_scroll)
	tabs.set_tab_title(2, GameLocalization.translate_text("ATTRIBUTES"))
	var attributes_box := VBoxContainer.new()
	attributes_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attributes_box.add_theme_constant_override("separation", 8)
	attributes_scroll.add_child(attributes_box)
	var default_attributes := CareerRules.starting_attributes("ST")
	_creator_points_label = _label("ATTRIBUTE POINTS  /  430", 15, ACCENT)
	attributes_box.add_child(_creator_points_label)
	attributes_box.add_child(_label("Adjust the seven core attributes. Your total cannot exceed the career-creation budget.", 12, MUTED))
	for attribute in CareerRules.ATTRIBUTE_KEYS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		attributes_box.add_child(row)
		var stat_label := _label(attribute.to_upper(), 12, TEXT)
		stat_label.custom_minimum_size.x = 150
		stat_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(stat_label)
		var stat_input := _creator_spin(1, 99, int(default_attributes.get(attribute, 40)))
		stat_input.custom_minimum_size.x = 110
		stat_input.value_changed.connect(func(_value: float) -> void:
			_update_creator_points()
		)
		_creator_attribute_sliders[attribute] = stat_input
		row.add_child(stat_input)
	_update_creator_points()

	var club_scroll := VBoxContainer.new()
	tabs.add_child(club_scroll)
	tabs.set_tab_title(3, GameLocalization.translate_text("STARTING CLUB"))
	var club_box := VBoxContainer.new()
	club_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	club_box.add_theme_constant_override("separation", 10)
	club_scroll.add_child(club_box)
	club_box.add_child(_label("CHOOSE YOUR FIRST CONTRACT", 16, ACCENT))
	club_box.add_child(_label("Club and generated squad names are shown in English.", 12, MUTED))
	_creator_league_select = OptionButton.new()
	_creator_league_select.custom_minimum_size.y = 42
	for league in ClubCatalog.all_leagues():
		_creator_league_select.add_item("%s  •  %s" % [league.get("name", ""), league.get("country", "")])
		_creator_league_select.set_item_metadata(_creator_league_select.item_count - 1, str(league.get("id", "")))
	_add_creator_row(club_box, "CHOOSE LEAGUE", _creator_league_select)
	_creator_league_select.item_selected.connect(_on_creator_league_changed)
	_club_select = OptionButton.new()
	_club_select.custom_minimum_size.y = 42
	_add_creator_row(club_box, "STARTING CLUB", _club_select)
	_creator_club_info = _label("", 13, TEXT)
	var club_card := _make_card(Color("#102b2e"))
	club_card.add_child(_creator_club_info)
	club_box.add_child(club_card)
	_club_select.item_selected.connect(_on_creator_club_changed)
	if _creator_league_select.item_count > 0:
		_creator_league_select.select(0)
		_on_creator_league_changed(0)

	var action_row := HBoxContainer.new()
	_content.add_child(action_row)
	_add_button_to(action_row, "CREATE CAREER", _create_player, true, 48)
	_add_button_to(action_row, "BACK", _show_home, false, 48)
	_status = _label("", 12, Color("#ffb3a7"))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_status)


func _creator_spin(minimum: float, maximum: float, initial: float) -> SpinBox:
	var control := SpinBox.new()
	control.min_value = minimum
	control.max_value = maximum
	control.step = 1
	control.value = initial
	control.custom_minimum_size = Vector2(150, 38)
	return control


func _add_creator_row(parent: Control, caption: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	parent.add_child(row)
	var field_label := _label(caption, 11, MUTED)
	field_label.custom_minimum_size.x = 190
	field_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(field_label)
	row.add_child(control)


func _on_creator_position_changed(index: int) -> void:
	if _position_select == null or _creator_attribute_sliders.is_empty():
		return
	var position := str(_position_select.get_item_metadata(index))
	var defaults := CareerRules.starting_attributes(position)
	for key in CareerRules.ATTRIBUTE_KEYS:
		var input: SpinBox = _creator_attribute_sliders[key]
		input.value = int(defaults.get(key, 40))
	_update_creator_points()


func _update_creator_points() -> void:
	if _creator_points_label == null:
		return
	var attributes: Dictionary = {}
	for key in CareerRules.ATTRIBUTE_KEYS:
		if _creator_attribute_sliders.has(key):
			attributes[key] = int((_creator_attribute_sliders[key] as SpinBox).value)
	var used := CareerRules.attribute_points_used(attributes)
	var remaining := CareerRules.ATTRIBUTE_BUDGET - used
	_creator_points_label.text = "ATTRIBUTE POINTS  •  %d / %d USED  •  %d REMAINING" % [
		used, CareerRules.ATTRIBUTE_BUDGET, remaining
	]
	_creator_points_label.add_theme_color_override("font_color", ACCENT if remaining >= 0 else Color("#ff817e"))


func _on_creator_league_changed(index: int) -> void:
	if _creator_league_select == null or _club_select == null:
		return
	var league_id := str(_creator_league_select.get_item_metadata(index))
	_club_select.clear()
	for club in ClubCatalog.get_league_clubs(league_id):
		_club_select.add_item("%s  —  %s" % [club.get("name", ""), club.get("city", "")])
		_club_select.set_item_metadata(_club_select.item_count - 1, str(club.get("id", "")))
	if _club_select.item_count > 0:
		_club_select.select(0)
		_on_creator_club_changed(0)


func _on_creator_club_changed(index: int) -> void:
	if _club_select == null or _club_select.item_count == 0:
		return
	var club_id := str(_club_select.get_item_metadata(index))
	var club := ClubCatalog.get_by_id(club_id)
	var league := ClubCatalog.get_league_by_id(str(club.get("league_id", "")))
	_creator_club_info.text = "%s  •  %s\nMANAGER DATA  •  GAMEPLAY PLACEHOLDER\nHOME GROUND  •  %s\nREPUTATION ESTIMATE  •  %d" % [
		str(league.get("name", "League")), str(league.get("country", "")),
		ClubCatalog.get_stadium(club_id), int(club.get("reputation", 65))
	]


func _generate_player_name() -> void:
	if _name_input != null:
		_name_input.text = ClubCatalog.generate_player_name()


func _create_player() -> void:
	var attributes: Dictionary = {}
	for key in CareerRules.ATTRIBUTE_KEYS:
		attributes[key] = int((_creator_attribute_sliders[key] as SpinBox).value)
	if CareerRules.attribute_points_used(attributes) > CareerRules.ATTRIBUTE_BUDGET:
		_status.text = "The player exceeds the 430-point attribute budget. Reduce one or more attributes."
		return
	var club_id := str(_club_select.get_item_metadata(_club_select.selected))
	var custom_data := {
		"age": int(_creator_age.value),
		"height_cm": int(_creator_height.value),
		"weight_kg": int(_creator_weight.value),
		"preferred_foot": str(_creator_foot.get_item_metadata(_creator_foot.selected)),
		"shirt_number": int(_creator_number.value),
		"attributes": attributes
	}
	var result := ProfileStore.create_profile(
		_name_input.text,
		str(_position_select.get_item_metadata(_position_select.selected)),
		_nationality_input.text,
		club_id,
		custom_data
	)
	if not result.get("ok", false):
		_status.text = str(result.get("error", "Could not create career."))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _show_profiles() -> void:
	_select_main_tab(3)
	_clear_content()
	var heading := HBoxContainer.new()
	_content.add_child(heading)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title_box)
	title_box.add_child(_label("CAREER ARCHIVE", 10, ACCENT))
	title_box.add_child(_label("SAVED CAREERS", 27, TEXT))
	var profiles := ProfileStore.list_profiles()
	if profiles.is_empty():
		var empty := _make_card(Color("#102b2e"))
		empty.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_content.add_child(empty)
		var empty_box := VBoxContainer.new()
		empty_box.alignment = BoxContainer.ALIGNMENT_CENTER
		empty_box.add_theme_constant_override("separation", 10)
		empty.add_child(empty_box)
		empty_box.add_child(_label("NO CAREERS YET", 21, TEXT))
		empty_box.add_child(_label("Your saved players will appear here.", 12, MUTED))
		_add_button_to(empty_box, "CREATE FIRST CAREER", _show_career_form, true, 46)
		return

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_content.add_child(grid)
	for profile in profiles:
		var player: Dictionary = profile.get("player", {})
		var profile_id := str(profile.get("profile_id", ""))
		var card := _make_card(Color("#132a35"))
		card.custom_minimum_size = Vector2(0, 92)
		grid.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 5)
		card.add_child(body)
		var line := HBoxContainer.new()
		body.add_child(line)
		var identity := VBoxContainer.new()
		identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(identity)
		identity.add_child(_label(str(player.get("name", "Unknown")), 15, TEXT))
		identity.add_child(_label("%s  •  %s  •  AGE %s" % [
			str(player.get("club_name", "No club")),
			str(player.get("position", "CM")),
			str(player.get("age", 18))
		], 9, MUTED))
		line.add_child(_label("%02d OVR" % int(player.get("overall_rating", 1)), 18, ACCENT))
		_add_button_to(body, "CONTINUE CAREER", _load_profile.bind(profile_id), true, 34)

func _load_profile(profile_id: String) -> void:
	var result := ProfileStore.load_profile(profile_id)
	if not result.get("ok", false):
		_show_profiles()
		_content.add_child(_label(str(result.get("error", "Could not load career.")), 12, Color("#ffb3a7")))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _show_dashboard() -> void:
	_select_main_tab(0)
	_clear_content()
	if _active_profile.is_empty():
		_show_home()
		return
	var player: Dictionary = _active_profile.get("player", {})
	var career: Dictionary = _active_profile.get("career", {})
	var contract: Dictionary = career.get("contract", {})
	var club_name := str(player.get("club_name", "Free agent"))
	var league_id := str(player.get("league_id", ClubCatalog.get_league_id_for_club(str(player.get("club_id", "")))))
	var league_data := ClubCatalog.get_league_by_id(league_id)
	var season_weeks := ClubCatalog.get_season_weeks(league_id)

	var heading := HBoxContainer.new()
	_content.add_child(heading)
	var heading_left := VBoxContainer.new()
	heading_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(heading_left)
	heading_left.add_child(_label("PLAYER CAREER  /  SEASON %02d  /  WEEK %02d" % [
		int(career.get("season", 1)), int(career.get("week", 1))
	], 10, ACCENT))
	heading_left.add_child(_label("WELCOME BACK, %s" % str(player.get("name", "PLAYER")).to_upper(), 25, TEXT))
	_add_button_to(heading, "MAIN MENU", _show_home, false, 38)

	var hero := _make_card(Color("#15343b"))
	hero.custom_minimum_size.y = 126
	_content.add_child(hero)
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 20)
	hero.add_child(hero_row)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	identity.add_theme_constant_override("separation", 5)
	hero_row.add_child(identity)
	identity.add_child(_label("CURRENT CLUB  •  %s  •  %s" % [str(player.get("position", "CM")), str(league_data.get("name", "League"))], 10, ACCENT))
	identity.add_child(_label(club_name, 24, TEXT))
	identity.add_child(_label("%s  •  AGE %d  •  #%02d  •  %s FOOT" % [
		str(player.get("nationality", "Unknown")),
		int(player.get("age", 18)),
		int(player.get("shirt_number", 10)),
		str(player.get("preferred_foot", "Right")).to_upper()
	], 11, MUTED))
	var rating := PanelContainer.new()
	rating.custom_minimum_size = Vector2(118, 94)
	rating.add_theme_stylebox_override("panel", _panel_style(Color("#214a43"), 12))
	hero_row.add_child(rating)
	var rating_box := VBoxContainer.new()
	rating_box.alignment = BoxContainer.ALIGNMENT_CENTER
	rating_box.add_theme_constant_override("separation", 0)
	rating.add_child(rating_box)
	rating_box.add_child(_label("OVERALL", 9, MUTED))
	rating_box.add_child(_label("%02d" % int(player.get("overall_rating", 1)), 35, ACCENT))

	var metrics := GridContainer.new()
	metrics.columns = 5
	metrics.add_theme_constant_override("h_separation", 9)
	metrics.add_theme_constant_override("v_separation", 0)
	_content.add_child(metrics)
	_add_metric(metrics, "FITNESS", "%d%%" % int(player.get("fitness", 90)), ACCENT)
	_add_metric(metrics, "MORALE", "%d%%" % int(player.get("morale", 65)), TEXT)
	_add_metric(metrics, "FORM", "%d%%" % int(player.get("form", 50)), TEXT)
	_add_metric(metrics, "TRAINING POINTS", "%d" % int(career.get("training_points", 0)), ACCENT)
	_add_metric(metrics, "MANAGER TRUST", "%d%%" % int(career.get("manager_trust", 50)), TEXT)

	var lower := GridContainer.new()
	lower.columns = 2
	lower.add_theme_constant_override("h_separation", 10)
	lower.add_theme_constant_override("v_separation", 0)
	lower.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(lower)

	var match_card := _make_card(Color("#132a35"))
	match_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lower.add_child(match_card)
	var match_body := VBoxContainer.new()
	match_body.add_theme_constant_override("separation", 7)
	match_card.add_child(match_body)
	match_body.add_child(_label("MATCH CENTRE", 10, ACCENT))
	var match_history: Array = career.get("match_history", [])
	if match_history.is_empty():
		match_body.add_child(_label("YOUR FIRST MATCH AWAITS", 17, TEXT))
		match_body.add_child(_label("Take your place in the starting XI and play your first fixture.", 10, MUTED))
	else:
		var latest: Dictionary = match_history.back()
		var result_color := ACCENT if str(latest.get("outcome", "")) == "Win" else (Color("#ffb3a7") if str(latest.get("outcome", "")) == "Loss" else MUTED)
		match_body.add_child(_label("LATEST RESULT  •  WEEK %02d" % int(latest.get("week", 1)), 9, MUTED))
		match_body.add_child(_label("%s  %d — %d  %s" % [
			club_name, int(latest.get("team_goals", 0)), int(latest.get("opponent_goals", 0)),
			str(latest.get("opponent_name", "Opponent"))
		], 17, TEXT))
		match_body.add_child(_label("%s  •  PLAYER RATING %.1f  •  %d GOALS  •  %d ASSISTS" % [
			str(latest.get("outcome", "Draw")).to_upper(),
			float(latest.get("player_rating", 0.0)),
			int(latest.get("player_goals", 0)),
			int(latest.get("player_assists", 0))
		], 9, result_color))
	var match_actions := HBoxContainer.new()
	match_actions.add_theme_constant_override("separation", 7)
	match_body.add_child(match_actions)
	_add_button_to(match_actions, "PLAY NEXT MATCH", _start_match, true, 38)
	_add_button_to(match_actions, "CAREER HUB", _show_career_management, false, 38)

	var season_card := _make_card(Color("#132a35"))
	season_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lower.add_child(season_card)
	var season_body := VBoxContainer.new()
	season_body.add_theme_constant_override("separation", 7)
	season_card.add_child(season_body)
	season_body.add_child(_label("SEASON OVERVIEW", 10, ACCENT))
	season_body.add_child(_label("%s  •  WEEK %02d / %02d" % [
		str(league_data.get("name", "LEAGUE")).to_upper(),
		int(career.get("week", 1)), season_weeks
	], 14, TEXT))
	var week_bar := ProgressBar.new()
	week_bar.min_value = 0
	week_bar.max_value = season_weeks
	week_bar.value = int(career.get("week", 1))
	week_bar.show_percentage = false
	week_bar.custom_minimum_size.y = 9
	season_body.add_child(week_bar)
	season_body.add_child(_label("APPEARANCES  %d    GOALS  %d    ASSISTS  %d" % [
		int(career.get("appearances", 0)), int(career.get("goals", 0)), int(career.get("assists", 0))
	], 10, TEXT))
	season_body.add_child(_label("CONTRACT  •  %s  •  %d YEARS LEFT" % [
		str(contract.get("status", "Unknown")).to_upper(), int(contract.get("years_remaining", 0))
	], 9, MUTED))
	if not str(player.get("injury", "")).is_empty():
		season_body.add_child(_label("INJURY  •  %s (%d WEEKS)" % [
			str(player.get("injury", "")), int(player.get("injury_weeks", 0))
		], 10, Color("#ffb3a7")))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	_content.add_child(footer)
	_add_button_to(footer, "CAREER MANAGEMENT", _show_career_management, true, 42)
	_add_button_to(footer, "ADVANCE WEEK", _advance_week, false, 42)
	_add_button_to(footer, "SAVE CAREER", _save_current_profile, false, 42)

func _train_attribute(attribute: String) -> void:
	var result := CareerService.train(_active_profile, attribute)
	if not result.get("ok", false):
		_show_dashboard()
		_content.add_child(_label(str(result.get("error", "Training failed.")), 12, Color("#ffb3a7")))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _save_current_profile() -> void:
	var result := ProfileStore.save_profile(_active_profile)
	_show_dashboard()
	var message := "Career saved successfully." if result.get("ok", false) else str(result.get("error", "Save failed."))
	_content.add_child(_label(message, 12, ACCENT if result.get("ok", false) else Color("#ffb3a7")))


func _start_match() -> void:
	if not str(_active_profile.get("player",{}).get("injury","")).is_empty():
		_content.add_child(_label("You cannot play while injured.",13,MUTED))
		return
	get_tree().set_meta("live_career",_active_profile.duplicate(true))
	get_tree().change_scene_to_file("res://scenes/match.tscn")


func _show_career_management() -> void:
	_select_main_tab(0)
	_clear_content()
	var player: Dictionary = _active_profile.get("player", {})
	var career: Dictionary = _active_profile.get("career", {})
	var contract: Dictionary = career.get("contract", {})
	var club_id := str(player.get("club_id", ""))

	var heading := HBoxContainer.new()
	_content.add_child(heading)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title_box)
	title_box.add_child(_label("CAREER OPERATIONS", 10, ACCENT))
	title_box.add_child(_label("MANAGE YOUR FOOTBALL LIFE", 23, TEXT))
	_add_button_to(heading, "BACK TO DASHBOARD", _show_dashboard, false, 38)

	var tabs := TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(tabs)

	var development := VBoxContainer.new()
	development.add_theme_constant_override("separation", 9)
	tabs.add_child(development)
	tabs.set_tab_title(0, "DEVELOPMENT")
	development.add_child(_label("TRAINING PLAN", 10, ACCENT))
	var plan_row := HBoxContainer.new()
	plan_row.add_theme_constant_override("separation", 10)
	development.add_child(plan_row)
	var plan_select := OptionButton.new()
	plan_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for plan_id in CareerRules.training_plan_ids():
		var plan_data := CareerRules.plan(plan_id)
		plan_select.add_item(GameLocalization.translate_text(str(plan_data.get("name", plan_id))))
		plan_select.set_item_metadata(plan_select.item_count - 1, plan_id)
	var selected_plan := str(career.get("training_plan", "balanced"))
	for i in range(plan_select.item_count):
		if str(plan_select.get_item_metadata(i)) == selected_plan:
			plan_select.select(i)
	plan_row.add_child(plan_select)
	_add_button_to(plan_row, "SAVE PLAN", func():
		var result := CareerService.set_training_plan(_active_profile, str(plan_select.get_item_metadata(plan_select.selected)))
		if result.get("ok", false):
			_active_profile = result["profile"]
		_show_career_management()
	, true, 38)
	var condition := _make_card(Color("#132a35"))
	development.add_child(condition)
	var condition_row := HBoxContainer.new()
	condition_row.add_theme_constant_override("separation", 18)
	condition.add_child(condition_row)
	_add_metric(condition_row, "FITNESS", "%d / 100" % int(player.get("fitness", 90)), ACCENT)
	_add_metric(condition_row, "MORALE", "%d / 100" % int(player.get("morale", 65)), TEXT)
	_add_metric(condition_row, "FORM", "%d / 100" % int(player.get("form", 50)), TEXT)
	var attr_heading := HBoxContainer.new()
	development.add_child(attr_heading)
	attr_heading.add_child(_label("PLAYER ATTRIBUTES", 13, TEXT))
	var attributes: Dictionary = player.get("attributes", {})
	var attributes_grid := GridContainer.new()
	attributes_grid.columns = 2
	attributes_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	attributes_grid.add_theme_constant_override("h_separation", 9)
	attributes_grid.add_theme_constant_override("v_separation", 7)
	development.add_child(attributes_grid)
	for attribute in CareerRules.ATTRIBUTE_KEYS:
		var value := int(attributes.get(attribute, 1))
		var card := _make_card(Color("#122833"))
		attributes_grid.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 3)
		card.add_child(body)
		var top := HBoxContainer.new()
		body.add_child(top)
		var attr_label := _label(attribute.capitalize(), 11, TEXT)
		attr_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(attr_label)
		top.add_child(_label("%02d / 99" % value, 10, ACCENT))
		var bar := ProgressBar.new()
		bar.min_value = 1
		bar.max_value = 99
		bar.value = value
		bar.show_percentage = false
		bar.custom_minimum_size.y = 6
		body.add_child(bar)
		if int(career.get("training_points", 0)) > 0 and value < 99:
			var gain := CareerRules.expected_training_gain(int(player.get("age", 18)), value)
			_add_button_to(body, "TRAIN  +%d" % gain, _train_attribute.bind(attribute), false, 28)

	var squad_page := VBoxContainer.new()
	squad_page.add_theme_constant_override("separation", 7)
	tabs.add_child(squad_page)
	tabs.set_tab_title(1, "FIRST TEAM")
	var squad_heading := HBoxContainer.new()
	squad_page.add_child(squad_heading)
	var squad_title := _label("FIRST TEAM  •  22 REGISTERED PLAYERS", 12, ACCENT)
	squad_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	squad_heading.add_child(squad_title)
	squad_heading.add_child(_label("MANAGER  •  %s" % ClubCatalog.get_manager(club_id), 9, MUTED))
	squad_heading.add_child(_label("GROUND  •  %s" % ClubCatalog.get_stadium(club_id), 9, MUTED))
	var squad_grid := GridContainer.new()
	squad_grid.columns = 2
	squad_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	squad_grid.add_theme_constant_override("h_separation", 9)
	squad_grid.add_theme_constant_override("v_separation", 4)
	squad_page.add_child(squad_grid)
	var squad := ClubCatalog.get_squad(club_id)
	for member in squad:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _panel_style(Color("#132a35"), 7))
		squad_grid.add_child(row)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 7)
		row.add_child(line)
		line.add_child(_label("#%02d" % int(member.get("shirt_number", 0)), 10, ACCENT))
		var name_box := VBoxContainer.new()
		name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_box.add_theme_constant_override("separation", 0)
		line.add_child(name_box)
		name_box.add_child(_label(str(member.get("name", "Player")), 10, TEXT))
		name_box.add_child(_label("%s  •  %s" % [
			str(member.get("position", "")), str(member.get("role", "Squad"))
		], 8, MUTED))
		line.add_child(_label("%02d" % int(member.get("overall", 1)), 12, ACCENT))

	var transfer_page := VBoxContainer.new()
	transfer_page.add_theme_constant_override("separation", 9)
	tabs.add_child(transfer_page)
	tabs.set_tab_title(2, "CONTRACTS & TRANSFERS")
	var contract_card := _make_card(Color("#132a35"))
	transfer_page.add_child(contract_card)
	var contract_box := VBoxContainer.new()
	contract_box.add_theme_constant_override("separation", 6)
	contract_card.add_child(contract_box)
	contract_box.add_child(_label("CURRENT CONTRACT  •  %s  •  %d YEARS LEFT  •  %s CREDITS / WEEK" % [
		str(contract.get("status", "Unknown")).to_upper(),
		int(contract.get("years_remaining", 0)),
		str(contract.get("weekly_wage", 0))
	], 10, ACCENT))
	var inputs := HBoxContainer.new()
	inputs.add_theme_constant_override("separation", 8)
	contract_box.add_child(inputs)
	var years_input := SpinBox.new()
	years_input.min_value = 1
	years_input.max_value = 5
	years_input.step = 1
	years_input.value = 2
	years_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inputs.add_child(years_input)
	var wage_input := SpinBox.new()
	wage_input.min_value = 1
	wage_input.max_value = 1000000
	wage_input.step = 10
	wage_input.value = maxi(int(contract.get("weekly_wage", 0)), int(player.get("overall_rating", 1)) * 8)
	wage_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inputs.add_child(wage_input)
	_add_button_to(contract_box, "SUBMIT CONTRACT OFFER", func():
		_renew_contract(int(years_input.value), int(wage_input.value))
	, true, 36)
	transfer_page.add_child(_label("TRANSFER MARKET  •  SELECT A CLUB TO REVIEW ITS OFFER", 10, ACCENT))
	var transfer_league_select := OptionButton.new()
	for league in ClubCatalog.all_leagues():
		transfer_league_select.add_item("%s  •  %s" % [league.get("name", ""), league.get("country", "")])
		transfer_league_select.set_item_metadata(transfer_league_select.item_count - 1, str(league.get("id", "")))
	transfer_page.add_child(transfer_league_select)
	var transfer_grid := GridContainer.new()
	transfer_grid.columns = 4
	transfer_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	transfer_grid.add_theme_constant_override("h_separation", 7)
	transfer_grid.add_theme_constant_override("v_separation", 7)
	transfer_page.add_child(transfer_grid)
	var populate_transfer_grid := func(target_league_id: String) -> void:
		for child in transfer_grid.get_children():
			transfer_grid.remove_child(child)
			child.queue_free()
		for target_club in ClubCatalog.get_league_clubs(target_league_id):
			var target_id := str(target_club.get("id", ""))
			if target_id == club_id:
				continue
			_add_button_to(transfer_grid, str(target_club.get("name", "")).to_upper(), _confirm_transfer.bind(target_id), false, 34)
	transfer_league_select.item_selected.connect(func(index: int) -> void:
		populate_transfer_grid.call(str(transfer_league_select.get_item_metadata(index)))
	)
	if transfer_league_select.item_count > 0:
		var current_league_index := 0
		var current_league_id := ClubCatalog.get_league_id_for_club(club_id)
		for option_index in range(transfer_league_select.item_count):
			if str(transfer_league_select.get_item_metadata(option_index)) == current_league_id:
				current_league_index = option_index
				break
		transfer_league_select.select(current_league_index)
		populate_transfer_grid.call(str(transfer_league_select.get_item_metadata(current_league_index)))

	var league_page := VBoxContainer.new()
	league_page.add_theme_constant_override("separation", 6)
	tabs.add_child(league_page)
	tabs.set_tab_title(3, "LEAGUE TABLE")
	var league_id := ClubCatalog.get_league_id_for_club(club_id)
	var league_data := ClubCatalog.get_league_by_id(league_id)
	league_page.add_child(_label("%s  •  %s  •  %d CLUBS" % [
		str(league_data.get("name", "League")).to_upper(),
		str(league_data.get("country", "")).to_upper(),
		ClubCatalog.get_league_clubs(league_id).size()
	], 11, ACCENT))
	var table_grid := GridContainer.new()
	table_grid.columns = 8
	table_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_grid.add_theme_constant_override("h_separation", 6)
	table_grid.add_theme_constant_override("v_separation", 3)
	league_page.add_child(table_grid)
	for header in ["POS", "CLUB", "MP", "W", "D", "L", "GD", "PTS"]:
		table_grid.add_child(_label(header, 9, ACCENT))
	var league_table: Array = career.get("league_table", [])
	if league_table.is_empty():
		league_table = LeagueSimulator.create_table(league_id)
	for table_index in range(league_table.size()):
		var row: Dictionary = league_table[table_index]
		var club_label := _label(str(row.get("club_name", "")), 9, ACCENT if str(row.get("club_id", "")) == club_id else TEXT)
		table_grid.add_child(_label("%02d" % (table_index + 1), 9, MUTED))
		table_grid.add_child(club_label)
		table_grid.add_child(_label(str(row.get("played", 0)), 9, TEXT))
		table_grid.add_child(_label(str(row.get("won", 0)), 9, TEXT))
		table_grid.add_child(_label(str(row.get("drawn", 0)), 9, TEXT))
		table_grid.add_child(_label(str(row.get("lost", 0)), 9, TEXT))
		table_grid.add_child(_label("%+d" % int(row.get("goal_difference", 0)), 9, TEXT))
		table_grid.add_child(_label(str(row.get("points", 0)), 9, ACCENT))
	var last_round: Dictionary = career.get("last_round", {})
	if not last_round.is_empty():
		league_page.add_child(_label("LATEST MATCHDAY  •  WEEK %02d" % int(last_round.get("week", 0)), 10, ACCENT))
		for result in last_round.get("fixtures", []):
			if bool(result.get("is_player_match", false)):
				league_page.add_child(_label("%s  %d — %d  %s" % [
					str(result.get("home_name", "")),
					int(result.get("home_goals", 0)),
					int(result.get("away_goals", 0)),
					str(result.get("away_name", ""))
				], 9, ACCENT))
				break

func _advance_week() -> void:
	var result := CareerService.advance_week(_active_profile)
	if not result.get("ok", false):
		_show_dashboard()
		_content.add_child(_label(str(result.get("error", "Could not advance week.")), 12, Color("#ffb3a7")))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _renew_contract(years: int, weekly_wage: int) -> void:
	var result := CareerService.renew_contract(_active_profile, years, weekly_wage)
	if not result.get("ok", false):
		_show_career_management()
		_content.add_child(_label(str(result.get("error", "Contract renewal failed.")), 12, Color("#ffb3a7")))
		return
	_active_profile = result["profile"]
	_show_career_management()


func _confirm_transfer(club_id: String) -> void:
	var result := CareerService.transfer_offer(_active_profile,club_id)
	if not result.get("ok",false):
		_show_career_management()
		_content.add_child(_label(str(result.get("error","Transfer offer unavailable.")),12,Color("#ffb3a7")))
		return
	var offer: Dictionary = result["offer"]
	var dialog := ConfirmationDialog.new()
	dialog.title = GameLocalization.translate_text("Transfer offer")
	dialog.dialog_text = GameLocalization.translate_text("Offer from %s\nSquad role: %s\nContract: %s years\nWeekly wage: %s credits\n\nAccept this transfer?") % [
		str(offer["club_name"]),
		str(offer["role"]),
		str(offer["years"]),
		str(offer["weekly_wage"])
	]
	dialog.confirmed.connect(_accept_transfer.bind(club_id))
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()

func _accept_transfer(club_id: String) -> void:
	var result := CareerService.accept_transfer(_active_profile, club_id)
	if not result.get("ok", false):
		_show_career_management()
		_content.add_child(_label(str(result.get("error", "Transfer failed.")), 12, Color("#ffb3a7")))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _show_coop_info() -> void:
	_clear_content()
	_content.add_child(_label("COOPERATIVE CAREER", 13, ACCENT))
	_content.add_child(_label("Play your careers together.", 24, TEXT))
	_content.add_child(_label(
		"Co-op for 2–4 players is a core project goal. Networking, shared progression, "
		+ "session hosting, synchronization, and reconnect support are planned. "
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
		+ "The project uses Godot 4 and is designed around portable career data "
		+ "so a future engine migration remains possible.",
		14, MUTED
	))
	_add_button("BACK", _show_home)


func _make_card(color: Color = PANEL) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _panel_style(color,12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel",style)
	return panel


func _add_metric(parent: Control, caption: String, value: String, value_color: Color) -> void:
	var card := _make_card()
	parent.add_child(card)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",5)
	card.add_child(body)
	body.add_child(_label(caption,10,MUTED))
	body.add_child(_label(value,24,value_color))


func _add_button_to(parent: Node, caption: String, callback: Callable, highlighted: bool = false, height: int = 42) -> void:
	var button := Button.new()
	button.text = GameLocalization.translate_text(caption)
	button.custom_minimum_size = Vector2(0,height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",12)
	button.add_theme_color_override("font_color",BG if highlighted else TEXT)
	button.add_theme_color_override("font_hover_color",BG)
	button.add_theme_stylebox_override("normal",_panel_style(ACCENT if highlighted else PANEL_LIGHT,8))
	button.add_theme_stylebox_override("hover",_panel_style(ACCENT,8))
	button.add_theme_stylebox_override("pressed",_panel_style(Color("#75c99c"),8))
	button.pressed.connect(callback)
	parent.add_child(button)


func _add_field_label(caption: String) -> void:
	_content.add_child(_label(caption, 11, MUTED))


func _add_section(caption: String) -> void:
	var separator := HSeparator.new()
	_content.add_child(separator)
	_content.add_child(_label(caption, 12, ACCENT))


func _add_button(caption: String, callback: Callable, highlighted: bool = false) -> void:
	var button := Button.new()
	button.text = GameLocalization.translate_text(caption)
	button.custom_minimum_size = Vector2(0, 42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", BG if highlighted else TEXT)
	button.add_theme_color_override("font_hover_color", BG)
	button.add_theme_stylebox_override("normal", _panel_style(ACCENT if highlighted else PANEL_LIGHT, 8))
	button.add_theme_stylebox_override("hover", _panel_style(ACCENT, 8))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#75c99c"), 8))
	button.pressed.connect(callback)
	_content.add_child(button)


func _label(caption: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = GameLocalization.translate_text(caption)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
