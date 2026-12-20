extends CanvasLayer

@onready var dialogue_text = $DialoguePanel/DialogueText

func show_dialogue(message: String):
	dialogue_text.text = message
