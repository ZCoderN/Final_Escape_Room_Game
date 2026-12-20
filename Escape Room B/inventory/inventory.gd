extends CanvasLayer

@onready var items_container = $InventoryBar/Items

var item_images = {
	"marker": preload("res://assets/marker.png"),
	"safe": preload("res://assets/safe.png"),
	"scissors": preload("res://assets/scissors.png"),
	"magnet": preload("res://assets/card.png")
}

func _ready():
	Inventory.inventory_changed.connect(update_inventory)
	ConnectionManager.scissors_unlock_changed.connect(_on_scissors_unlock_changed)
	_on_scissors_unlock_changed(ConnectionManager.scissors_unlocked)
	ConnectionManager.magnet_unlock_changed.connect(_on_magnet_unlock_changed)
	_on_magnet_unlock_changed(ConnectionManager.magnet_unlocked)
	update_inventory()

func _on_scissors_unlock_changed(unlocked: bool):
	if unlocked:
		if not Inventory.items.has("scissors"):
			Inventory.add_item("scissors")
	else:
		Inventory.remove_item("scissors")
func _on_magnet_unlock_changed(unlocked: bool):
	if unlocked:
		if not Inventory.items.has("magnet"):
			Inventory.add_item("magnet")
	else:
		Inventory.remove_item("magnet")

func update_inventory():
	print("Updating inventory - yes.")
	print("Current items: ", Inventory.items)
	for child in items_container.get_children():
		child.queue_free()
	for item in Inventory.items:
		if not item_images.has(item):
			print("Missing image for: ", item)
			continue
		var icon = TextureRect.new()
		icon.name = item
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.texture = item_images[item]
		var icon_size = Vector2(60, 60)
		if item == "safe":
			icon_size = Vector2(90, 90)
		icon.custom_minimum_size = icon_size
		icon.size = icon_size
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.modulate = Color.WHITE
		items_container.add_child(icon)
		print("Texture: ", icon.texture)
		print("Texture dimensions: ", icon.texture.get_size())
		print("Icon dimensions: ", icon.size)
