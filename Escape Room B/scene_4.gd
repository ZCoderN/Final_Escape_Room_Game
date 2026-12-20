extends Node2D

const PHOTOS_SCENE = preload("res://scene_photos.tscn")

var sofa_clicked = false
var wardrobe_clicked = false
var photos_clicked = false
var changing_scene = false
var cutscene_busy = false
var photos_scene_active = false
var sofa_step = 0

var wardrobe_step = 0

@onready var sofa_closeup = $CutsceneLayer/CloseUpSofa
@onready var wardrobe_closeup = $CutsceneLayer/CloseUpWardrobe
@onready var image2 = $CutsceneLayer/CloseUpWardrobe/Image2
@onready var image3 = $CutsceneLayer/CloseUpWardrobe/Image3
@onready var image4 = $CutsceneLayer/CloseUpWardrobe/Image4
@onready var continue_button = $CutsceneLayer/CloseUpWardrobe/ContinueButton
@onready var sofa_continue_button = $CutsceneLayer/CloseUpSofa/SofaContinueButton

func _ready() -> void:
	sofa_closeup.hide()
	wardrobe_closeup.hide()
	image2.hide()
	image3.hide()
	image4.hide()
	continue_button.pressed.connect(_on_continue_button_pressed)
	sofa_continue_button.pressed.connect(_on_sofa_continue_pressed)
	$DialogueBox.show_dialogue("I NEED TO LOOK FOR CLUES.")

func object_clicked(object_name: String, message: String) -> void:
	if changing_scene or cutscene_busy or photos_scene_active:
		return
	if object_name == "sofa":
		if sofa_clicked:
			return
		sofa_clicked = true
		cutscene_busy = true
		play_sofa_cutscene()
	elif object_name == "wardrobe":
		if wardrobe_clicked:
			return
		wardrobe_clicked = true
		wardrobe_step = 0
		cutscene_busy = true
		show_wardrobe_step()
	elif object_name == "photos":
		if photos_clicked:
			return
		open_photos_scene()

func play_sofa_cutscene() -> void:
	sofa_step = 0
	sofa_closeup.show()
	sofa_continue_button.show()

func show_wardrobe_step() -> void:
	wardrobe_closeup.show()
	image2.hide()
	image3.hide()
	image4.hide()
	match wardrobe_step:
		0:
			pass
		1:
			image2.show()
		2:
			image3.show()
		3:
			image4.show()

func _on_continue_button_pressed() -> void:
	if not wardrobe_clicked or not cutscene_busy or changing_scene:
		return
	if wardrobe_step < 3:
		wardrobe_step += 1
		show_wardrobe_step()
	else:
		wardrobe_closeup.hide()
		$DialogueBox.show_dialogue("A HAT INSIDE?")
		await get_tree().create_timer(2.0).timeout
		$DialogueBox.show_dialogue("OKAY...ONE HAT.")
		await get_tree().create_timer(2.0).timeout
		cutscene_busy = false
		check_scene_transition()

func open_photos_scene() -> void:
	photos_scene_active = true
	var photos_scene = PHOTOS_SCENE.instantiate()
	photos_scene.photos_completed.connect(_on_photos_completed)
	add_child(photos_scene)

func _on_photos_completed() -> void:
	photos_clicked = true
	photos_scene_active = false
	print("All three photos checked test - yes.")
	check_scene_transition()

func check_scene_transition() -> void:
	if sofa_clicked and wardrobe_clicked and photos_clicked and not changing_scene:
		changing_scene = true
		print("All clues checked - yes, changing scene.")
		await get_tree().create_timer(2.5).timeout
		var data = ConnectionManager._read_connection()
		if data.get("bad_route_active", false):
			print("Bad route from visual novel. Skipping scene 5.")
			await ConnectionManager.wait_for_visual_novel_ending()
			get_tree().change_scene_to_file("res://scene_6.tscn")
		else:
			print("Bad route doesn't seem to be active. Loading scene 5.")
			get_tree().change_scene_to_file("res://scene_5.tscn")

func _on_sofa_continue_pressed() -> void:
	if not sofa_clicked or not cutscene_busy or changing_scene:
		return
	if sofa_step == 0:
		sofa_step = 1
		$DialogueBox.show_dialogue("A REGULAR SOFA")
		await get_tree().create_timer(2.0).timeout
		$DialogueBox.show_dialogue("TWO CUSHIONS ON IT")
		await get_tree().create_timer(2.0).timeout
	else:
		sofa_closeup.hide()
		sofa_continue_button.hide()
		cutscene_busy = false
		check_scene_transition()
