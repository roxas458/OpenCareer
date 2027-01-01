class_name ClubCatalog
extends RefCounted

## Russian Premier League participants for the 2026/27 season.
## Reputation and wage values are gameplay-balancing estimates, not official data.
const CLUBS: Array[Dictionary] = [
	{"id":"zenit","name":"Зенит","city":"Санкт-Петербург","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1400,"reputation":84,"short":"ЗЕН","primary_color":"#1597d4","secondary_color":"#ffffff"},
	{"id":"krasnodar","name":"Краснодар","city":"Краснодар","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1320,"reputation":83,"short":"КРА","primary_color":"#16804a","secondary_color":"#ffffff"},
	{"id":"lokomotiv","name":"Локомотив","city":"Москва","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1220,"reputation":80,"short":"ЛОК","primary_color":"#16804a","secondary_color":"#d52b35"},
	{"id":"spartak","name":"Спартак-Москва","city":"Москва","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1280,"reputation":82,"short":"СПА","primary_color":"#d52b35","secondary_color":"#ffffff"},
	{"id":"cska","name":"ПФК ЦСКА","city":"Москва","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1250,"reputation":81,"short":"ЦСК","primary_color":"#17458b","secondary_color":"#d52b35"},
	{"id":"baltika","name":"Балтика","city":"Калининград","league":"Российская Премьер-Лига","tier":1,"weekly_wage":880,"reputation":72,"short":"БАЛ","primary_color":"#111c31","secondary_color":"#ffffff"},
	{"id":"dynamo_moscow","name":"Динамо-Москва","city":"Москва","league":"Российская Премьер-Лига","tier":1,"weekly_wage":1160,"reputation":79,"short":"ДИН","primary_color":"#1266a4","secondary_color":"#ffffff"},
	{"id":"rubin","name":"Рубин","city":"Казань","league":"Российская Премьер-Лига","tier":1,"weekly_wage":940,"reputation":75,"short":"РУБ","primary_color":"#8c1f3b","secondary_color":"#16804a"},
	{"id":"akhmat","name":"Ахмат","city":"Грозный","league":"Российская Премьер-Лига","tier":1,"weekly_wage":900,"reputation":73,"short":"АХМ","primary_color":"#16804a","secondary_color":"#ffffff"},
	{"id":"rostov","name":"Ростов","city":"Ростов-на-Дону","league":"Российская Премьер-Лига","tier":1,"weekly_wage":920,"reputation":74,"short":"РОС","primary_color":"#f2c230","secondary_color":"#17458b"},
	{"id":"krylia_sovetov","name":"Крылья Советов","city":"Самара","league":"Российская Премьер-Лига","tier":1,"weekly_wage":860,"reputation":72,"short":"КРЫ","primary_color":"#16804a","secondary_color":"#ffffff"},
	{"id":"orenburg","name":"Оренбург","city":"Оренбург","league":"Российская Премьер-Лига","tier":1,"weekly_wage":820,"reputation":70,"short":"ОРЕ","primary_color":"#1677b8","secondary_color":"#ffffff"},
	{"id":"akron","name":"Акрон","city":"Тольятти","league":"Российская Премьер-Лига","tier":1,"weekly_wage":780,"reputation":69,"short":"АКР","primary_color":"#d52b35","secondary_color":"#171717"},
	{"id":"dynamo_makhachkala","name":"Динамо-Махачкала","city":"Махачкала","league":"Российская Премьер-Лига","tier":1,"weekly_wage":760,"reputation":68,"short":"ДМХ","primary_color":"#17458b","secondary_color":"#ffffff"},
	{"id":"rodina","name":"Родина","city":"Москва","league":"Российская Премьер-Лига","tier":1,"weekly_wage":800,"reputation":70,"short":"РОД","primary_color":"#1d3557","secondary_color":"#ffffff"},
	{"id":"fakel","name":"Факел","city":"Воронеж","league":"Российская Премьер-Лига","tier":1,"weekly_wage":790,"reputation":69,"short":"ФАК","primary_color":"#1266a4","secondary_color":"#ffffff"}
]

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


static func get_squad(club_id: String) -> Array[Dictionary]:
	var club := get_by_id(club_id)
	var squad: Array[Dictionary] = []
	if club.is_empty():
		return squad
	if club.has("squad"):
		for member in club["squad"]:
			squad.append(member.duplicate(true))
		return squad

	## No player database is bundled yet. This generated roster is explicitly placeholder data.
	var positions := ["GK","RB","CB","CB","LB","CDM","CM","CAM","RW","ST","LW","GK","CB","CM","ST"]
	var reputation := int(club.get("reputation", 65))
	for index in range(positions.size()):
		var overall := clampi(reputation + 5 - (index % 6) * 2 + (2 if index < 11 else -4), 45, 88)
		squad.append({
			"id": "%s_generated_%02d" % [club_id, index + 1],
			"name": "Игрок %02d" % (index + 1),
			"position": positions[index],
			"overall": overall,
			"role": "Сгенерированный состав",
			"placeholder": true
		})
	return squad
