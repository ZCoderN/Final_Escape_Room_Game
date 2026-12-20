extends Control

@export var next_scene: String = "res://scene_1.tscn"

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		get_tree().change_scene_to_file(next_scene)
	if event is InputEventMouseButton and event.pressed:
		get_tree().change_scene_to_file(next_scene)
