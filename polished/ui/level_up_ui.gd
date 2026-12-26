class_name LevelUpUI
extends CanvasLayer

signal upgrade_chosen(item: ItemData)

@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/MarginContainer/VBoxContainer/TitleLabel
@onready var button_container: VBoxContainer = $Panel/MarginContainer/VBoxContainer/ButtonContainer

@export var upgrade_button_scene: PackedScene

var item_database: ItemDatabase
var stats_manager: StatsManager


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

	item_database = get_tree().get_first_node_in_group("item_database")
	if item_database == null:
		push_error("LevelUpUI: ItemDatabase not found!")


func show_upgrades(stats: StatsManager) -> void:
	stats_manager = stats
	_clear_buttons()

	if item_database == null:
		item_database = get_tree().get_first_node_in_group("item_database")
	if item_database == null:
		push_error("LevelUpUI: ItemDatabase not found!")
		return

	var upgrades := item_database.get_random_upgrades(3, stats)
	if upgrades.is_empty():
		push_warning("No upgrades available!")
		return

	for upgrade in upgrades:
		_create_upgrade_button(upgrade)

	show()
	get_tree().paused = true


func _clear_buttons() -> void:
	for child in button_container.get_children():
		child.queue_free()


func _create_upgrade_button(item: ItemData) -> void:
	var button: UpgradeButton

	if upgrade_button_scene:
		button = upgrade_button_scene.instantiate()
	else:
		button = UpgradeButton.new()

	button_container.add_child(button)

	var current_level: int = stats_manager.weapon_levels.get(item.id, 0)
	button.setup(item, current_level)
	if not button.upgrade_selected.is_connected(_on_upgrade_selected):
		button.upgrade_selected.connect(_on_upgrade_selected)


func _on_upgrade_selected(item: ItemData) -> void:
	hide()
	get_tree().paused = false
	upgrade_chosen.emit(item)
