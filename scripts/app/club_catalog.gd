class_name ClubCatalog
extends RefCounted

const CLUBS: Array[Dictionary] = [
	{"id":"northbridge","name":"Northbridge FC","league":"National Division","weekly_wage":850},
	{"id":"harbor_city","name":"Harbor City","league":"National Division","weekly_wage":520},
	{"id":"redmont","name":"Redmont Athletic","league":"National Division","weekly_wage":480},
	{"id":"eastvale","name":"Eastvale United","league":"Regional League","weekly_wage":260},
	{"id":"stoneford","name":"Stoneford Town","league":"Regional League","weekly_wage":240}
]


static func all() -> Array[Dictionary]:
	return CLUBS.duplicate(true)


static func get_by_id(club_id: String) -> Dictionary:
	for club in CLUBS:
		if str(club["id"]) == club_id:
			return club.duplicate(true)
	return {}
