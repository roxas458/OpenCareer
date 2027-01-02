extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/gameplay/footballer_controller.gd")
const BALL_SCRIPT = preload("res://scripts/gameplay/football_ball.gd")
const OPPONENT_SCRIPT = preload("res://scripts/gameplay/opponent_ai.gd")
const GOALKEEPER_SCRIPT = preload("res://scripts/gameplay/goalkeeper_ai.gd")
const TACTICS = preload("res://scripts/gameplay/team_tactics.gd")
const MatchRules = preload("res://scripts/gameplay/match_rules.gd")
const CLUB_CATALOG = preload("res://scripts/app/club_catalog.gd")

const FIELD_WIDTH := 76.0
const FIELD_LENGTH := 112.0
const TEAM_PLAYER_COUNT := 11
const MATCH_DURATION := 240.0

var _player: CharacterBody3D
var _home_ai: Array[CharacterBody3D] = []
var _away_ai: Array[CharacterBody3D] = []
var _reset_pending := false
var _formation_index := 0
var _formation_name := "4-4-2"
var _player_keeper: CharacterBody3D
var _opponent_keeper: CharacterBody3D
var _ball: RigidBody3D
var _camera_rig: Node3D
var _camera: Camera3D
var _camera_mode := 0
var _camera_mode_label: Label
var _home_club_id := "zenit"
var _away_club_id := "krasnodar"
var _home_team_short := "HOME"
var _away_team_short := "AWAY"
var _hud_score: Label
var _hud_clock: Label
var _hud_stamina: ProgressBar
var _hud_formation: Label
var _out_restart_cooldown := 0.0
var _hud_message: Label
var _hud_stats: Label
var _hud_fps: Label
var _fps_refresh := 0.0
var _home_team_color := Color("#d9e8ef")
var _away_team_color := Color("#e66b62")
var _career: Dictionary = {}
var _personal_goals := 0
var _personal_assists := 0
var _committed := false
var _player_score := 0
var _opponent_score := 0
var _elapsed := 0.0
var _match_finished := false
var _message_time := 0.0


func _ready() -> void:
	if get_tree().has_meta("live_career"):
		_career = get_tree().get_meta("live_career")
		get_tree().remove_meta("live_career")
	_setup_input()
	_build_pitch()
	_build_players()
	_build_stadium_details()
	_apply_career_attributes()
	_build_ball()
	_build_camera()
	_build_hud()
	_reset_positions()
	_show_message("KICK-OFF  •  W/A/S/D TO MOVE")


func _process(delta: float) -> void:
	if not _match_finished:
		_elapsed += delta
		if _elapsed >= MATCH_DURATION:
			_elapsed = MATCH_DURATION
			_finish_match()
	_update_hud()
	if _hud_fps != null:
		_fps_refresh += delta
		if _fps_refresh >= 0.25:
			_hud_fps.text = "FPS: %d" % Engine.get_frames_per_second()
			_fps_refresh = 0.0
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0 and not _match_finished:
			_hud_message.text = ""


func _physics_process(delta: float) -> void:
	if not _match_finished and not _reset_pending:
		_assign_press(_home_ai, true)
		_assign_press(_away_ai, false)
		_out_restart_cooldown = maxf(0.0,_out_restart_cooldown-delta)
		if _out_restart_cooldown <= 0.0 and (absf(_ball.global_position.x) > FIELD_WIDTH/2.0 or absf(_ball.global_position.z) > FIELD_LENGTH/2.0 or _ball.global_position.y < -2.0):
			_handle_ball_out()
	if _camera_rig != null and _player != null and _ball != null:
		var target := _player.global_position.lerp(_ball.global_position, 0.72)
		if _camera_mode == 0:
			# Live-TV sideline view: the complete 112 m pitch stays in frame while
			# the camera gently follows the ball's horizontal field position.
			var follow_z := clampf(target.z * 0.15, -7.0, 7.0)
			_camera_rig.global_position = _camera_rig.global_position.lerp(Vector3(0.0, 0.0, follow_z), 1.0 - exp(-1.7 * delta))
			_camera.size = lerpf(_camera.size, _broadcast_camera_size() + minf(absf(target.x) * 0.025, 2.0), 1.0 - exp(-1.2 * delta))
		else:
			_camera_rig.global_position = _camera_rig.global_position.lerp(Vector3(target.x, 0.0, target.z), 1.0 - exp(-5.0 * delta))
	if Input.is_action_just_pressed("restart_match") and _match_finished:
		_restart_match()
	if not _match_finished:
		if Input.is_action_just_pressed("camera_cycle"):
			_set_camera_mode((_camera_mode + 1) % 4)
		if Input.is_action_just_pressed("formation_442"):
			_set_formation(0)
		elif Input.is_action_just_pressed("formation_433"):
			_set_formation(1)
		elif Input.is_action_just_pressed("formation_4231"):
			_set_formation(2)


func _setup_input() -> void:
	_add_key_action("move_forward",KEY_W)
	_add_key_action("move_back",KEY_S)
	_add_key_action("move_left",KEY_A)
	_add_key_action("move_right",KEY_D)
	_add_key_action("sprint",KEY_SHIFT)
	_add_key_action("shoot",KEY_SPACE)
	_add_key_action("pass",KEY_E)
	_add_key_action("through_pass",KEY_V)
	_add_key_action("cross_ball",KEY_C)
	_add_key_action("first_touch",KEY_Q)
	_add_key_action("restart_match",KEY_R)
	_add_key_action("formation_442",KEY_1)
	_add_key_action("formation_433",KEY_2)
	_add_key_action("formation_4231",KEY_3)
	_add_key_action("tackle",KEY_F)
	_add_key_action("camera_cycle",KEY_TAB)


func _add_key_action(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	if not InputMap.action_get_events(action).is_empty():
		return
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action,event)


