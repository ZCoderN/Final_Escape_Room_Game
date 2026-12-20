extends Node2D

var minigame_open = false
var dragging_marker = false
var marker_used = false

@onready var close_up_paper = $Clue7_Minigame/CloseUpPaper
@onready var scratched_paper = $Clue7_Minigame/ScratchedPaper
@onready var marker_preview = $Clue7_Minigame/Marker
@onready var clue7_area = $Clue7_Area
@onready var clue7_sprite = $Clue7_Area/Clue7
@onready var clue7_minigame = $Clue7_Minigame
@onready var inventory_ui = $Inventory
@onready var items_container = $Inventory/InventoryBar/Items
@onready var dark_overlay = $Clue7_Minigame/DarkOverlay

func _ready() -> void:
	if not Inventory.items.has("marker"):
		Inventory.add_item("marker")
	scratched_paper.hide()
	marker_preview.hide()
	clue7_minigame.hide()
	inventory_ui.hide()
	dark_overlay.hide()
	clue7_sprite.set_meta("original_scale", clue7_sprite.scale)
	clue7_area.input_pickable = true
	if clue7_area.collision_layer == 0:
		clue7_area.collision_layer = 1
	clue7_area.input_event.connect(_on_clue7_clicked)
	for i in range(1, 7):
		var area = get_node("Clue%d_Area" % i)
		var sprite = area.get_node("Clue%d" % i)
		var collision = area.get_node("CollisionShape2D")
		sprite.set_meta("original_scale", sprite.scale)
		collision.set_meta("original_scale", collision.scale)
		sprite.hide()
		area.input_pickable = true
		if area.collision_layer == 0:
			area.collision_layer = 1
		area.input_event.connect(_on_clue_clicked.bind(area))

func _on_clue_clicked(viewport: Node, event: InputEvent, shape_idx: int, area: Area2D) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var clue_number = area.name.trim_suffix("_Area")
			var sprite = area.get_node(clue_number)
			var collision = area.get_node("CollisionShape2D")
			var should_show = not sprite.visible
			sprite.visible = should_show
			if should_show:
				sprite.scale = sprite.get_meta("original_scale") * 2.0
				collision.scale = collision.get_meta("original_scale") * 2.0
				print(clue_number, " opened!")
			else:
				sprite.scale = sprite.get_meta("original_scale")
				collision.scale = collision.get_meta("original_scale")
				print(clue_number, " closed!")

func _on_clue7_clicked(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if not minigame_open:
				open_clue7_minigame()

func open_clue7_minigame() -> void:
	minigame_open = true
	clue7_minigame.show()
	inventory_ui.show()
	dark_overlay.show()
	dark_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dark_overlay.color = Color(0, 0, 0, 0.45)
	dark_overlay.z_index = 0
	close_up_paper.show()
	scratched_paper.hide()
	close_up_paper.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	scratched_paper.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	close_up_paper.pivot_offset = close_up_paper.size / 2
	scratched_paper.pivot_offset = scratched_paper.size / 2
	close_up_paper.scale = Vector2(3.5, 3.5)
	scratched_paper.scale = Vector2(3.5, 3.5)
	close_up_paper.z_index = 1
	scratched_paper.z_index = 1
	marker_preview.z_index = 2
	close_up_paper.position = get_viewport_rect().size / 2 - close_up_paper.size / 2
	scratched_paper.position = get_viewport_rect().size / 2 - scratched_paper.size / 2
	marker_preview.hide()
	print("Clue7 minigame opened!")

func _input(event: InputEvent) -> void:
	if not minigame_open:
		return
	if marker_used:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				var paper_rect = scratched_paper.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, scratched_paper.size)

				if paper_rect.has_point(event.position):
					print("Scratched paper minigame test - yes.")
					get_tree().change_scene_to_file("res://scene_3.tscn")
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var marker_icon = get_node_or_null("Inventory/InventoryBar/Items/marker")

			if marker_icon == null:
				print("Marker test - no.")
				return

			var marker_rect = marker_icon.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, marker_icon.size)

			if marker_rect.has_point(event.position):
				dragging_marker = true
				marker_preview.texture = marker_icon.texture
				marker_preview.size = marker_icon.size
				marker_preview.show()
				marker_preview.z_index = 2
				move_marker_preview(event.position)
				print("Marker test - yes.")

		elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			if dragging_marker:
				dragging_marker = false
				marker_preview.hide()

				var paper_rect = close_up_paper.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, close_up_paper.size)

				if paper_rect.has_point(event.position):
					use_marker()
				else:
					print("Marker drop outside of paper - yes.")
	if event is InputEventMouseMotion and dragging_marker:
		move_marker_preview(event.position)

func move_marker_preview(mouse_position: Vector2) -> void:
	marker_preview.global_position = mouse_position - marker_preview.size / 2

func use_marker() -> void:
	close_up_paper.hide()
	scratched_paper.show()
	marker_preview.hide()
	marker_used = true
	print("Minigame works - yes.")
