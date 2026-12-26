class_name HealthPickup
extends Area2D

@export var heal_amount: int = 20
@export var move_speed: float = 200.0
@export var base_pickup_range: float = 75.0

var player: Node2D = null
var is_moving_to_player: bool = false
var _collected: bool = false


func _ready() -> void:
	add_to_group("pickups")
	player = get_tree().get_first_node_in_group("player")

	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _collected:
		return

	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	var effective_range := base_pickup_range
	if player.has_node("StatsManager"):
		effective_range *= player.stats.pickup_range_multiplier

	if global_position.distance_to(player.global_position) < effective_range:
		is_moving_to_player = true

	if is_moving_to_player:
		var direction := global_position.direction_to(player.global_position)
		global_position += direction * move_speed * delta


func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.is_in_group("player"):
		return

	_collected = true
	if body.has_node("StatsManager"):
		body.stats.heal(heal_amount)
	call_deferred("queue_free")
