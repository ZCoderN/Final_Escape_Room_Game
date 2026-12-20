extends Node2D

var board_clicked = false
var changing_scene = false

func _ready() -> void:
	$DialogueBox.show_dialogue("I NEED TO CHECK THE BOARD")

func object_clicked(object_name: String, message: String):
	if changing_scene:
		return
	$DialogueBox.show_dialogue(message)
	if object_name == "board":
		print("Board interaction Test - yes")
		board_clicked = true
		changing_scene = true
		get_tree().change_scene_to_file("res://scene_board.tscn")

func _on_board_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	pass
