class_name ClubCatalog
extends RefCounted

## Fictional clubs and fictional squad members used by the prototype.
const CLUBS: Array[Dictionary] = [
	{"id":"northbridge","name":"Northbridge FC","league":"National Division","tier":1,"weekly_wage":850,"reputation":72,"squad":[
		{"id":"nb_gk","name":"Elliot Ward","position":"GK","overall":68,"role":"First Team"},
		{"id":"nb_cb","name":"Marcus Vale","position":"CB","overall":70,"role":"First Team"},
		{"id":"nb_cm","name":"Daniel Frost","position":"CM","overall":69,"role":"First Team"},
		{"id":"nb_st","name":"Luca Bennett","position":"ST","overall":73,"role":"Key Player"},
		{"id":"nb_w","name":"Noah Reed","position":"RW","overall":66,"role":"Rotation"}
	]},
	{"id":"harbor_city","name":"Harbor City","league":"National Division","tier":2,"weekly_wage":520,"reputation":60,"squad":[
		{"id":"hc_gk","name":"Owen Price","position":"GK","overall":61,"role":"First Team"},
		{"id":"hc_cb","name":"Theo Marsh","position":"CB","overall":63,"role":"First Team"},
		{"id":"hc_cm","name":"Milan Cole","position":"CM","overall":62,"role":"Rotation"},
		{"id":"hc_st","name":"Adam Cross","position":"ST","overall":65,"role":"Key Player"}
	]},
	{"id":"redmont","name":"Redmont Athletic","league":"National Division","tier":2,"weekly_wage":480,"reputation":58,"squad":[
		{"id":"ra_gk","name":"Sam Ellis","position":"GK","overall":60,"role":"First Team"},
		{"id":"ra_cb","name":"Jack Rowan","position":"CB","overall":64,"role":"Key Player"},
		{"id":"ra_cm","name":"Alex Quinn","position":"CM","overall":61,"role":"First Team"},
		{"id":"ra_st","name":"Ben Carter","position":"ST","overall":63,"role":"Rotation"}
	]},
	{"id":"eastvale","name":"Eastvale United","league":"Regional League","tier":3,"weekly_wage":260,"reputation":42,"squad":[
		{"id":"eu_gk","name":"Charlie Webb","position":"GK","overall":52,"role":"First Team"},
		{"id":"eu_cb","name":"Ryan Mills","position":"CB","overall":54,"role":"First Team"},
		{"id":"eu_cm","name":"Jamie Shaw","position":"CM","overall":55,"role":"Key Player"},
		{"id":"eu_st","name":"Leo Grant","position":"ST","overall":53,"role":"Rotation"}
	]},
	{"id":"stoneford","name":"Stoneford Town","league":"Regional League","tier":3,"weekly_wage":240,"reputation":39,"squad":[
		{"id":"st_gk","name":"Max Doyle","position":"GK","overall":50,"role":"First Team"},
		{"id":"st_cb","name":"Finn Lake","position":"CB","overall":52,"role":"First Team"},
		{"id":"st_cm","name":"Ethan Bell","position":"CM","overall":51,"role":"Rotation"},
		{"id":"st_st","name":"Kai Brooks","position":"ST","overall":54,"role":"Key Player"}
	]}
]


static func all() -> Array[Dictionary]:
	return CLUBS.duplicate(true)


static func get_by_id(club_id: String) -> Dictionary:
	for club in CLUBS:
		if str(club["id"]) == club_id:
			return club.duplicate(true)
	return {}


static func get_squad(club_id: String) -> Array[Dictionary]:
	var club := get_by_id(club_id)
	var squad: Array[Dictionary] = []
	for member in club.get("squad", []):
		squad.append(member.duplicate(true))
	return squad
