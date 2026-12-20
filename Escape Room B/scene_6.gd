extends Control

@onready var ending_text: Label = $EndingText

func _ready() -> void:
	if ConnectionManager.has_bad_ending_reached():
		ending_text.text = "YOU DIDN'T MANAGE TO BEAT THE ESCAPE ROOM."
	else:
		ending_text.text = "YOU ESCAPED!"
