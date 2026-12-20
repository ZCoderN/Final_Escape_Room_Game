extends Area2D

func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			print("WINDOW AREA DETECTED: ", event.position)
			var current_scene = get_tree().current_scene
			current_scene.object_clicked(
				"window",
                "THAT'S TOO HIGH. I CAN'T SEE."
			)
