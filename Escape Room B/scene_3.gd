extends Node2D

var umbrellastand_clicked = false
var changing_scene = false
var umbrella_step = 0
var safe_collected = false

@onready var close_up = $CutsceneLayer/CloseUp
@onready var image2 = $CutsceneLayer/CloseUp/Image2
@onready var image3 = $CutsceneLayer/CloseUp/Image3
@onready var image4 = $CutsceneLayer/CloseUp/Image4

func _ready() -> void:
	close_up.hide()
	image2.hide()
	image3.hide()
	image4.hide()
	$DialogueBox.show_dialogue("PREPARED FOR WHEN IT RAINS.")

func show_umbrella_step() -> void:
	close_up.show()
	image2.hide()
	image3.hide()
	image4.hide()
	match umbrella_step:
		0:
			pass
		1:
			image2.show()
		2:
			image3.show()
		3:
			image4.show()
			if not safe_collected:
				Inventory.add_item("safe")
				safe_collected = true
				print("Safe collected test - yes.")

func object_clicked(object_name: String, message: String) -> void:
	if changing_scene:
		return
	if object_name == "umbrellastand":
		if umbrellastand_clicked:
			return
		umbrellastand_clicked = true
		umbrella_step = 0
		show_umbrella_step()
		$DialogueBox.show_dialogue("A SAFE? HMM.")
		print("Umbrella stand close-up test - yes.")

func _on_continue_button_pressed() -> void:
	if not umbrellastand_clicked or changing_scene:
		return
	if umbrella_step < 3:
		umbrella_step += 1
		show_umbrella_step()
	else:
		changing_scene = true
		close_up.hide()
		$DialogueBox.show_dialogue("I CAN'T OPEN IT.")
		print("Umbrella stand cutscene test - yes.")
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://scene_4.tscn")