func _build_pitch() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#a9c5d5")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b7c8d0")
	env.ambient_light_energy = 0.65
	environment.environment = env
	add_child(environment)

	var shadow_quality := int(GameSettings.get_setting("shadow_quality", 1))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0,-28.0,0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = shadow_quality > 0
	if shadow_quality == 1:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 65.0
	elif shadow_quality >= 2:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_max_distance = 100.0
	add_child(sun)

	_add_box("Pitch",Vector3(0.0,-0.5,0.0),Vector3(FIELD_WIDTH,1.0,FIELD_LENGTH),Color("#397d55"),true)
	_add_box("LeftBoundary",Vector3(-FIELD_WIDTH/2.0,0.3,0.0),Vector3(0.5,1.0,FIELD_LENGTH),Color("#244c38"),true)
	_add_box("RightBoundary",Vector3(FIELD_WIDTH/2.0,0.3,0.0),Vector3(0.5,1.0,FIELD_LENGTH),Color("#244c38"),true)
	var boundary_half_width := FIELD_WIDTH * 0.5 - 15.15
	for side_x in [-boundary_half_width, boundary_half_width]:
		_add_box("FarBoundary",Vector3(side_x,0.3,-FIELD_LENGTH/2.0),Vector3(30.3,1.0,0.5),Color("#244c38"),true)
		_add_box("NearBoundary",Vector3(side_x,0.3,FIELD_LENGTH/2.0),Vector3(30.3,1.0,0.5),Color("#244c38"),true)

	_add_line(Vector3(0.0,0.015,0.0),Vector3(FIELD_WIDTH,0.025,0.08),Color("#e7f0e9"))
	var penalty_half_width := FIELD_WIDTH * 0.2963
	var goal_area_half_width := FIELD_WIDTH * 0.1346
	_add_line(Vector3(0.0,0.015,-FIELD_LENGTH/2.0+16.5),Vector3(penalty_half_width*2.0,0.025,0.07),Color("#e7f0e9"))
	_add_line(Vector3(0.0,0.015,FIELD_LENGTH/2.0-16.5),Vector3(penalty_half_width*2.0,0.025,0.07),Color("#e7f0e9"))
	var pitch_detail := int(GameSettings.get_setting("pitch_detail", 2))
	var stripe_count := 8 if pitch_detail <= 0 else (14 if pitch_detail == 1 else 20)
	var stripe_width := (FIELD_LENGTH - 6.0) / float(stripe_count)
	for stripe in range(stripe_count):
		var stripe_z := -(FIELD_LENGTH - 6.0) * 0.5 + (float(stripe) + 0.5) * stripe_width
		_add_box("GrassStripe",Vector3(0.0,0.004,stripe_z),Vector3(FIELD_WIDTH-0.6,0.008,stripe_width-0.05),Color("#43875b") if stripe%2 == 0 else Color("#397d55"),false)
	_add_circle(Vector3(0.0,0.025,0.0),9.15,Color("#e7f0e9"))
	for end_sign in [-1.0,1.0]:
		for edge_x in [-penalty_half_width,penalty_half_width]:
			_add_line(Vector3(edge_x,0.025,end_sign*(FIELD_LENGTH/2.0-8.25)),Vector3(0.07,0.025,16.5),Color("#e7f0e9"))
		for edge_x in [-goal_area_half_width,goal_area_half_width]:
			_add_line(Vector3(edge_x,0.025,end_sign*(FIELD_LENGTH/2.0-2.75)),Vector3(0.07,0.025,5.5),Color("#e7f0e9"))
		_add_line(Vector3(0.0,0.025,end_sign*(FIELD_LENGTH/2.0-5.5)),Vector3(goal_area_half_width*2.0,0.025,0.07),Color("#e7f0e9"))
	_add_goal(-FIELD_LENGTH/2.0+0.6)
	_add_goal(FIELD_LENGTH/2.0-0.6)
	_add_goal_sensor(-FIELD_LENGTH/2.0+0.5,true)
	_add_goal_sensor(FIELD_LENGTH/2.0-0.5,false)
	_add_box("WestStand",Vector3(-FIELD_WIDTH/2.0-3.0,2.0,0.0),Vector3(5.0,4.0,FIELD_LENGTH),Color("#344955"),false)
	_add_box("EastStand",Vector3(FIELD_WIDTH/2.0+3.0,2.0,0.0),Vector3(5.0,4.0,FIELD_LENGTH),Color("#344955"),false)
	_add_box("NorthStand",Vector3(0.0,2.0,-FIELD_LENGTH/2.0-3.0),Vector3(FIELD_WIDTH,4.0,5.0),Color("#344955"),false)
	_add_box("SouthStand",Vector3(0.0,2.0,FIELD_LENGTH/2.0+3.0),Vector3(FIELD_WIDTH,4.0,5.0),Color("#344955"),false)
	for tower_x in [-FIELD_WIDTH/2.0-6.0,FIELD_WIDTH/2.0+6.0]:
		for tower_z in [-FIELD_LENGTH/2.0-5.0,FIELD_LENGTH/2.0+5.0]:
			_add_box("FloodlightTower",Vector3(tower_x,10.0,tower_z),Vector3(0.45,20.0,0.45),Color("#71828a"),false)
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(tower_x,20.0,tower_z)
			lamp.light_energy = 1.4 if shadow_quality > 0 else 0.9
			lamp.omni_range = 38.0
			lamp.shadow_enabled = false
			add_child(lamp)


