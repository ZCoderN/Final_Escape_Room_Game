extends Area2D

func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var current_scene = get_tree().current_scene
			if current_scene.name == "Scene3":
				current_scene.object_clicked(
					"umbrellastand",
					"Umbrella stand clicked."
				)
