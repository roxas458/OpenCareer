class_name ClubCatalog
extends RefCounted

## Russian Premier League participants for the 2026/27 season.
## Reputation and wage values are gameplay-balancing estimates, not official data.
const CLUBS: Array[Dictionary] = [
	{"id":"zenit","name":"Zenit","city":"Saint Petersburg","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1400,"reputation":84,"short":"ZEN","primary_color":"#1597d4","secondary_color":"#ffffff"},
	{"id":"krasnodar","name":"Krasnodar","city":"Krasnodar","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1320,"reputation":83,"short":"KRA","primary_color":"#16804a","secondary_color":"#ffffff"},
	{"id":"lokomotiv","name":"Lokomotiv Moscow","city":"Moscow","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1220,"reputation":80,"short":"LOK","primary_color":"#16804a","secondary_color":"#d52b35"},
	{"id":"spartak","name":"Spartak Moscow","city":"Moscow","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1280,"reputation":82,"short":"SPA","primary_color":"#d52b35","secondary_color":"#ffffff"},
	{"id":"cska","name":"CSKA Moscow","city":"Moscow","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1250,"reputation":81,"short":"CSK","primary_color":"#17458b","secondary_color":"#d52b35"},
	{"id":"baltika","name":"Baltika","city":"Kaliningrad","league":"Российская Премьер-Лига","tier":1,"weekly_wage":880,"reputation":72,"short":"BAL","primary_color":"#111c31","secondary_color":"#ffffff"},
	{"id":"dynamo_moscow","name":"Dynamo Moscow","city":"Moscow","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1160,"reputation":79,"short":"DYN","primary_color":"#1266a4","secondary_color":"#ffffff"},
	{"id":"rubin","name":"Rubin Kazan","city":"Kazan","league":"Российская Премьер-Лига","tier":1,"weekly_wage":940,"reputation":75,"short":"RUB","primary_color":"#8c1f3b","secondary_color":"#16804a"},
	{"id":"akhmat","name":"Akhmat Grozny","city":"Grozny","league":"Российская Премьер-Лига","tier":1,"weekly_wage":900,"reputation":73,"short":"AKH","primary_color":"#16804a","secondary_color":"#ffffff"},
	{"id":"rostov","name":"Rostov","city":"Rostov-on-Don","league":"Российская Премьер-Лига","tier":1,"weekly_wage":920,"reputation":74,"short":"ROS","primary_color":"#f2c230","secondary_color":"#17458b"},
	{"id":"krylia_sovetov","name":"Krylia Sovetov","city":"Samara","league":"Российская Премьер-Лига","tier":1,"weekly_wage":860,"reputation":72,"short":"KRY","primary_color":"#16804a","secondary_color":"#ffffff"},
	{"id":"orenburg","name":"Orenburg","city":"Orenburg","league":"Российская Премьер-Лига","tier":1,"weekly_wage":820,"reputation":70,"short":"ORE","primary_color":"#1677b8","secondary_color":"#ffffff"},
	{"id":"akron","name":"Akron Tolyatti","city":"Tolyatti","league":"Российская Премьер-Лига","tier":1,"weekly_wage":780,"reputation":69,"short":"AKR","primary_color":"#d52b35","secondary_color":"#171717"},
	{"id":"dynamo_makhachkala","name":"Dynamo Makhachkala","city":"Makhachkala","league":"Российская Премьер-Лига","tier":1,"weekly_wage":760,"reputation":68,"short":"DMK","primary_color":"#17458b","secondary_color":"#ffffff"},
	{"id":"rodina","name":"Rodina Moscow","city":"Moscow","league":"Российская Премьер-Лига","tier":1,"weekly_wage":800,"reputation":70,"short":"ROD","primary_color":"#1d3557","secondary_color":"#ffffff"},
	{"id":"fakel","name":"Fakel Voronezh","city":"Voronezh","league":"Российская Премьер-Лига","tier":1,"weekly_wage":790,"reputation":69,"short":"FAK","primary_color":"#1266a4","secondary_color":"#ffffff"}
]

const FIRST_NAMES := [
	"Liam", "Noah", "Oliver", "Elijah", "James", "Lucas", "Mason", "Ethan", "Leo", "Theo",
	"Jack", "Henry", "Oscar", "Arthur", "Finn", "Daniel", "Alexander", "Max", "Ryan", "Adam",
	"Mateo", "Nico", "Rafael", "Diego", "Marco", "Milan", "Kai", "Emil", "Samuel", "Elliot"
]
const LAST_NAMES := [
	"Carter", "Bennett", "Walker", "Foster", "Reed", "Hayes", "Turner", "Parker", "Brooks", "Morgan",
	"Cooper", "Price", "Ward", "Mills", "Hughes", "Cole", "Murphy", "Bailey", "Ross", "Rowan",
	"Silva", "Costa", "Santos", "Navarro", "Romero", "Novak", "Petrov", "Keller", "Fischer", "Larsen"
]
const MANAGERS := {
	"zenit":"Martin Hayes", "krasnodar":"Adrian Cole", "lokomotiv":"Daniel Foster",
	"spartak":"Oliver Grant", "cska":"Thomas Reed", "baltika":"Elliot Ward",
	"dynamo_moscow":"James Carter", "rubin":"Nicolas Moreau", "akhmat":"Marco Silva",
	"rostov":"Rafael Costa", "krylia_sovetov":"Samuel Brooks", "orenburg":"Henry Walker",
	"akron":"Liam Parker", "dynamo_makhachkala":"Milan Novak", "rodina":"Oscar Bennett",
	"fakel":"Arthur Hughes"
}
const STADIUMS := {
	"zenit":"Northshore Arena", "krasnodar":"Krasnodar Park", "lokomotiv":"Railway Stadium",
	"spartak":"Red Star Park", "cska":"Army Arena", "baltika":"Baltic Stadium",
	"dynamo_moscow":"Blue Gate Arena", "rubin":"Volga Stadium", "akhmat":"Caucasus Arena",
	"rostov":"Don Stadium", "krylia_sovetov":"Samara Park", "orenburg":"Steppe Arena",
	"akron":"Tolyatti Stadium", "dynamo_makhachkala":"Caspian Arena", "rodina":"Capital Stadium",
	"fakel":"Central Fire Stadium"
}

## Retained solely so existing 0.4.0 careers can still be loaded and migrated.
const LEGACY_CLUBS: Array[Dictionary] = [
	{"id":"northbridge","name":"Northbridge FC","league":"Legacy Fictional League","tier":1,"weekly_wage":850,"reputation":72,"squad":[
		{"id":"nb_gk","name":"Elliot Ward","position":"GK","overall":68,"role":"First Team"},
		{"id":"nb_cb","name":"Marcus Vale","position":"CB","overall":70,"role":"First Team"},
		{"id":"nb_cm","name":"Daniel Frost","position":"CM","overall":69,"role":"First Team"},
		{"id":"nb_st","name":"Luca Bennett","position":"ST","overall":73,"role":"Key Player"},
		{"id":"nb_w","name":"Noah Reed","position":"RW","overall":66,"role":"Rotation"}
	]},
	{"id":"harbor_city","name":"Harbor City","league":"Legacy Fictional League","tier":2,"weekly_wage":520,"reputation":60,"squad":[
		{"id":"hc_gk","name":"Owen Price","position":"GK","overall":61,"role":"First Team"},
		{"id":"hc_cb","name":"Theo Marsh","position":"CB","overall":63,"role":"First Team"},
		{"id":"hc_cm","name":"Milan Cole","position":"CM","overall":62,"role":"Rotation"},
		{"id":"hc_st","name":"Adam Cross","position":"ST","overall":65,"role":"Key Player"}
	]},
	{"id":"redmont","name":"Redmont Athletic","league":"Legacy Fictional League","tier":2,"weekly_wage":480,"reputation":58,"squad":[
		{"id":"ra_gk","name":"Sam Ellis","position":"GK","overall":60,"role":"First Team"},
		{"id":"ra_cb","name":"Jack Rowan","position":"CB","overall":64,"role":"Key Player"},
		{"id":"ra_cm","name":"Alex Quinn","position":"CM","overall":61,"role":"First Team"},
		{"id":"ra_st","name":"Ben Carter","position":"ST","overall":63,"role":"Rotation"}
	]},
	{"id":"eastvale","name":"Eastvale United","league":"Legacy Fictional League","tier":3,"weekly_wage":260,"reputation":42,"squad":[
		{"id":"eu_gk","name":"Charlie Webb","position":"GK","overall":52,"role":"First Team"},
		{"id":"eu_cb","name":"Ryan Mills","position":"CB","overall":54,"role":"First Team"},
		{"id":"eu_cm","name":"Jamie Shaw","position":"CM","overall":55,"role":"Key Player"},
		{"id":"eu_st","name":"Leo Grant","position":"ST","overall":53,"role":"Rotation"}
	]},
	{"id":"stoneford","name":"Stoneford Town","league":"Legacy Fictional League","tier":3,"weekly_wage":240,"reputation":39,"squad":[
		{"id":"st_gk","name":"Max Doyle","position":"GK","overall":50,"role":"First Team"},
		{"id":"st_cb","name":"Finn Lake","position":"CB","overall":52,"role":"First Team"},
		{"id":"st_cm","name":"Ethan Bell","position":"CM","overall":51,"role":"Rotation"},
		{"id":"st_st","name":"Kai Brooks","position":"ST","overall":54,"role":"Key Player"}
	]}
]


static func all() -> Array[Dictionary]:
	return CLUBS.duplicate(true)


static func all_ids() -> Array[String]:
	var ids: Array[String] = []
	for club in CLUBS:
		ids.append(str(club["id"]))
	return ids


static func get_by_id(club_id: String) -> Dictionary:
	for club in CLUBS:
		if str(club["id"]) == club_id:
			return club.duplicate(true)
	for legacy in LEGACY_CLUBS:
		if str(legacy["id"]) == club_id:
			return legacy.duplicate(true)
	return {}


static func get_manager(club_id: String) -> String:
	return str(MANAGERS.get(club_id, "Alex Morgan"))


static func get_stadium(club_id: String) -> String:
	return str(STADIUMS.get(club_id, "City Stadium"))


static func generate_player_name() -> String:
	return "%s %s" % [FIRST_NAMES[randi_range(0, FIRST_NAMES.size() - 1)], LAST_NAMES[randi_range(0, LAST_NAMES.size() - 1)]]


static func get_squad(club_id: String) -> Array[Dictionary]:
	var club := get_by_id(club_id)
	var squad: Array[Dictionary] = []
	if club.is_empty():
		return squad
	if club.has("squad"):
		for member in club["squad"]:
			squad.append(member.duplicate(true))
		return squad

	## Fictional English-language players are generated for gameplay; they are not real rosters.
	var positions := ["RB", "CB", "CB", "LB", "CDM", "CM", "CAM", "RW", "ST", "LW",
		"GK", "GK", "RB", "CB", "LB", "CM", "ST", "LW", "CDM", "RW", "CB", "ST"]
	var reputation := int(club.get("reputation", 65))
	var club_offset := 0
	for index in range(CLUBS.size()):
		if str(CLUBS[index].get("id", "")) == club_id:
			club_offset = index
			break
	for index in range(positions.size()):
		var first_index := posmod(index * 7 + club_offset * 3, FIRST_NAMES.size())
		var last_index := posmod(index * 11 + club_offset * 5, LAST_NAMES.size())
		var position := str(positions[index])
		var overall := clampi(reputation + 5 - (index % 7) * 2 + (3 if index < 11 else -3), 45, 88)
		var shirt_number := index + 2
		if position == "GK":
			shirt_number = 1 if index == 10 else 13
		squad.append({
			"id": "%s_generated_%02d" % [club_id, index + 1],
			"name": "%s %s" % [FIRST_NAMES[first_index], LAST_NAMES[last_index]],
			"position": position,
			"shirt_number": shirt_number,
			"age": 18 + posmod(index * 3 + club_offset, 15),
			"height_cm": 170 + posmod(index * 5 + club_offset, 23),
			"weight_kg": 65 + posmod(index * 3 + club_offset, 24),
			"preferred_foot": "Left" if posmod(index + club_offset, 4) == 0 else "Right",
			"overall": overall,
			"role": "First Team" if index < 11 else "Rotation",
			"placeholder": true
		})
	return squad