func _build_stadium_details() -> void:
	var detail := int(GameSettings.get_setting("pitch_detail", 2))
	var seat_rows := 2 if detail <= 0 else (4 if detail == 1 else 6)
	var seat_colors := [Color("#315765"), Color("#3d6670"), Color("#274a58"), Color("#456b72")]
	for row in range(seat_rows):
		var y := 4.25 + float(row) * 0.62
		var inset := float(row) * 0.52
		for side in [-1.0, 1.0]:
			_add_box("SideStandTier", Vector3(side * (FIELD_WIDTH / 2.0 + 1.5 + inset), y, 0.0),
				Vector3(1.15, 0.42, FIELD_LENGTH - 6.0), seat_colors[row % seat_colors.size()], false)
			_add_box("EndStandTier", Vector3(0.0, y, side * (FIELD_LENGTH / 2.0 + 1.5 + inset)),
				Vector3(FIELD_WIDTH - 4.0, 0.42, 1.15), seat_colors[(row + 1) % seat_colors.size()], false)
	_add_box("WestRoof", Vector3(-FIELD_WIDTH / 2.0 - 6.1, 11.6, 0.0), Vector3(9.0, 0.75, FIELD_LENGTH + 12.0), Color("#263b48"), false)
	_add_box("EastRoof", Vector3(FIELD_WIDTH / 2.0 + 6.1, 11.6, 0.0), Vector3(9.0, 0.75, FIELD_LENGTH + 12.0), Color("#263b48"), false)
	_add_box("NorthRoof", Vector3(0.0, 11.6, -FIELD_LENGTH / 2.0 - 6.1), Vector3(FIELD_WIDTH + 12.0, 0.75, 9.0), Color("#263b48"), false)
	_add_box("SouthRoof", Vector3(0.0, 11.6, FIELD_LENGTH / 2.0 + 6.1), Vector3(FIELD_WIDTH + 12.0, 0.75, 9.0), Color("#263b48"), false)
	for side in [-1.0, 1.0]:
		for z in [-FIELD_LENGTH*0.42, -FIELD_LENGTH*0.21, 0.0, FIELD_LENGTH*0.21, FIELD_LENGTH*0.42]:
			_add_box("RoofSupport", Vector3(side * (FIELD_WIDTH/2.0 + 6.2), 7.0, z), Vector3(0.5, 7.0, 0.5), Color("#71828a"), false)
		_add_box("LEDAdvertisingBoard", Vector3(side * (FIELD_WIDTH/2.0 + 0.7), 0.72, 0.0), Vector3(0.28, 0.9, FIELD_LENGTH - 8.0), Color("#1b8f82"), false)
	for end in [-1.0, 1.0]:
		_add_box("EndAdvertisingBoard", Vector3(0.0, 0.72, end * (FIELD_LENGTH/2.0 + 0.7)), Vector3(FIELD_WIDTH - 8.0, 0.9, 0.28), Color("#1b8f82"), false)
	for flag_x in [-FIELD_WIDTH/2.0+0.8, FIELD_WIDTH/2.0-0.8]:
		for flag_z in [-FIELD_LENGTH/2.0+0.8, FIELD_LENGTH/2.0-0.8]:
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.025
			pole_mesh.bottom_radius = 0.035
			pole_mesh.height = 1.5
			pole.mesh = pole_mesh
			pole.position = Vector3(flag_x, 0.75, flag_z)
			pole.material_override = _make_material(Color("#e8ece8"))
			add_child(pole)
			_add_box("CornerFlag", Vector3(flag_x + 0.22, 1.25, flag_z), Vector3(0.42, 0.28, 0.06), Color("#e25c4c"), false)
	for side in [-1.0, 1.0]:
		var technical_x: float = side * (FIELD_WIDTH/2.0 + 2.3)
		_add_box("DugoutFloor", Vector3(technical_x, 0.35, 0.0), Vector3(3.0, 0.3, 12.0), Color("#253b45"), false)
		_add_box("DugoutRoof", Vector3(technical_x, 2.2, 0.0), Vector3(3.4, 0.25, 12.4), Color("#182b35"), false)
		for seat in range(5):
			_add_box("DugoutSeat", Vector3(technical_x, 1.0, -4.5 + float(seat) * 2.25), Vector3(2.2, 0.7, 1.5), Color("#315765"), false)
	_add_staff_figure(Vector3(-FIELD_WIDTH/2.0-1.6, 0.0, 7.5), Color("#172a38"), CLUB_CATALOG.get_manager(_home_club_id))
	_add_staff_figure(Vector3(FIELD_WIDTH/2.0+1.6, 0.0, -7.5), Color("#252934"), CLUB_CATALOG.get_manager(_away_club_id))
	var scoreboard_z := -FIELD_LENGTH/2.0 - 8.0
	_add_box("ScoreboardFrame", Vector3(0.0, 15.0, scoreboard_z), Vector3(16.0, 5.2, 1.0), Color("#142a36"), false)
	_add_box("ScoreboardScreen", Vector3(0.0, 15.0, scoreboard_z + 0.58), Vector3(14.2, 3.5, 0.12), Color("#193e48"), false)


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	return material


func _add_staff_figure(at: Vector3, suit_color: Color, role: String) -> void:
	var staff := Node3D.new()
	staff.position = at
	add_child(staff)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.22
	body_mesh.height = 0.92
	body.mesh = body_mesh
	body.position.y = 0.92
	body.material_override = _make_material(suit_color)
	staff.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.16
	head.mesh = head_mesh
	head.position.y = 1.52
	head.material_override = _make_material(Color("#d8ad8b"))
	staff.add_child(head)
	var tag := Label3D.new()
	tag.text = role
	tag.position = Vector3(0.0, 2.0, 0.0)
	tag.font_size = 18
	tag.pixel_size = 0.008
	tag.modulate = Color("#ffffff")
	tag.outline_size = 5
	tag.outline_modulate = Color("#101820")
	staff.add_child(tag)


