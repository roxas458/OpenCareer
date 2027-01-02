class_name CareerRules
extends RefCounted

const ATTRIBUTE_KEYS := ["pace", "shooting", "passing", "dribbling", "defending", "physical", "goalkeeping"]
const MAX_ATTRIBUTE := 99
const ATTRIBUTE_BUDGET := 430
const TRAINING_PLANS := {
	"balanced":{"name":"Balanced","focus":["pace","shooting","passing","dribbling","defending","physical"],"fitness_cost":5,"morale_change":1},
	"attacking":{"name":"Attacking","focus":["pace","shooting","dribbling"],"fitness_cost":9,"morale_change":1},
	"technical":{"name":"Technical","focus":["passing","dribbling"],"fitness_cost":6,"morale_change":1},
	"defensive":{"name":"Defensive","focus":["defending","physical"],"fitness_cost":7,"morale_change":1},
	"fitness":{"name":"Fitness","focus":["pace","physical"],"fitness_cost":3,"morale_change":0},
	"recovery":{"name":"Recovery","focus":[],"fitness_cost":-18,"morale_change":2}
}
const POSITION_WEIGHTS := {
	"ST":{"pace":0.15,"shooting":0.30,"passing":0.10,"dribbling":0.20,"defending":0.05,"physical":0.15,"goalkeeping":0.05},
	"LW":{"pace":0.22,"shooting":0.16,"passing":0.14,"dribbling":0.25,"defending":0.06,"physical":0.12,"goalkeeping":0.05},
	"RW":{"pace":0.22,"shooting":0.16,"passing":0.14,"dribbling":0.25,"defending":0.06,"physical":0.12,"goalkeeping":0.05},
	"CAM":{"pace":0.12,"shooting":0.16,"passing":0.25,"dribbling":0.22,"defending":0.08,"physical":0.12,"goalkeeping":0.05},
	"CM":{"pace":0.12,"shooting":0.12,"passing":0.24,"dribbling":0.16,"defending":0.16,"physical":0.15,"goalkeeping":0.05},
	"CDM":{"pace":0.08,"shooting":0.06,"passing":0.18,"dribbling":0.10,"defending":0.30,"physical":0.23,"goalkeeping":0.05},
	"LB":{"pace":0.16,"shooting":0.05,"passing":0.14,"dribbling":0.12,"defending":0.28,"physical":0.20,"goalkeeping":0.05},
	"RB":{"pace":0.16,"shooting":0.05,"passing":0.14,"dribbling":0.12,"defending":0.28,"physical":0.20,"goalkeeping":0.05},
	"CB":{"pace":0.08,"shooting":0.03,"passing":0.10,"dribbling":0.07,"defending":0.34,"physical":0.30,"goalkeeping":0.08},
	"GK":{"pace":0.05,"shooting":0.02,"passing":0.08,"dribbling":0.03,"defending":0.12,"physical":0.20,"goalkeeping":0.50}
}
const POSITION_BASE := {
	"ST":{"pace":62,"shooting":64,"passing":48,"dribbling":59,"defending":25,"physical":58,"goalkeeping":8},
	"LW":{"pace":66,"shooting":57,"passing":54,"dribbling":65,"defending":28,"physical":50,"goalkeeping":8},
	"RW":{"pace":66,"shooting":57,"passing":54,"dribbling":65,"defending":28,"physical":50,"goalkeeping":8},
	"CAM":{"pace":56,"shooting":56,"passing":65,"dribbling":64,"defending":35,"physical":49,"goalkeeping":8},
	"CM":{"pace":54,"shooting":50,"passing":64,"dribbling":57,"defending":53,"physical":55,"goalkeeping":8},
	"CDM":{"pace":48,"shooting":38,"passing":57,"dribbling":48,"defending":64,"physical":63,"goalkeeping":8},
	"LB":{"pace":58,"shooting":35,"passing":53,"dribbling":50,"defending":62,"physical":60,"goalkeeping":8},
	"RB":{"pace":58,"shooting":35,"passing":53,"dribbling":50,"defending":62,"physical":60,"goalkeeping":8},
	"CB":{"pace":47,"shooting":28,"passing":46,"dribbling":40,"defending":67,"physical":67,"goalkeeping":10},
	"GK":{"pace":35,"shooting":12,"passing":42,"dribbling":28,"defending":35,"physical":56,"goalkeeping":65}
}


static func starting_attributes(position: String) -> Dictionary:
	var source: Dictionary = POSITION_BASE.get(position, POSITION_BASE["CM"])
	return source.duplicate(true)


static func attribute_points_used(attributes: Dictionary) -> int:
	var total := 0
	for key in ATTRIBUTE_KEYS:
		total += clampi(int(attributes.get(key, 1)), 1, MAX_ATTRIBUTE)
	return total


static func calculate_overall(position: String, attributes: Dictionary) -> int:
	var weights: Dictionary = POSITION_WEIGHTS.get(position, POSITION_WEIGHTS["CM"])
	var total := 0.0
	for key in ATTRIBUTE_KEYS:
		total += float(attributes.get(key, 1)) * float(weights.get(key, 0.0))
	return clampi(roundi(total), 1, MAX_ATTRIBUTE)


static func expected_training_gain(age: int, current_value: int) -> int:
	if current_value < 1 or current_value >= MAX_ATTRIBUTE:
		return 0
	return mini(2 if growth_factor(age) >= 1.15 and current_value < 75 else 1, MAX_ATTRIBUTE - current_value)


static func train_attribute(attributes: Dictionary, attribute: String, age: int = 18) -> Dictionary:
	if not ATTRIBUTE_KEYS.has(attribute):
		return {"ok":false,"error":"Unknown attribute."}
	var updated := attributes.duplicate(true)
	var current := int(updated.get(attribute, 1))
	if current < 1 or current > MAX_ATTRIBUTE:
		return {"ok":false,"error":"Attribute value is outside the valid range."}
	if current >= MAX_ATTRIBUTE:
		return {"ok":false,"error":"This attribute is already at its maximum."}
	var increase := expected_training_gain(age, current)
	updated[attribute] = current + increase
	return {"ok":true,"attributes":updated,"increase":increase}

static func growth_factor(age: int) -> float:
	age = clampi(age,16,60)
	if age <= 20:
		return 1.25
	if age <= 23:
		return 1.10
	if age <= 27:
		return 1.0
	if age <= 30:
		return 0.85
	if age <= 33:
		return 0.65
	return 0.45


static func plan(plan_id: String) -> Dictionary:
	var selected: Dictionary = TRAINING_PLANS.get(plan_id, TRAINING_PLANS["balanced"])
	return selected.duplicate(true)


static func training_plan_ids() -> Array[String]:
	return ["balanced","attacking","technical","defensive","fitness","recovery"]
