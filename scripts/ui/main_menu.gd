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
var _active_profile: Dictionary = {}


func _ready() -> void:
	_build_interface()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		root_margin.add_theme_constant_override("margin_" + side, 30 if side in ["left","right"] else 18)
	add_child(root_margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation",18)
	root_margin.add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",16)
	root.add_child(header)
	var brand := _label("OPENCAREER",20,TEXT)
	header.add_child(brand)
	var version := _label("PLAYER CAREER SIMULATOR  •  PRE-ALPHA 0.3.0",11,MUTED)
	version.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	version.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(version)
	var online_status := _label("●  OFFLINE CAREER",11,ACCENT)
	header.add_child(online_status)

	var divider := HSeparator.new()
	root.add_child(divider)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation",18)
	scroll.add_child(_content)
	_show_home()


func _show_home() -> void:
	_clear_content()
	var intro := VBoxContainer.new()
	intro.add_theme_constant_override("separation",8)
	_content.add_child(intro)
	intro.add_child(_label("YOUR JOURNEY STARTS HERE",12,ACCENT))
	intro.add_child(_label("Build your football legacy.",34,TEXT))
	var subtitle := _label("Create a player. Earn your place. Make every season count.",16,MUTED)
	intro.add_child(subtitle)

	var feature_card := _make_card()
	_content.add_child(feature_card)
	var feature_body := VBoxContainer.new()
	feature_body.add_theme_constant_override("separation",10)
	feature_card.add_child(feature_body)
	feature_body.add_child(_label("THE ROAD TO THE TOP",12,ACCENT))
	feature_body.add_child(_label("Every great career begins with one opportunity.",23,TEXT))
	feature_body.add_child(_label(
		"Shape your player, develop your strengths, negotiate contracts and find the club where you belong. "
		+ "A cooperative career for 2–4 players is planned for a future update.",
		14,MUTED
	))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",12)
	feature_body.add_child(actions)
	_add_button_to(actions,"START NEW CAREER",_show_career_form,true)
	_add_button_to(actions,"CONTINUE CAREER",_show_profiles)

	var info_grid := GridContainer.new()
	info_grid.columns = 1 if get_viewport_rect().size.x < 820 else 3
	info_grid.add_theme_constant_override("h_separation",12)
	info_grid.add_theme_constant_override("v_separation",12)
	_content.add_child(info_grid)
	for item in [
		["01","CREATE","Build your player and choose a position."],
		["02","DEVELOP","Train attributes and manage your condition."],
		["03","PROGRESS","Move through seasons, contracts and clubs."]
	]:
		var card := _make_card()
		info_grid.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation",7)
		card.add_child(body)
		body.add_child(_label(item[0],12,ACCENT))
		body.add_child(_label(item[1],15,TEXT))
		body.add_child(_label(item[2],12,MUTED))
	var footer := _label("OPEN SOURCE  •  BUILT WITH GODOT  •  YOUR CAREER, YOUR CLUB, YOUR LEGACY",10,MUTED)
	_content.add_child(footer)

func _show_home() -> void:
	_clear_content()
	_content.add_child(_label("MAIN MENU", 13, ACCENT))
	_content.add_child(_label("Start your story", 27, TEXT))
	_content.add_child(_label("Create a player or continue a saved career.", 14, MUTED))
	_add_button("NEW CAREER", _show_career_form, true)
	_add_button("LOAD CAREER", _show_profiles)
	_add_button("COOPERATIVE CAREER", _show_coop_info)
	_add_button("ABOUT THE PROJECT", _show_about)
	_content.add_child(_label("Career prototype • Local saves", 12, MUTED))


func _show_career_form() -> void:
	_clear_content()
	_content.add_child(_label("NEW CAREER", 13, ACCENT))
	_content.add_child(_label("Create your footballer", 25, TEXT))
	_add_field_label("PLAYER NAME")
	_name_input = LineEdit.new()
	_name_input.placeholder_text = "Enter player name"
	_name_input.max_length = 32
	_content.add_child(_name_input)

	_add_field_label("NATIONALITY")
	_nationality_input = LineEdit.new()
	_nationality_input.placeholder_text = "e.g. Germany"
	_nationality_input.max_length = 40
	_content.add_child(_nationality_input)

	_add_field_label("POSITION")
	_position_select = OptionButton.new()
	for position in ["ST", "LW", "RW", "CAM", "CM", "CDM", "LB", "CB", "RB", "GK"]:
		_position_select.add_item(position)
	_content.add_child(_position_select)

	_add_field_label("STARTING CLUB")
	_club_select = OptionButton.new()
	for club in ClubCatalog.all():
		_club_select.add_item("%s  —  %s" % [club["name"], club["league"]])
		_club_select.set_item_metadata(_club_select.item_count - 1, club["id"])
	_content.add_child(_club_select)
	_content.add_child(_label("You will sign an initial two-year contract.", 12, MUTED))

	_add_button("CREATE CAREER", _create_player, true)
	_add_button("BACK", _show_home)
	_status = _label("", 12, Color("#ffb3a7"))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_status)