func _build_players() -> void:
	_player = CharacterBody3D.new()
	_player.name = "PlayerFootballer"
	_player.set_script(PLAYER_SCRIPT)
	var player_data: Dictionary = _career.get("player", {})
	_home_club_id = str(player_data.get("club_id", "zenit"))
	var club_data: Dictionary = CLUB_CATALOG.get_by_id(_home_club_id)
	var clubs: Array[Dictionary] = CLUB_CATALOG.all()
	var current_index := 0
	for index in range(clubs.size()):
		if str(clubs[index].get("id", "")) == _home_club_id:
			current_index = index
			break
	var career_week := int(_career.get("career", {}).get("week", 1))
	_away_club_id = str(clubs[(current_index + career_week) % clubs.size()].get("id", "krasnodar"))
	var away_club_data: Dictionary = CLUB_CATALOG.get_by_id(_away_club_id)
	_home_team_short = str(club_data.get("short", "HOME"))
	_away_team_short = str(away_club_data.get("short", "AWAY"))
	if not club_data.is_empty():
		_home_team_color = Color(str(club_data.get("primary_color", "#d9e8ef")))
	if not away_club_data.is_empty():
		_away_team_color = Color(str(away_club_data.get("primary_color", "#e66b62")))
	if _home_team_color.is_equal_approx(_away_team_color):
		_away_team_color = Color(str(away_club_data.get("secondary_color", "#e66b62")))

	var player_is_goalkeeper := str(player_data.get("position", "ST")) == "GK"
	_player.set("team_color", Color("#f2c230") if player_is_goalkeeper else _home_team_color)
	_player.set("goalkeeper_mode", player_is_goalkeeper)
	_player.set("team_id", "home")
	_player.set("shirt_number", int(player_data.get("shirt_number", 10)))
	_player.set("player_name", str(player_data.get("name", "PLAYER")))
	_player.set("height_cm", int(player_data.get("height_cm", 180)))
	_player.set("weight_kg", int(player_data.get("weight_kg", 75)))
	_player.add_to_group("match_players")
	_player.add_to_group("match_home_team")
	add_child(_player)

	# Spawn both goalkeepers before the outfield formation so every roster and
	# opponent reference is built from a complete team.
	_opponent_keeper = CharacterBody3D.new()
	_opponent_keeper.name = "AwayGoalkeeper"
	_opponent_keeper.set_script(GOALKEEPER_SCRIPT)
	_opponent_keeper.position = Vector3(0.0, 0.0, -FIELD_LENGTH / 2.0 + 2.0)
	_opponent_keeper.set("defended_goal_z", -FIELD_LENGTH / 2.0 + 1.0)
	_opponent_keeper.set("clear_direction", Vector3(0.0, 0.0, 1.0))
	_opponent_keeper.set("team_color", _away_team_color.lightened(0.18))
	_opponent_keeper.set("team_id", "away")
	_opponent_keeper.set("shirt_number", 1)
	_opponent_keeper.set("player_name", "GOALKEEPER")
	_opponent_keeper.add_to_group("match_players")
	_opponent_keeper.add_to_group("match_away_team")
	_opponent_keeper.add_to_group("match_goalkeepers")
	add_child(_opponent_keeper)

	if not player_is_goalkeeper:
		_player_keeper = CharacterBody3D.new()
		_player_keeper.name = "HomeGoalkeeper"
		_player_keeper.set_script(GOALKEEPER_SCRIPT)
		_player_keeper.position = Vector3(0.0, 0.0, FIELD_LENGTH / 2.0 - 2.0)
		_player_keeper.set("defended_goal_z", FIELD_LENGTH / 2.0 - 1.0)
		_player_keeper.set("clear_direction", Vector3(0.0, 0.0, -1.0))
		_player_keeper.set("team_color", Color("#f2c230"))
		_player_keeper.set("team_id", "home")
		_player_keeper.set("shirt_number", 1)
		_player_keeper.set("player_name", "KEEPER")
		_player_keeper.add_to_group("match_players")
		_player_keeper.add_to_group("match_home_team")
		_player_keeper.add_to_group("match_goalkeepers")
		add_child(_player_keeper)

	_set_formation(0)
	_sync_team_links()
	_validate_lineups()


func _home_roster() -> Array[CharacterBody3D]:
	var roster: Array[CharacterBody3D] = [_player]
	roster.append_array(_home_ai)
	if _player_keeper != null:
		roster.append(_player_keeper)
	return roster


func _away_roster() -> Array[CharacterBody3D]:
	var roster: Array[CharacterBody3D] = []
	roster.append_array(_away_ai)
	roster.append(_opponent_keeper)
	return roster


func _sync_team_links() -> void:
	var home_outfield: Array[CharacterBody3D] = [_player]
	home_outfield.append_array(_home_ai)
	var away_outfield: Array[CharacterBody3D] = _away_ai.duplicate()
	var all_home := _home_roster()
	var all_away := _away_roster()
	for agent in _home_ai:
		agent.set("teammates", home_outfield)
		agent.set("opponents", all_away)
		agent.set("ball", _ball)
	for agent in _away_ai:
		agent.set("teammates", away_outfield)
		agent.set("opponents", all_home)
		agent.set("ball", _ball)
	_player.set("teammates", _home_ai)
	_player.set("opponents", all_away)
	if _player_keeper != null:
		_player_keeper.set("ball", _ball)
	_opponent_keeper.set("ball", _ball)


func _validate_lineups() -> bool:
	var home_count := _home_roster().size()
	var away_count := _away_roster().size()
	var home_group_count := get_tree().get_nodes_in_group("match_home_team").size()
	var away_group_count := get_tree().get_nodes_in_group("match_away_team").size()
	var valid := (
		home_count == TEAM_PLAYER_COUNT
		and away_count == TEAM_PLAYER_COUNT
		and home_group_count == TEAM_PLAYER_COUNT
		and away_group_count == TEAM_PLAYER_COUNT
	)
	if not valid:
		push_error("MATCH LINE-UP ERROR: home %d/%d (group %d), away %d/%d (group %d)." % [
			home_count, TEAM_PLAYER_COUNT, home_group_count,
			away_count, TEAM_PLAYER_COUNT, away_group_count
		])
	else:
		print("MATCH LINE-UP OK: HOME 11 / AWAY 11 — 22 players spawned.")
	return valid

func _apply_career_attributes() -> void:
	if _career.is_empty():
		return
	var attributes: Dictionary = _career.get("player",{}).get("attributes",{})
	_player.set("shooting",float(attributes.get("shooting",65)))
	_player.set("passing",float(attributes.get("passing",65)))
	_player.set("dribbling",float(attributes.get("dribbling",65)))
	_player.set("defending",float(attributes.get("defending",55)))
	_player.set("physical",float(attributes.get("physical",55)))
	_player.set("goalkeeping",float(attributes.get("goalkeeping",45)))
	_player.set("move_speed",5.2 + float(attributes.get("pace",65))*0.018)
	_player.set("sprint_speed",7.0 + float(attributes.get("pace",65))*0.022)


