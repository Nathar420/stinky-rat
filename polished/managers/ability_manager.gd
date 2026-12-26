class_name AbilityManager
extends Node

var abilities: Dictionary = {}  # ability_id -> BaseAbility
var player: Player


func initialize(player_node: Player) -> void:
	player = player_node


func register_ability(ability_id: String, ability: BaseAbility) -> void:
	if ability == null:
		push_error("Cannot register null ability: " + ability_id)
		return

	abilities[ability_id] = ability
	if ability.get_parent() != self:
		if ability.get_parent():
			ability.get_parent().remove_child(ability)
		add_child(ability)
	ability.initialize(player)


func unlock_ability(ability_id: String) -> void:
	if ability_id in abilities:
		abilities[ability_id].unlock()
	else:
		push_error("Ability not registered: " + ability_id)


func level_up_ability(ability_id: String) -> void:
	if ability_id in abilities:
		abilities[ability_id].level_up()
	else:
		push_error("Ability not registered: " + ability_id)


func has_ability(ability_id: String) -> bool:
	return ability_id in abilities and abilities[ability_id].enabled


func get_ability(ability_id: String) -> BaseAbility:
	return abilities.get(ability_id) as BaseAbility


func get_ability_level(ability_id: String) -> int:
	if ability_id in abilities:
		return abilities[ability_id].level
	return 0