func _create_player() -> void:
	var club_id := str(_club_select.get_item_metadata(_club_select.selected))
	var result := ProfileStore.create_profile(
		_name_input.text,
		_position_select.get_item_text(_position_select.selected),
		_nationality_input.text,
		club_id
	)
	if not result.get("ok", false):
		_status.text = str(result.get("error", "Could not create career."))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _show_profiles() -> void:
	_clear_content()
	_content.add_child(_label("LOAD CAREER", 13, ACCENT))
	_content.add_child(_label("Saved careers", 25, TEXT))
	var profiles := ProfileStore.list_profiles()
	if profiles.is_empty():
		_content.add_child(_label("No career profiles found yet.", 14, MUTED))
	else:
		for profile in profiles:
			var player: Dictionary = profile.get("player", {})
			var profile_id := str(profile.get("profile_id", ""))
			var button := Button.new()
			button.text = "%s  •  %s  •  OVR %s" % [
				str(player.get("name", "Unknown")),
				str(player.get("club_name", "No club")),
				str(player.get("overall_rating", "?"))
			]
			button.custom_minimum_size = Vector2(0, 46)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_load_profile.bind(profile_id))
			_content.add_child(button)
	_add_button("BACK", _show_home)


func _load_profile(profile_id: String) -> void:
	var result := ProfileStore.load_profile(profile_id)
	if not result.get("ok", false):
		_show_profiles()
		_content.add_child(_label(str(result.get("error", "Could not load career.")), 12, Color("#ffb3a7")))
		return
	_active_profile = result["profile"]
	_show_dashboard()


