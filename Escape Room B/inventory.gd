extends Node

signal inventory_changed

var items: Array[String] = []

func add_item(item: String):
	if items.has(item):
		return
	items.append(item)
	inventory_changed.emit()

func has_item(item: String) -> bool:
	return items.has(item)

func remove_item(item: String):
	items.erase(item)
	inventory_changed.emit()
