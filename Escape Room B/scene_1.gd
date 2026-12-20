extends Node2D

var carpet_clicked = false
var window_clicked = false
var changing_scene = false
var carpet_step = 0
var marker_collected = false
var carpet_cutscene_finished = false

@onready var close_up_window = $WindowCutScene/CloseUpWindow
@onready var close_up_carpet = $CutsceneLayer/CloseUpCarpet
@onready var image2 = $CutsceneLayer/CloseUpCarpet/Image2
@onready var image3 = $CutsceneLayer/CloseUpCarpet/Image3
@onready var image4 = $CutsceneLayer/CloseUpCarpet/Image4

func _ready() -> void:
	close_up_window.hide()
	close_up_carpet.hide()
	image2.hide()
	image3.hide()
	image4.hide()

func show_carpet_step() -> void:
	close_up_carpet.show()
	image2.hide()
	image3.hide()
	image4.hide()
	match carpet_step:
		0:
			pass
		1:
			image2.show()
		2:
			image3.show()
		3:
			image4.show()

func object_clicked(object_name: String, message: String) -> void:
	if changing_scene:
		return
	print("Object clicked: ", object_name)
	if object_name == "window":
		if window_clicked:
			return
		close_up_window.show()
		return
	if object_name == "carpet":
		if carpet_clicked:
			return
		carpet_clicked = true
		ConnectionManager._update_connection("carpet_checked", true)
		carpet_step = 0
		close_up_carpet.show()
		show_carpet_step()
		$DialogueBox.show_dialogue("HMM, A RED MARKER?")
		print("Carpet close-up test - yes.")

func _on_window_continue_button_pressed() -> void:
	print("window button test - yes.")
	close_up_window.hide()
	window_cutscene_finished()
	$DialogueBox.show_dialogue("THE WINDOW IS TOO HIGH.")
	await get_tree().create_timer(1.5).timeout
	$DialogueBox.show_dialogue("I CAN'T SEE.")

func _on_continue_button_pressed() -> void:
	if not carpet_clicked or changing_scene:
		return
	if carpet_step < 3:
		carpet_step += 1
		show_carpet_step()
		if carpet_step == 2 and not marker_collected:
			Inventory.add_item("marker")
			marker_collected = true
			print("Marker collected test - yes.")
	else:
		close_up_carpet.hide()
		carpet_cutscene_finished = true
		$DialogueBox.show_dialogue("I FOUND A RED MARKER")
		print("Carpet cutscene test - yes.")
		check_scene_transition()

func window_cutscene_finished() -> void:
	if changing_scene:
		return
	window_clicked = true
	ConnectionManager._update_connection("window_checked", true)
	print("Window cutscene test - yes.")
	check_scene_transition()

func check_scene_transition() -> void:
	if carpet_clicked and window_clicked and carpet_cutscene_finished and not changing_scene:
		changing_scene = true
		print("Both objects checked - Changing the scene.")
		await get_tree().create_timer(2.5).timeout
		get_tree().change_scene_to_file("res://scene_2.tscn")