func _show_dashboard() -> void:
	_clear_content()
	if _active_profile.is_empty():
		_show_home()
		return
	var player: Dictionary = _active_profile.get("player",{})
	var career: Dictionary = _active_profile.get("career",{})
	var contract: Dictionary = career.get("contract",{})
	var attributes: Dictionary = player.get("attributes",{})
	var club_name := str(player.get("club_name","Free agent"))

	var heading := HBoxContainer.new()
	_content.add_child(heading)
	var heading_left := VBoxContainer.new()
	heading_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(heading_left)
	heading_left.add_child(_label("PLAYER DASHBOARD  /  SEASON %02d" % int(career.get("season",1)),11,ACCENT))
	heading_left.add_child(_label("Welcome back, %s" % str(player.get("name","Player")),28,TEXT))
	_add_button_to(heading,"MAIN MENU",_show_home)

	var hero := _make_card(Color("#173542"))
	_content.add_child(hero)
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation",22)
	hero.add_child(hero_row)
	var player_identity := VBoxContainer.new()
	player_identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_identity.add_theme_constant_override("separation",6)
	hero_row.add_child(player_identity)
	player_identity.add_child(_label("CURRENT CLUB  •  %s" % str(player.get("position","CM")),11,ACCENT))
	player_identity.add_child(_label(club_name,25,TEXT))
	player_identity.add_child(_label("%s  /  Age %s  /  %s" % [
		str(player.get("nationality","Nationality not set")),
		str(player.get("age",18)),
		str(career.get("squad_role","Prospect"))
	],13,MUTED))
	var rating_column := VBoxContainer.new()
	rating_column.custom_minimum_size.x = 150
	rating_column.alignment = BoxContainer.ALIGNMENT_CENTER
	rating_column.add_child(_label("OVERALL",11,MUTED))
	rating_column.add_child(_label("%02d" % int(player.get("overall_rating",1)),42,ACCENT))
	hero_row.add_child(rating_column)

	var metrics := GridContainer.new()
	metrics.columns = 2 if get_viewport_rect().size.x < 1050 else 4
	metrics.add_theme_constant_override("h_separation",12)
	metrics.add_theme_constant_override("v_separation",12)
	_content.add_child(metrics)
	_add_metric(metrics,"FITNESS","%d%%" % int(player.get("fitness",90)),ACCENT)
	_add_metric(metrics,"MORALE","%d%%" % int(player.get("morale",65)),TEXT)
	_add_metric(metrics,"FORM","%d%%" % int(player.get("form",50)),TEXT)
	_add_metric(metrics,"TRAINING POINTS","%d" % int(career.get("training_points",0)),ACCENT)

	var match_history: Array = career.get("match_history",[])
	var match_card := _make_card(Color("#142d38"))
	_content.add_child(match_card)
	var match_body := VBoxContainer.new()
	match_body.add_theme_constant_override("separation",8)
	match_card.add_child(match_body)
	match_body.add_child(_label("MATCH CENTRE",11,ACCENT))
	if match_history.is_empty():
		match_body.add_child(_label("Your first match is waiting.",19,TEXT))
		match_body.add_child(_label("Advance the career week to play your first league fixture.",13,MUTED))
	else:
		var latest: Dictionary = match_history.back()
		var venue := "HOME" if bool(latest.get("home",false)) else "AWAY"
		match_body.add_child(_label("LATEST RESULT  •  %s  •  WEEK %02d" % [venue,int(latest.get("week",1))],10,MUTED))
		match_body.add_child(_label("%s  %d — %d  %s" % [
			club_name,
			int(latest.get("team_goals",0)),
			int(latest.get("opponent_goals",0)),
			str(latest.get("opponent_name","Opponent"))
		],19,TEXT))
		var outcome_color := ACCENT if str(latest.get("outcome","Draw")) == "Win" else (Color("#ffb3a7") if str(latest.get("outcome","")) == "Loss" else MUTED)
		match_body.add_child(_label("%s  •  %s" % [
			str(latest.get("outcome","Draw")).to_upper(),
			("Played" if bool(latest.get("appeared",false)) else "Unused substitute")
		],12,outcome_color))
		if bool(latest.get("appeared",false)):
			match_body.add_child(_label("Your rating  %.1f  •  Goals %d  •  Assists %d" % [
				float(latest.get("player_rating",0.0)),
				int(latest.get("player_goals",0)),
				int(latest.get("player_assists",0))
			],13,TEXT))
		if match_history.size() > 1:
			match_body.add_child(_label("Recent form",10,MUTED))
			var recent_line := ""
			for match_index in range(maxi(0,match_history.size()-5),match_history.size()):
				var history_item: Dictionary = match_history[match_index]
				var result_letter := "W" if str(history_item.get("outcome","")) == "Win" else ("L" if str(history_item.get("outcome","")) == "Loss" else "D")
				recent_line += result_letter + ("  " if match_index < match_history.size()-1 else "")
			match_body.add_child(_label(recent_line,14,ACCENT))

	var section_header := HBoxContainer.new()
	_content.add_child(section_header)
	var attr_title := _label("PLAYER ATTRIBUTES",15,TEXT)
	attr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	section_header.add_child(attr_title)
	section_header.add_child(_label("TRAIN TO IMPROVE  •  MAX 99",10,MUTED))

	var attributes_grid := GridContainer.new()
	attributes_grid.columns = 1 if get_viewport_rect().size.x < 760 else 2
	attributes_grid.add_theme_constant_override("h_separation",12)
	attributes_grid.add_theme_constant_override("v_separation",10)
	_content.add_child(attributes_grid)
	for attribute in CareerRules.ATTRIBUTE_KEYS:
		var value := int(attributes.get(attribute,1))
		var card := _make_card()
		attributes_grid.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation",6)
		card.add_child(body)
		var top := HBoxContainer.new()
		body.add_child(top)
		var attr_label := _label(attribute.capitalize(),13,TEXT)
		attr_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(attr_label)
		top.add_child(_label("%02d / 99" % value,12,ACCENT))
		var bar := ProgressBar.new()
		bar.min_value = 1
		bar.max_value = 99
		bar.value = value
		bar.show_percentage = false
		bar.custom_minimum_size.y = 8
		body.add_child(bar)
		if int(career.get("training_points",0)) > 0 and value < 99:
			var gain := CareerRules.expected_training_gain(int(player.get("age",18)),value)
			_add_button_to(body,"TRAIN  +%d" % gain,_train_attribute.bind(attribute),false,34)

	var lower_grid := GridContainer.new()
	lower_grid.columns = 1 if get_viewport_rect().size.x < 760 else 2
	lower_grid.add_theme_constant_override("h_separation",12)
	lower_grid.add_theme_constant_override("v_separation",12)
	_content.add_child(lower_grid)
	var contract_card := _make_card()
	lower_grid.add_child(contract_card)
	var contract_body := VBoxContainer.new()
	contract_body.add_theme_constant_override("separation",8)
	contract_card.add_child(contract_body)
	contract_body.add_child(_label("CONTRACT",11,ACCENT))
	contract_body.add_child(_label("%s  •  %s years left" % [
		str(contract.get("status","Unknown")),str(contract.get("years_remaining",0))
	],16,TEXT))
	contract_body.add_child(_label("Weekly wage  %s credits" % str(contract.get("weekly_wage",0)),13,MUTED))
	var progress_card := _make_card()
	lower_grid.add_child(progress_card)
	var progress_body := VBoxContainer.new()
	progress_body.add_theme_constant_override("separation",8)
	progress_card.add_child(progress_body)
	progress_body.add_child(_label("SEASON PROGRESS",11,ACCENT))
	progress_body.add_child(_label("WEEK %02d  /  38" % int(career.get("week",1)),19,TEXT))
	var week_bar := ProgressBar.new()
	week_bar.min_value = 0
	week_bar.max_value = 38
	week_bar.value = int(career.get("week",1))
	week_bar.show_percentage = false
	week_bar.custom_minimum_size.y = 8
	progress_body.add_child(week_bar)
	progress_body.add_child(_label("Appearances %d   •   Goals %d   •   Assists %d" % [
		int(career.get("appearances",0)),int(career.get("goals",0)),int(career.get("assists",0))
	],12,MUTED))

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation",10)
	_content.add_child(action_row)
	_add_button_to(action_row,"CAREER MANAGEMENT",_show_career_management,true)
	_add_button_to(action_row,"ADVANCE WEEK",_advance_week)
	_add_button_to(action_row,"SAVE CAREER",_save_current_profile)

	var injury := str(player.get("injury",""))
	if not injury.is_empty():
		_content.add_child(_label("INJURY ALERT  •  %s — %d weeks remaining" % [
			injury,int(player.get("injury_weeks",0))
		],12,Color("#ffb3a7")))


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


