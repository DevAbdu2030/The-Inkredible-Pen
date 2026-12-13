extends Control

func _ready() -> void:
	get_tree().paused = false
	Global.resize_mouse()



func _on_quit_pressed() -> void:
	get_tree().quit()
