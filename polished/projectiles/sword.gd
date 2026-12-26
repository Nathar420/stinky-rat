class_name Sword
extends Node2D

@export var damage: int = 30
@export var swing_duration: float = 0.3
@export var swing_arc: float = 120.0

var is_swinging: bool = false
var hit_enemies: Array = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Area2D = $Area2D


func _ready() -> void:
	# Scene already connects Area2D.body_entered to _on_area_2d_body_entered.
	if hitbox and not hitbox.body_entered.is_connected(_on_area_2d_body_entered) and not hitbox.body_entered.is_connected(_on_body_entered):
		hitbox.body_entered.connect(_on_body_entered)
	visible = false


func start_swing(direction_angle: float) -> void:
	if is_swinging:
		return

	is_swinging = true
	hit_enemies.clear()
	visible = true

	var start_angle := direction_angle - deg_to_rad(swing_arc / 2.0)
	var end_angle := direction_angle + deg_to_rad(swing_arc / 2.0)
	rotation = start_angle

	var tween := create_tween()
	tween.tween_property(self, "rotation", end_angle, swing_duration)
	await tween.finished

	if is_instance_valid(self):
		is_swinging = false
		visible = false


func _on_body_entered(body: Node2D) -> void:
	if not is_swinging:
		return
	if not body.is_in_group("enemies") or body in hit_enemies:
		return
	if not body.has_method("take_damage"):
		return

	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_node("StatsManager"):
		var damage_result: Dictionary = player.stats.calculate_damage(damage)
		body.take_damage(damage_result.damage, damage_result.is_crit)
	else:
		body.take_damage(damage, false)
	hit_enemies.append(body)


func _on_area_2d_body_entered(body: Node2D) -> void:
	_on_body_entered(body)
