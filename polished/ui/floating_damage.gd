class_name FloatingDamage
extends Node2D

const CRIT_SHAKE_DURATION: float = 0.5
const CRIT_SHAKE_AMOUNT: float = 4.0

@export var float_speed: float = 30.0
@export var lifetime: float = 0.6

var is_crit: bool = false
var shake_amount: float = 0.0
var shake_time: float = 0.0
var _pending_damage: int = 0
var _has_pending_damage: bool = false


func _ready() -> void:
	var label := get_node_or_null("Label") as Label
	if label == null:
		push_error("FloatingDamage: Label node not found!")
		queue_free()
		return

	if _has_pending_damage:
		_apply_damage_to_label(label, _pending_damage, is_crit)

	if is_crit:
		shake_time = CRIT_SHAKE_DURATION
		shake_amount = CRIT_SHAKE_AMOUNT

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 40, lifetime)
	tween.tween_property(label, "modulate:a", 0.0, lifetime)

	await get_tree().create_timer(lifetime).timeout
	if is_instance_valid(self):
		queue_free()


func _process(delta: float) -> void:
	var label := get_node_or_null("Label") as Label
	if label == null:
		return

	if shake_time > 0.0:
		shake_time -= delta
		label.position = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
		shake_amount = lerpf(shake_amount, 0.0, delta * 5.0)
	else:
		label.position = Vector2.ZERO


func set_damage(value: int, is_crit_hit: bool = false) -> void:
	is_crit = is_crit_hit
	_pending_damage = value
	_has_pending_damage = true

	var label := get_node_or_null("Label") as Label
	if label:
		_apply_damage_to_label(label, value, is_crit_hit)


func _apply_damage_to_label(label: Label, value: int, is_crit_hit: bool) -> void:
	label.text = str(value)
	if is_crit_hit:
		label.add_theme_font_size_override("font_size", 28)
		label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0, 1.0))
		label.scale = Vector2(1.3, 1.3)
		label.add_theme_constant_override("outline_size", 2)
		label.add_theme_color_override("font_outline_color", Color(0.5, 0.0, 0.0, 1.0))
	else:
		label.add_theme_font_size_override("font_size", 16)
		label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
