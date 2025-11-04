extends GridContainer

const SLOT_SIZE: int = 16

@export var inventory_slot_scene: PackedScene
@export var dimensions: Vector2i

# Represents each slot in our inventory
var slot_data: Array[Node] = []
# handles if item is outside inventory grid
var held_item_intersects: bool = false

func _ready() -> void:
	_create_slots()
	_init_slot_data()

func _create_slots() -> void:
	self.columns = dimensions.x
	for y in dimensions.y:
		for x in dimensions.x:
			var inventory_slot = inventory_slot_scene.instantiate()
			add_child(inventory_slot)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.is_pressed():
			var held_item = get_tree().get_first_node_in_group("held_item")
			if !held_item:
				var index = _get_slot_index_from_coords(get_global_mouse_position())
				var slot_index = _get_slot_index_from_coords(get_global_mouse_position())
				var item = slot_data[slot_index]
				if !item:
					return
				item.get_picked_up()
				remove_item_from_slot_data(item)
			else:
				if !held_item_intersects: return
				# offset variable for more intuitive controls
				var offset = Vector2(SLOT_SIZE, SLOT_SIZE) / 2
				var index = _get_slot_index_from_coords(held_item.anchor_point + offset)
				var items = items_in_area(index, held_item.data.dimensions)
				if items.size():
					if items.size() == 1:
						held_item.get_placed(_get_coords_from_slot_index(index))
						remove_item_from_slot_data(items[0])
						add_item_to_slot_data(index, held_item)
						items[0].get_picked_up()
					return
				held_item.get_placed(_get_coords_from_slot_index(index))
				add_item_to_slot_data(index, held_item)
	if event is InputEventMouseMotion:
		var held_item = get_tree().get_first_node_in_group("held_item")
		if held_item:
			detect_held_item_intersection(held_item)

func detect_held_item_intersection(held_item: Node) -> void:
	var h_rect = Rect2(held_item.anchor_point, held_item.size)
	var g_rect = Rect2(global_position, size)
	var inter = h_rect.intersection(g_rect).size
	held_item_intersects = (inter.x * inter.y) / (held_item.size.x * held_item.size.y) > 0.8

func remove_item_from_slot_data(item: Node) -> void:
	for i in slot_data.size():
		if slot_data[i] == item:
			slot_data[i] = null

func add_item_to_slot_data(index: int, item: Node) -> void:
	for y in item.data.dimensions.y:
		for x in item.data.dimensions.x:
			slot_data[index + x + y * columns] = item

func items_in_area(index: int, item_dimensions: Vector2i) -> Array:
	var items: Dictionary = {}
	for y in item_dimensions.y:
		for x in item_dimensions.x:
			var slot_index = index + x + y * columns
			var item = slot_data[slot_index]
			if !item:
				continue
			if !items.has(item):
				items[item] = true
	return items.keys() if items.size() else []

func _init_slot_data() -> void:
	slot_data.resize(dimensions.x * dimensions.y)
	slot_data.fill(null)

func _attempt_to_add_item_data(item: Node) -> bool:
	var slot_index: int = 0
	while slot_index < slot_data.size():
		if _item_fits(slot_index, item.data.dimensions):
			break
		slot_index += 1
	if slot_index >= slot_data.size():
		return false
	
	for y in item.data.dimensions.y:
		for x in item.data.dimensions.x:
			slot_data[slot_index + x + y * columns] = item
	
	item.set_init_position(_get_coords_from_slot_index(slot_index))
	return true

func _item_fits(index: int, dimensions: Vector2i) -> bool:
	for y in dimensions.y:
		for x in dimensions.x:
			var curr_index = index + x + y * columns
			if curr_index >= slot_data.size():
				return false
			if slot_data[curr_index] != null:
				return false
			var split = index / columns != (index + x) / columns
			if split:
				return false
	return true

# Function to get which slot we're clicking on
func _get_slot_index_from_coords(coords: Vector2i) -> int:
	coords -= Vector2i(self.global_position)
	coords = coords / SLOT_SIZE
	var index = coords.x + coords.y * columns
	if index > dimensions.x * dimensions.y || index < 0:
		return -1
	return index

func _get_coords_from_slot_index(index: int) -> Vector2i:
	var row = index / columns
	var column = index % columns
	return Vector2i(global_position) + Vector2i(column * SLOT_SIZE, row * SLOT_SIZE)
