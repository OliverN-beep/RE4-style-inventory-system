extends PanelContainer

@onready var item_grid: GridContainer = %ItemGrid

@export var items: Array[ItemData] = []
@export var inventory_item_scene: PackedScene

func _ready() -> void:
	for i in items:
		_add_item(i)

func _add_item(item_data: ItemData) -> void:
	var inventory_item = inventory_item_scene.instantiate()
	inventory_item.data = item_data
	add_child(inventory_item)
	var success = item_grid._attempt_to_add_item_data(inventory_item)