func _build_ball() -> void:
	_ball = RigidBody3D.new()
	_ball.name = "Football"
	_ball.set_script(BALL_SCRIPT)
	_ball.position = Vector3(0.0,0.24,5.0)
	add_child(_ball)
	_player.set("ball",_ball)
	for agent in _home_ai + _away_ai:
		agent.set("ball",_ball)
	if _player_keeper != null:
		_player_keeper.set("ball",_ball)
	_opponent_keeper.set("ball",_ball)


func _build_camera() -> void:
	_camera_rig = Node3D.new()
	_camera_rig.position = Vector3.ZERO
	add_child(_camera_rig)
	_camera = Camera3D.new()
	_camera.current = true
	_camera_rig.add_child(_camera)
	_set_camera_mode(0)


func _set_camera_mode(mode: int) -> void:
	_camera_mode = posmod(mode, 4)
	if _camera == null:
		return
	var offsets := [
		Vector3(-100.0, 62.0, 0.0),
		Vector3(-70.0, 38.0, 0.0),
		Vector3(0.0, 94.0, 0.0),
		Vector3(0.0, 10.0, 16.0)
	]
	var targets := [
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3.ZERO,
		Vector3(0.0, 1.2, -3.0)
	]
	var fovs := [48.0, 42.0, 68.0, 82.0]
	_camera.position = offsets[_camera_mode]
	if _camera_mode == 0:
		_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		_camera.size = _broadcast_camera_size()
	elif _camera_mode == 2:
		_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		_camera.size = 90.0
	else:
		_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		_camera.fov = fovs[_camera_mode]
	if _camera_mode == 2:
		_camera.look_at(_camera_rig.to_global(targets[_camera_mode]), Vector3(0.0, 0.0, -1.0))
	else:
		_camera.look_at(_camera_rig.to_global(targets[_camera_mode]), Vector3.UP)
	if _camera_mode_label != null:
		_camera_mode_label.text = [
			"LIVE TV  •  SIDELINE",
			"TELEPHOTO  •  FOLLOW ACTION",
			"TACTICAL  •  FULL PITCH",
			"PLAYER  •  BEHIND THE BALL"
		][_camera_mode]

func _broadcast_camera_size() -> float:
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
	# Keep the entire length visible even on 4:3 or ultrawide displays.
	return maxf(76.0, FIELD_LENGTH / maxf(aspect * 0.90, 0.5))


