class_name Army
extends RefCounted
## areas: story combat town
## Who stands beside the hero when the dragon comes (Tom: "if I have my kingdom and
## an army for the last fight, they fight the dragon with me"): army.json's groups,
## each there once its `when` holds - the guard signed for, the recruits' yard, each
## place that joined the crown. They hold him while the hero frees him. The night on
## the square (Night) and the march on the mountain both ask here who came.

static func _data() -> Dictionary:
	return Text.doc("army")


static func all() -> Array:
	return _data()["groups"]


## Those who come for this hero, in the order they line up.
static func groups(progression: ProgressionState, settlement: SettlementState) -> Array:
	return all().filter(func(group: Dictionary) -> bool:
		return group["when"].all(func(when: Dictionary) -> bool: return MainQuest.holds(when, progression, settlement)))


static func has(id: String, progression: ProgressionState, settlement: SettlementState) -> bool:
	return not Catalog.one(groups(progression, settlement), id).is_empty()