func _show_career_management() -> void:
	_clear_content()
	var player: Dictionary = _active_profile.get("player", {})
	var career: Dictionary = _active_profile.get("career", {})
	var contract: Dictionary = career.get("contract", {})
	var club_id := str(player.get("club_id", ""))
	_content.add_child(_label("CAREER MANAGEMENT", 13, ACCENT))
	_content.add_child(_label("Season %s • Week %s / 38" % [
		str(career.get("season", 1)), str(career.get("week", 1))
	], 21, TEXT))

	_add_section("TRAINING PLAN")
	var plan_select := OptionButton.new()
	for plan_id in CareerRules.training_plan_ids():
		var plan_data := CareerRules.plan(plan_id)
		plan_select.add_item(str(plan_data.get("name", plan_id)))
		plan_select.set_item_metadata(plan_select.item_count - 1, plan_id)
	var selected_plan := str(career.get("training_plan", "balanced"))
	for i in range(plan_select.item_count):
		if str(plan_select.get_item_metadata(i)) == selected_plan:
			plan_select.select(i)
	_content.add_child(plan_select)
	_add_button("SAVE TRAINING PLAN", func():
		var result := CareerService.set_training_plan(_active_profile, str(plan_select.get_item_metadata(plan_select.selected)))
		if result.get("ok", false):
			_active_profile = result["profile"]
		_show_career_management()
	)

	_add_section("PLAYER CONDITION")
	_content.add_child(_label("Fitness: %s / 100" % str(player.get("fitness", 90)), 13, TEXT))
	_content.add_child(_label("Morale: %s / 100" % str(player.get("morale", 65)), 13, TEXT))
	_content.add_child(_label("Form: %s / 100" % str(player.get("form", 50)), 13, TEXT))
	var injury_text := "No active injury"
	if str(player.get("injury", "")) != "":
		injury_text = "%s • %s weeks remaining" % [str(player["injury"]), str(player.get("injury_weeks", 0))]
	_content.add_child(_label("Injury: %s" % injury_text, 13, MUTED))

	_add_section("CLUB SQUAD")
	var squad := ClubCatalog.get_squad(club_id)
	if squad.is_empty():
		_content.add_child(_label("Squad data unavailable.", 12, MUTED))
	else:
		for member in squad:
			_content.add_child(_label("%s • %s • OVR %s • %s" % [
				str(member.get("name", "Player")),
				str(member.get("position", "")),
				str(member.get("overall", "?")),
				str(member.get("role", "Squad"))
			], 12, TEXT))
	_content.add_child(_label("Your role: %s" % str(career.get("squad_role", "Prospect")), 13, ACCENT))

	_add_section("CONTRACT")
	_content.add_child(_label("%s • %s years remaining" % [
		str(contract.get("status", "Unknown")), str(contract.get("years_remaining", 0))
	], 13, TEXT))
	_content.add_child(_label("Current weekly wage: %s credits" % str(contract.get("weekly_wage", 0)), 12, MUTED))
	var years_input := SpinBox.new()
	years_input.min_value = 1
	years_input.max_value = 5
	years_input.step = 1
	years_input.value = 2
	_content.add_child(_label("Proposed contract length (years)", 12, MUTED))
	_content.add_child(years_input)
	var wage_input := SpinBox.new()
	wage_input.min_value = 1
	wage_input.max_value = 1000000
	wage_input.step = 10
	wage_input.value = maxi(int(contract.get("weekly_wage",0)), int(player.get("overall_rating",1)) * 8)
	_content.add_child(_label("Proposed weekly wage (credits)", 12, MUTED))
	_content.add_child(wage_input)
	_add_button("SUBMIT CONTRACT OFFER", func():
		_renew_contract(int(years_input.value), int(wage_input.value))
	)

	_add_section("TRANSFER OFFERS")
	for club in ClubCatalog.all():
		if str(club["id"]) != club_id:
			_add_button("VIEW OFFER: %s" % str(club["name"]).to_upper(), _confirm_transfer.bind(str(club["id"])))

	_add_button("BACK TO CAREER", _show_dashboard)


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
	dialog.title = "Transfer offer"
	dialog.dialog_text = "Offer from %s\nSquad role: %s\nContract: %s years\nWeekly wage: %s credits\n\nAccept this transfer?" % [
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
	button.text = caption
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
	button.text = caption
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
	label.text = caption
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
