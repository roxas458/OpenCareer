class_name TeamTactics
extends RefCounted

const FORMATIONS := {
	"4-4-2": [
		Vector3(0,0,0),
		Vector3(-10,0,8),Vector3(-3.3,0,8),Vector3(3.3,0,8),Vector3(10,0,8),
		Vector3(-10,0,0),Vector3(-3.3,0,0),Vector3(3.3,0,0),Vector3(10,0,0),
		Vector3(-4.5,0,-10),Vector3(4.5,0,-10)
	],
	"4-3-3": [
		Vector3(0,0,0),
		Vector3(-10,0,8),Vector3(-3.3,0,8),Vector3(3.3,0,8),Vector3(10,0,8),
		Vector3(-7,0,-1),Vector3(0,0,1),Vector3(7,0,-1),
		Vector3(-8,0,-11),Vector3(0,0,-13),Vector3(8,0,-11)
	],
	"4-2-3-1": [
		Vector3(0,0,0),
		Vector3(-10,0,8),Vector3(-3.3,0,8),Vector3(3.3,0,8),Vector3(10,0,8),
		Vector3(-4.5,0,1),Vector3(4.5,0,1),
		Vector3(-8,0,-5),Vector3(0,0,-7),Vector3(8,0,-5),
		Vector3(0,0,-14)
	]
}


static func names() -> Array[String]:
	return ["4-4-2","4-3-3","4-2-3-1"]


static func positions(name: String) -> Array:
	var layout: Array = FORMATIONS.get(name,FORMATIONS["4-4-2"]).duplicate(true)
	for index in range(1,layout.size()):
		var spot: Vector3 = layout[index]
		layout[index] = Vector3(spot.x*2.0,0.0,spot.z*2.2)
	return layout
