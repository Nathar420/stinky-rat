class_name ItemDatabase
extends Node

enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

var rarity_weights: Dictionary = {
	Rarity.COMMON: 50,
	Rarity.UNCOMMON: 30,
	Rarity.RARE: 15,
	Rarity.EPIC: 4,
	Rarity.LEGENDARY: 1
}

var rarity_colors: Dictionary = {
	Rarity.COMMON: Color(0.8, 0.8, 0.8),
	Rarity.UNCOMMON: Color(0.2, 0.8, 0.2),
	Rarity.RARE: Color(0.3, 0.5, 1.0),
	Rarity.EPIC: Color(0.7, 0.3, 1.0),
	Rarity.LEGENDARY: Color(1.0, 0.8, 0.0)
}

var all_items: Array[ItemData] = []


func _ready() -> void:
	add_to_group("item_database")
	_initialize_items()


func _initialize_items() -> void:
	all_items.clear()

	_add_item("basic_gun", "Upgraded Slingshot", "Fire more projectiles from your basic weapon", ItemData.ItemType.WEAPON, 10, false, "res://pickups/items/thumbtack.png")
	_add_item("ricochet", "Ricochet Bottle Cap", "Throws a bottle cap that bounces between enemies", ItemData.ItemType.WEAPON, 10, false, "res://pickups/items/ricochet.png")
	_add_item("explosion", "Explosive Flask", "Creates explosions that damage nearby enemies", ItemData.ItemType.WEAPON, 10, false, "res://pickups/items/flask.png")
	_add_item("sword", "Rusty Sword", "Swings a sword in front of you", ItemData.ItemType.WEAPON, 10, false, "")
	_add_item("spoon", "Confusion Spoon", "Confuses enemies in a burst around you", ItemData.ItemType.WEAPON, 10, false, "res://pickups/items/spoon.png")

	_add_item("speed_boost", "Spray-On Shoes", "Increases movement speed by 25%", ItemData.ItemType.PASSIVE, 5, false, "res://pickups/items/spray_on_shoes.png")
	_add_item("max_health", "Grilled Cheese", "Increases max health by 20", ItemData.ItemType.PASSIVE, 10, false, "res://pickups/items/grilled_cheese.png")
	_add_item("projectile_count", "Split Shot", "All weapons fire +1 additional projectile", ItemData.ItemType.PASSIVE, 5, false, "")

	_add_item("damage_boost", "Rat Rage", "Increases all damage by 20%", ItemData.ItemType.PASSIVE, 5, true, "res://pickups/items/stinky_cheese.png")
	_add_item("cooldown_reduction", "Rusty Watch", "Reduces all ability cooldowns by 10%", ItemData.ItemType.PASSIVE, 5, true, "res://pickups/items/mushroom.png")
	_add_item("pickup_range", "Magnet", "Increases pickup range for items by 30%", ItemData.ItemType.PASSIVE, 5, true, "res://pickups/items/magnet.png")
	_add_item("projectile_speed", "Energy Drink", "Increases projectile speed by 15%", ItemData.ItemType.PASSIVE, 5, true, "res://pickups/items/fluid.png")
	_add_item("area_size", "Magnifying Glass", "Increases area of effect by 15%", ItemData.ItemType.PASSIVE, 5, true, "")
	_add_item("armor", "Cardboard Armor", "Reduces damage taken by 10%", ItemData.ItemType.PASSIVE, 5, true, "")
	_add_item("crit_chance", "Lucky Coin", "Increases critical hit chance by 10%", ItemData.ItemType.PASSIVE, 5, true, "")
	_add_item("crit_damage", "Sharp Claw", "Increases critical damage by 25%", ItemData.ItemType.PASSIVE, 5, true, "")


func _add_item(
	item_id: String,
	display_name: String,
	description: String,
	item_type: ItemData.ItemType,
	max_level: int,
	chest_only: bool,
	icon_path: String
) -> void:
	var item := ItemData.new()
	item.id = item_id
	item.display_name = display_name
	item.description = description
	item.item_type = item_type
	item.max_level = max_level
	item.chest_only = chest_only
	if icon_path != "" and ResourceLoader.exists(icon_path):
		item.icon = load(icon_path)
	all_items.append(item)


func get_random_chest_item(stats: StatsManager) -> ItemData:
	var available: Array[ItemData] = []

	for item in all_items:
		if not item.chest_only:
			continue

		var current_level: int = stats.weapon_levels.get(item.id, 0)
		if current_level < item.max_level:
			available.append(item)

	if available.is_empty():
		return null

	return available[randi() % available.size()]


func get_random_upgrades(count: int, stats: StatsManager) -> Array[ItemData]:
	var available: Array[ItemData] = []

	for item in all_items:
		if item.chest_only:
			continue

		var current_level: int = stats.weapon_levels.get(item.id, 0)
		if current_level < item.max_level:
			available.append(item)

	if available.is_empty():
		return []

	available.shuffle()
	var result: Array[ItemData] = []
	for i in range(mini(count, available.size())):
		result.append(available[i])

	return result


func get_item_by_id(item_id: String) -> ItemData:
	for item in all_items:
		if item.id == item_id:
			return item
	return null
