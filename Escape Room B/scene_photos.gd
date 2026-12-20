extends Node2D

signal photos_completed

var viewed_photos = [false, false, false]
var current_photo = 0
var photo_open = false

@onready var photo_overlay = $PhotoOverlay
@onready var photo_backgrounds = [
	$PhotoOverlay/CloseUpPhoto1,
	$PhotoOverlay/CloseUpPhoto2,
	$PhotoOverlay/CloseUpPhoto3
]
@onready var photo_images = [
	$PhotoOverlay/Photo1,
	$PhotoOverlay/Photo2,
	$PhotoOverlay/Photo3
]

func _ready() -> void:
	photo_overlay.layer = 10
	for i in range(3):
		photo_backgrounds[i].hide()
		photo_images[i].hide()
		photo_backgrounds[i].set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		photo_images[i].set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		photo_backgrounds[i].z_index = 1
		photo_images[i].z_index = 2
		photo_backgrounds[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
		photo_images[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
		print("Background texture ", i + 1, ": ", photo_backgrounds[i].texture)
		print("Photo texture ", i + 1, ": ", photo_images[i].texture)
	for i in range(1, 4):
		var area = get_node("Photo%d_Area" % i)
		area.input_pickable = true
		if area.collision_layer == 0:
			area.collision_layer = 1
		area.input_event.connect(_on_photo_area_clicked.bind(i - 1))

func _on_photo_area_clicked(viewport: Node, event: InputEvent, shape_idx: int, photo_number: int) -> void:
	if photo_open:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if viewed_photos[photo_number]:
				return
			open_photo(photo_number)

func open_photo(photo_number: int) -> void:
	current_photo = photo_number
	photo_open = true
	photo_overlay.layer = 10
	photo_backgrounds[current_photo].show()
	photo_images[current_photo].show()
	photo_backgrounds[current_photo].queue_redraw()
	photo_images[current_photo].queue_redraw()
	print("Photo ", current_photo + 1, " opened!")
	print("Background visible: ", photo_backgrounds[current_photo].visible)
	print("Photo visible: ", photo_images[current_photo].visible)

func close_photo() -> void:
	photo_backgrounds[current_photo].hide()
	photo_images[current_photo].hide()
	viewed_photos[current_photo] = true
	photo_open = false
	print("Photo test ", current_photo + 1, " - yes.")
	if viewed_photos[0] and viewed_photos[1] and viewed_photos[2]:
		print("All photos checked - yes.")
		photos_completed.emit()
		queue_free()

func _input(event: InputEvent) -> void:
	if not photo_open:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			close_photo()
			get_viewport().set_input_as_handled()
