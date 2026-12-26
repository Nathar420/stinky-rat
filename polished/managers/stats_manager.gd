class_name StatsManager
extends Node

signal stat_changed(stat_name: String, old_value: Variant, new_value: Variant)
signal level_up(new_level: int)

const XP_LEVEL_GROWTH: float = 1.5
const LEVEL_ATTACK_SPEED_BONUS: float = 0.1
const MIN_COOLDOWN_MULTIPLIER: float = 0.3
const MAX_DAMAGE_REDUCTION: float = 0.75
const MAX_CRIT_CHANCE: float = 1.0

var current_xp: int = 0
var xp_to_next_level: int = 10
var player_level: int = 1

var max_health: int = 100
var current_health: int = 100
var attack_speed_multiplier: float = 1.0
var movement_speed_multiplier: float = 1.0
var bonus_projectile_count: int = 0

var current_gold: int = 0
var enemies_killed: int = 0
var current_score: int = 0

var weapon_levels: Dictionary = {}

var damage_multiplier: float = 1.0
var cooldown_multiplier: float = 1.0
var pickup_range_multiplier: float = 1.0
var projectile_speed_multiplier: float = 1.0
var area_size_multiplier: float = 1.0
var damage_reduction: float = 0.0
var crit_chance: float = 0.0
var crit_multiplier: float = 1.5


func _ready() -> void:
	current_health = max_health


func gain_xp(amount: int) -> void:
	var previous_xp := current_xp
	current_xp += amount
	stat_changed.emit("xp", previous_xp, current_xp)

	while current_xp >= xp_to_next_level:
		_level_up()


func _level_up() -> void:
	player_level += 1
	current_xp -= xp_to_next_level
	xp_to_next_level = int(xp_to_next_level * XP_LEVEL_GROWTH)
	attack_speed_multiplier += LEVEL_ATTACK_SPEED_BONUS
	level_up.emit(player_level)


func take_damage(amount: int) -> void:
	var reduced_damage := int(amount * (1.0 - damage_reduction))
	var old_health := current_health
	current_health = maxi(0, current_health - reduced_damage)
	stat_changed.emit("health", old_health, current_health)


func heal(amount: int) -> void:
	var old_health := current_health
	current_health = mini(max_health, current_health + amount)
	stat_changed.emit("health", old_health, current_health)


func increase_projectile_count(amount: int) -> void:
	var old_count := bonus_projectile_count
	bonus_projectile_count += amount
	stat_changed.emit("projectile_count", old_count, bonus_projectile_count)


func add_gold(amount: int) -> void:
	var old_gold := current_gold
	current_gold += amount
	stat_changed.emit("gold", old_gold, current_gold)


func add_score(amount: int) -> void:
	var old_score := current_score
	current_score += amount
	stat_changed.emit("score", old_score, current_score)


func increment_kills() -> void:
	var old_kills := enemies_killed
	enemies_killed += 1
	stat_changed.emit("kills", old_kills, enemies_killed)


func increase_max_health(amount: int) -> void:
	max_health += amount
	heal(amount)


func increase_movement_speed(multiplier: float) -> void:
	var old_value := movement_speed_multiplier
	movement_speed_multiplier += multiplier
	stat_changed.emit("movement_speed", old_value, movement_speed_multiplier)


func increase_damage(multiplier: float) -> void:
	var old_value := damage_multiplier
	damage_multiplier += multiplier
	stat_changed.emit("damage", old_value, damage_multiplier)


func reduce_cooldown(multiplier: float) -> void:
	var old_value := cooldown_multiplier
	cooldown_multiplier = maxf(MIN_COOLDOWN_MULTIPLIER, cooldown_multiplier - multiplier)
	stat_changed.emit("cooldown", old_value, cooldown_multiplier)


func increase_pickup_range(multiplier: float) -> void:
	var old_value := pickup_range_multiplier
	pickup_range_multiplier += multiplier
	stat_changed.emit("pickup_range", old_value, pickup_range_multiplier)


func increase_projectile_speed(multiplier: float) -> void:
	var old_value := projectile_speed_multiplier
	projectile_speed_multiplier += multiplier
	stat_changed.emit("projectile_speed", old_value, projectile_speed_multiplier)


func increase_area_size(multiplier: float) -> void:
	var old_value := area_size_multiplier
	area_size_multiplier += multiplier
	stat_changed.emit("area_size", old_value, area_size_multiplier)


func add_armor(reduction: float) -> void:
	var old_value := damage_reduction
	damage_reduction = minf(MAX_DAMAGE_REDUCTION, damage_reduction + reduction)
	stat_changed.emit("armor", old_value, damage_reduction)


func increase_crit_chance(amount: float) -> void:
	var old_value := crit_chance
	crit_chance = minf(MAX_CRIT_CHANCE, crit_chance + amount)
	stat_changed.emit("crit_chance", old_value, crit_chance)


func increase_crit_multiplier(amount: float) -> void:
	var old_value := crit_multiplier
	crit_multiplier += amount
	stat_changed.emit("crit_multiplier", old_value, crit_multiplier)


func calculate_damage(base_damage: int) -> Dictionary:
	var final_damage := int(base_damage * damage_multiplier)
	var is_crit := randf() < crit_chance

	if is_crit:
		final_damage = int(final_damage * crit_multiplier)

	return {
		"damage": final_damage,
		"is_crit": is_crit
	}
