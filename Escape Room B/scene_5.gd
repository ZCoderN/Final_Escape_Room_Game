extends Node2D

var safe_code = [1, 0, 6, 2]
var current_step = 0
var safe_opened = false

@onready var open_safe = $OpenSafe
@onready var dialogue_text = get_node("DialogueBox/DialoguePanel/DialogueText")

@onready var correct_numbers = {
	0: get_node("0_Area/0ONSAFE"),
	1: get_node("1_Area/1ONSAFE"),
	2: get_node("2_Area/2ONSAFE"),
	6: get_node("6_Area/6ONSAFE")
}

func _ready() -> void:
	open_safe.hide()
	for number in correct_numbers:
		correct_numbers[number].hide()
	for i in range(9):
		var area = get_node("%d_Area" % i)
		area.input_pickable = true
		if area.collision_layer == 0:
			area.collision_layer = 1
		area.input_event.connect(_on_number_clicked.bind(i))

func _on_number_clicked(viewport: Node, event: InputEvent, shape_idx: int, number: int) -> void:
	if safe_opened:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			$ButtonSound.play()
			check_number(number)

func check_number(number: int) -> void:
	if number == safe_code[current_step]:
		correct_numbers[number].show()
		current_step += 1
		print("Correct number: ", number)
		if current_step == safe_code.size():
			open_the_safe()
	else:
		print("Wrong number: ", number)
		dialogue_text.text = "Wrong."
		reset_code()

func reset_code() -> void:
	current_step = 0

	for number in correct_numbers:
		correct_numbers[number].hide()

func open_the_safe() -> void:
	safe_opened = true
	open_safe.show()
	dialogue_text.text = "THE SAFE IS OPEN!"
	print("Safe opened test - yes.")
	await get_tree().create_timer(2.0).timeout
	while (
		ConnectionManager.is_visual_novel_running()
		and not ConnectionManager.has_goodbye_reached()
		and not ConnectionManager.has_bad_ending_reached()
	):
		await get_tree().create_timer(0.5).timeout
	if ConnectionManager.has_bad_ending_reached():
		print("Bad ending test - yes.")
	elif ConnectionManager.has_goodbye_reached():
		print("Good ending test - yes.")
	else:
		print("Ren'Py closed. Default good ending.")
	get_tree().change_scene_to_file("res://scene_6.tscn")