func _make_hud_panel_style(color: Color, corner_radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(corner_radius)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	var score_panel := PanelContainer.new()
	score_panel.anchor_left = 0.5
	score_panel.anchor_right = 0.5
	score_panel.offset_left = -285.0
	score_panel.offset_right = 285.0
	score_panel.offset_top = 18.0
	score_panel.offset_bottom = 88.0
	var score_style := StyleBoxFlat.new()
	score_style.bg_color = Color(0.025, 0.075, 0.09, 0.94)
	score_style.set_corner_radius_all(12)
	score_style.content_margin_left = 16
	score_style.content_margin_right = 16
	score_style.content_margin_top = 9
	score_style.content_margin_bottom = 9
	score_panel.add_theme_stylebox_override("panel", score_style)
	layer.add_child(score_panel)

	var score_row := HBoxContainer.new()
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_theme_constant_override("separation", 20)
	score_panel.add_child(score_row)
	_hud_score = Label.new()
	_hud_score.add_theme_font_size_override("font_size", 19)
	_hud_score.add_theme_color_override("font_color", Color("#f4f7f4"))
	_hud_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_score.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_row.add_child(_hud_score)
	_hud_clock = Label.new()
	_hud_clock.add_theme_font_size_override("font_size", 22)
	_hud_clock.add_theme_color_override("font_color", Color("#9be2bd"))
	score_row.add_child(_hud_clock)
	_hud_formation = Label.new()
	_hud_formation.add_theme_font_size_override("font_size", 10)
	_hud_formation.add_theme_color_override("font_color", Color("#9be2bd"))
	score_row.add_child(_hud_formation)

	var live_tag := Label.new()
	live_tag.text = "● LIVE  •  11 V 11"
	live_tag.position = Vector2(26.0, 20.0)
	live_tag.add_theme_font_size_override("font_size", 12)
	live_tag.add_theme_color_override("font_color", Color("#9be2bd"))
	layer.add_child(live_tag)

	_camera_mode_label = Label.new()
	_camera_mode_label.anchor_left = 1.0
	_camera_mode_label.anchor_right = 1.0
	_camera_mode_label.offset_left = -320.0
	_camera_mode_label.offset_right = -24.0
	_camera_mode_label.offset_top = 26.0
	_camera_mode_label.offset_bottom = 50.0
	_camera_mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_camera_mode_label.add_theme_font_size_override("font_size", 11)
	_camera_mode_label.add_theme_color_override("font_color", Color("#f4f7f4"))
	layer.add_child(_camera_mode_label)

	var stamina_panel := PanelContainer.new()
	stamina_panel.anchor_left = 0.0
	stamina_panel.anchor_right = 0.0
	stamina_panel.anchor_top = 1.0
	stamina_panel.anchor_bottom = 1.0
	stamina_panel.offset_left = 24.0
	stamina_panel.offset_right = 264.0
	stamina_panel.offset_top = -76.0
	stamina_panel.offset_bottom = -38.0
	stamina_panel.add_theme_stylebox_override("panel", _make_hud_panel_style(Color(0.025, 0.075, 0.09, 0.92), 8))
	layer.add_child(stamina_panel)
	_hud_stamina = ProgressBar.new()
	_hud_stamina.min_value = 0.0
	_hud_stamina.max_value = 100.0
	_hud_stamina.show_percentage = false
	_hud_stamina.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hud_stamina.custom_minimum_size.y = 12.0
	stamina_panel.add_child(_hud_stamina)

	_hud_stats = Label.new()
	_hud_stats.anchor_left = 1.0
	_hud_stats.anchor_right = 1.0
	_hud_stats.anchor_top = 1.0
	_hud_stats.anchor_bottom = 1.0
	_hud_stats.offset_left = -520.0
	_hud_stats.offset_right = -24.0
	_hud_stats.offset_top = -83.0
	_hud_stats.offset_bottom = -50.0
	_hud_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud_stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hud_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud_stats.add_theme_font_size_override("font_size", 10)
	_hud_stats.add_theme_color_override("font_color", Color("#f4f7f4"))
	layer.add_child(_hud_stats)

	var controls := Label.new()
	controls.text = GameLocalization.translate_text("WASD MOVE   SHIFT SPRINT   SPACE SHOOT   E PASS   V THROUGH   C CROSS   F TACKLE   1/2/3 FORMATION   TAB CAMERA")
	controls.anchor_left = 0.5
	controls.anchor_right = 0.5
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = -500.0
	controls.offset_right = 500.0
	controls.offset_top = -34.0
	controls.offset_bottom = -10.0
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_font_size_override("font_size", 9)
	controls.add_theme_color_override("font_color", Color("#dce8e5"))
	layer.add_child(controls)

	_hud_message = Label.new()
	_hud_message.anchor_left = 0.5
	_hud_message.anchor_right = 0.5
	_hud_message.anchor_top = 0.36
	_hud_message.anchor_bottom = 0.36
	_hud_message.offset_left = -280.0
	_hud_message.offset_right = 280.0
	_hud_message.offset_top = -20.0
	_hud_message.offset_bottom = 20.0
	_hud_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_message.add_theme_font_size_override("font_size", 20)
	_hud_message.add_theme_color_override("font_color", Color("#ffffff"))
	layer.add_child(_hud_message)

	var back := Button.new()
	back.text = GameLocalization.translate_text("BACK TO MENU")
	back.position = Vector2(24.0, 58.0)
	back.custom_minimum_size = Vector2(150.0, 36.0)
	back.add_theme_font_size_override("font_size", 10)
	back.pressed.connect(_leave_match)
	back.add_theme_stylebox_override("normal", _make_hud_panel_style(Color(0.025, 0.075, 0.09, 0.92), 8))
	back.add_theme_color_override("font_color", Color("#f4f7f4"))
	layer.add_child(back)

	if bool(GameSettings.get_setting("show_fps", true)):
		_hud_fps = Label.new()
		_hud_fps.text = "FPS: --"
		_hud_fps.anchor_left = 1.0
		_hud_fps.anchor_right = 1.0
		_hud_fps.offset_left = -100.0
		_hud_fps.offset_right = -24.0
		_hud_fps.offset_top = 58.0
		_hud_fps.offset_bottom = 78.0
		_hud_fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_hud_fps.add_theme_font_size_override("font_size", 11)
		_hud_fps.add_theme_color_override("font_color", Color("#9be2bd"))
		layer.add_child(_hud_fps)

func _add_box(node_name: String, position: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	if solid:
		var body := StaticBody3D.new()
		body.name = node_name
		body.position = position
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name + "Visual"
	mesh_instance.position = position
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	add_child(mesh_instance)


func _add_line(position: Vector3, size: Vector3, color: Color) -> void:
	_add_box("FieldMarking",position,size,color,false)


func _add_circle(center: Vector3, radius: float, color: Color) -> void:
	var segments := 48
	for index in range(segments):
		var angle := TAU * float(index) / float(segments)
		var next_angle := TAU * float(index+1) / float(segments)
		var midpoint := (Vector3(cos(angle),0.0,sin(angle)) + Vector3(cos(next_angle),0.0,sin(next_angle))) * 0.5
		var length := radius * TAU / float(segments)
		var line := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.045,0.025,length)
		line.mesh = mesh
		line.position = center + midpoint * radius
		line.rotation.y = -angle
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		line.material_override = material
		add_child(line)


func _add_goal(z_position: float) -> void:
	var post_color := Color("#edf2ed")
	for x_position in [-3.66,3.66]:
		_add_box("GoalPost",Vector3(x_position,1.22,z_position),Vector3(0.18,2.44,0.18),post_color,true)
	_add_box("GoalCrossbar",Vector3(0.0,2.44,z_position),Vector3(7.32,0.18,0.18),post_color,true)


func _add_goal_sensor(z_position: float, player_scores: bool) -> void:
	var area := Area3D.new()
	area.name = "PlayerGoal" if player_scores else "OpponentGoal"
	area.position = Vector3(0.0,1.2,z_position)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(7.32,2.44,1.0)
	collision.shape = shape
	area.add_child(collision)
	area.body_entered.connect(_on_goal_entered.bind(player_scores))
	add_child(area)


func _on_goal_entered(body: Node3D, player_scores: bool) -> void:
	if body != _ball or _match_finished or _reset_pending:
		return
	if player_scores:
		_player_score += 1
		if _ball.get("last_actor") == _player:
			_personal_goals += 1
		elif str(_ball.get("last_touch_team")) == "home" and _ball.get("last_actor") != null:
			_personal_assists += 1
		_show_message("GOAL!  YOUR TEAM SCORES")
	else:
		_opponent_score += 1
		_show_message("GOAL!  OPPONENT SCORES")
	_update_hud()
	_reset_pending = true
	_reset_positions.call_deferred()


func _reset_positions() -> void:
	_player.velocity = Vector3.ZERO
	if _player_keeper != null:
		_player_keeper.velocity = Vector3.ZERO
	_opponent_keeper.velocity = Vector3.ZERO
	for agent in _home_ai + _away_ai:
		agent.velocity = Vector3.ZERO
		agent.global_position = agent.get("home_position")
	_player.global_position = _player.get_meta("home_position",Vector3(0.0,0.0,9.0))
	_opponent_keeper.global_position = Vector3(0.0,0.0,-FIELD_LENGTH/2.0+2.0)
	if _player_keeper != null:
		_player_keeper.global_position = Vector3(0.0,0.0,FIELD_LENGTH/2.0-2.0)
	_reset_ball()
	_reset_pending = false


func _reset_ball() -> void:
	_ball.call("release")
	_ball.set("last_touch_team","neutral")
	_ball.set("last_actor",null)
	_ball.global_position = Vector3(0.0,0.25,0.0)
	_ball.linear_velocity = Vector3.ZERO
	_ball.angular_velocity = Vector3.ZERO
	_ball.sleeping = false


func _update_hud() -> void:
	if _hud_score == null:
		return
	_hud_score.text = "%s  %d — %d  %s" % [_home_team_short, _player_score, _opponent_score, _away_team_short]
	var remaining := maxi(0,ceili(MATCH_DURATION-_elapsed))
	_hud_clock.text = "%02d:%02d" % [remaining/60,remaining%60]
	_hud_stamina.value = float(_player.get("stamina"))
	_hud_formation.text = "%s  •  11 V 11" % _formation_name
	_hud_stats.text = GameLocalization.translate_text("G %d A %d | SH %d SOT %d | PASS %d/%d | TKL %d FOUL %d YC %d | %.1f") % [_personal_goals,_personal_assists,_player.get("shots"),_player.get("shots_on_target"),_player.get("completed_passes"),_player.get("passes"),_player.get("tackles"),_player.get("fouls"),_player.get("yellow_cards"),_performance_rating()]


func _show_message(message: String) -> void:
	if _hud_message == null:
		return
	_hud_message.text = GameLocalization.translate_text(message)
	_message_time = 3.0


func _performance_rating() -> float:
	return MatchRules.performance_rating({"goals":_personal_goals,"assists":_personal_assists,"shots":int(_player.get("shots")),"shots_on_target":int(_player.get("shots_on_target")),"passes":int(_player.get("passes")),"completed_passes":int(_player.get("completed_passes")),"tackles":int(_player.get("tackles")),"interceptions":int(_player.get("interceptions")),"fouls":int(_player.get("fouls"))},_player_score-_opponent_score)


func _finish_match() -> void:
	_match_finished = true
	_ball.call("release")
	_ball.freeze = true
	_player.set("can_control",false)
	for agent in _home_ai + _away_ai:
		agent.set_physics_process(false)
	if _player_keeper != null:
		_player_keeper.set_physics_process(false)
	_opponent_keeper.set_physics_process(false)
	var result := "FULL TIME  •  VICTORY" if _player_score > _opponent_score else ("FULL TIME  •  DEFEAT" if _player_score < _opponent_score else "FULL TIME  •  DRAW")
	if not _career.is_empty():
		_show_message(result + " • G %d A %d • RATING %.1f • BACK TO SAVE" % [_personal_goals,_personal_assists,_performance_rating()])
	else:
		_show_message(result + "   •   PRESS R TO RESTART")


func _restart_match() -> void:
	if not _career.is_empty():
		return
	_personal_goals = 0
	_personal_assists = 0
	_player.set("shots",0)
	_player.set("shots_on_target",0)
	_player.set("completed_passes",0)
	_player.set("fouls",0)
	_player.set("yellow_cards",0)
	_player.set("offsides",0)
	_player.set("passes",0)
	_player.set("tackles",0)
	_player.set("stamina",100.0)
	_player_score = 0
	_opponent_score = 0
	_elapsed = 0.0
	_match_finished = false
	_player.set("can_control",true)
	for agent in _home_ai + _away_ai:
		agent.set_physics_process(true)
	if _player_keeper != null:
		_player_keeper.set_physics_process(true)
	_opponent_keeper.set_physics_process(true)
	_reset_positions()
	_show_message("KICK-OFF")


func _leave_match() -> void:
	if not _career.is_empty():
		if _match_finished and not _committed:
			var result := CareerService.advance_week(_career,{"team_goals":_player_score,"opponent_goals":_opponent_score,"player_goals":_personal_goals,"player_assists":_personal_assists,"stamina":float(_player.get("stamina")),"shots":int(_player.get("shots")),"shots_on_target":int(_player.get("shots_on_target")),"passes":int(_player.get("passes")),"completed_passes":int(_player.get("completed_passes")),"tackles":int(_player.get("tackles")),"interceptions":int(_player.get("interceptions")),"fouls":int(_player.get("fouls")),"yellow_cards":int(_player.get("yellow_cards")),"offsides":int(_player.get("offsides")),"rating":_performance_rating()})
			if not result.get("ok",false):
				_show_message(str(result.get("error","Save failed. Try again.")))
				return
			_career = result["profile"]
			_committed = true
		if not _career.is_empty():
			get_tree().set_meta("return_career",_career)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _set_formation(index: int) -> void:
	_formation_index = clampi(index, 0, 2)
	_formation_name = TACTICS.names()[_formation_index]
	var spots: Array = TACTICS.positions(_formation_name)
	var player_is_goalkeeper := str(_career.get("player", {}).get("position", "ST")) == "GK"
	var player_spot_index := -1 if player_is_goalkeeper else _select_player_spot_index(spots)
	if _player != null:
		var player_spot: Vector3 = Vector3(0.0, 0.0, FIELD_LENGTH / 2.0 - 2.0) if player_is_goalkeeper else spots[player_spot_index]
		_player.position = player_spot
		_player.set_meta("home_position", player_spot)
	if _ball != null:
		_ball.call("release")

	for agent in _home_ai + _away_ai:
		agent.remove_from_group("match_players")
		agent.remove_from_group("match_home_team")
		agent.remove_from_group("match_away_team")
		agent.queue_free()
	_home_ai.clear()
	_away_ai.clear()

	for index_spot in range(spots.size()):
		if player_is_goalkeeper or index_spot != player_spot_index:
			_spawn_ai(spots[index_spot], true)
	for spot in spots:
		var mirrored := Vector3(spot.x, 0.0, -spot.z)
		_spawn_ai(mirrored, false)

	_sync_team_links()
	if not _validate_lineups():
		push_error("Formation %s did not generate 11 players per team." % _formation_name)
	_show_message("FORMATION  " + _formation_name)

func _select_player_spot_index(spots: Array) -> int:
	var position := str(_career.get("player", {}).get("position", "ST"))
	var target := Vector3(0.0, 0.0, -24.0)
	match position:
		"ST":
			target = Vector3(0.0, 0.0, -24.0)
		"LW":
			target = Vector3(-15.0, 0.0, -23.0)
		"RW":
			target = Vector3(15.0, 0.0, -23.0)
		"CAM":
			target = Vector3(0.0, 0.0, -11.0)
		"CM":
			target = Vector3(0.0, 0.0, 0.0)
		"CDM":
			target = Vector3(0.0, 0.0, 7.0)
		"LB":
			target = Vector3(-18.0, 0.0, 17.0)
		"RB":
			target = Vector3(18.0, 0.0, 17.0)
		"CB", "GK":
			target = Vector3(0.0, 0.0, 19.0)
	var best_index := 0
	var best_distance := INF
	for index in range(spots.size()):
		var spot: Vector3 = spots[index]
		var distance := Vector2(spot.x - target.x, spot.z - target.z).length_squared()
		if distance < best_distance:
			best_distance = distance
			best_index = index
	return best_index


func _spawn_ai(spot: Vector3, home: bool) -> void:
	var agent := CharacterBody3D.new()
	agent.set_script(OPPONENT_SCRIPT)
	var team_squad: Array[Dictionary] = CLUB_CATALOG.get_squad(_home_club_id if home else _away_club_id)
	var member_index := _home_ai.size() if home else _away_ai.size()
	var member: Dictionary = team_squad[member_index] if member_index < team_squad.size() else {}
	agent.set("shirt_number", int(member.get("shirt_number", member_index + 2)))
	agent.set("player_name", str(member.get("name", "PLAYER %02d" % (member_index + 2))))
	if home and int(agent.get("shirt_number")) == int(_career.get("player", {}).get("shirt_number", 10)):
		agent.set("shirt_number", member_index + 20)
	agent.position = spot
	agent.set("home_position", spot)
	var attacking_goal_z := -FIELD_LENGTH / 2.0 + 2.0 if home else FIELD_LENGTH / 2.0 - 2.0
	agent.set("goal_position", Vector3(0.0, 0.0, attacking_goal_z))
	agent.set("attack_direction", Vector3(0.0, 0.0, -1.0) if home else Vector3(0.0, 0.0, 1.0))
	agent.set("team_color", _home_team_color if home else _away_team_color)
	agent.set("team_id", "home" if home else "away")
	agent.set("pressing", false)
	agent.add_to_group("match_players")
	agent.add_to_group("match_home_team" if home else "match_away_team")
	add_child(agent)
	if _ball != null:
		agent.set("ball", _ball)
	if home:
		_home_ai.append(agent)
	else:
		_away_ai.append(agent)

func _assign_press(team: Array[CharacterBody3D], home: bool) -> void:
	var owner: Variant = _ball.get("ball_owner")
	var team_id := "home" if home else "away"
	var owner_team := str(owner.get("team_id")) if owner != null and is_instance_valid(owner) else ""
	var should_press := owner == null or owner_team != team_id
	var nearest: CharacterBody3D
	var nearest_distance := INF
	for agent in team:
		var candidate := agent.global_position.distance_squared_to(_ball.global_position)
		if candidate < nearest_distance:
			nearest_distance = candidate
			nearest = agent
	# When the user controls an outfield player, that player is the first defender.
	var player_is_goalkeeper := str(_career.get("player", {}).get("position", "ST")) == "GK"
	if home and not player_is_goalkeeper and _player.global_position.distance_squared_to(_ball.global_position) < nearest_distance:
		nearest = null

	var rivals: Array[CharacterBody3D] = []
	if home:
		rivals.assign(_away_ai)
	else:
		rivals.assign(_home_ai)
		rivals.append(_player)
	var assigned_rivals: Dictionary = {}
	for agent in team:
		agent.set("pressing", should_press and agent == nearest)
		var best_marker: CharacterBody3D
		var best_distance := INF
		if should_press and agent == nearest:
			agent.set("mark_target", null)
			continue
		for rival in rivals:
			if not is_instance_valid(rival) or rival == owner:
				continue
			var rival_id := rival.get_instance_id()
			if assigned_rivals.has(rival_id):
				continue
			var candidate := agent.global_position.distance_squared_to(rival.global_position)
			if candidate < best_distance:
				best_distance = candidate
				best_marker = rival
		agent.set("mark_target", best_marker)
		if best_marker != null:
			assigned_rivals[best_marker.get_instance_id()] = true



func _handle_ball_out() -> void:
	if _ball == null or _match_finished:
		return
	var position := _ball.global_position
	var last_touch := str(_ball.get("last_touch_team"))
	var message := "THROW-IN"
	if absf(position.z) <= FIELD_LENGTH/2.0 and absf(position.x) > FIELD_WIDTH/2.0:
		position.x = signf(position.x) * (FIELD_WIDTH/2.0-0.8)
		position.z = clampf(position.z,-FIELD_LENGTH/2.0+2.0,FIELD_LENGTH/2.0-2.0)
	else:
		var attacking_end := position.z < 0.0
		var defending_team := "away" if attacking_end else "home"
		var award_corner := last_touch == defending_team
		if award_corner:
			position.x = -FIELD_WIDTH/2.0+1.0 if position.x < 0.0 else FIELD_WIDTH/2.0-1.0
			position.z = -FIELD_LENGTH/2.0+1.0 if attacking_end else FIELD_LENGTH/2.0-1.0
			message = "CORNER KICK"
		else:
			position.x = clampf(position.x,-2.5,2.5)
			position.z = -FIELD_LENGTH/2.0+3.0 if attacking_end else FIELD_LENGTH/2.0-3.0
			message = "GOAL KICK"
	_ball.call("release")
	_ball.global_position = position
	_ball.linear_velocity = Vector3.ZERO
	_ball.angular_velocity = Vector3.ZERO
	_ball.set("last_touch_team","neutral")
	_out_restart_cooldown = 1.0
	_show_message(message)


