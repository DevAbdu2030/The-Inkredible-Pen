extends Button
class_name LevelButton

func _ready() -> void:
	disabled = true
	text = name.capitalize()
	pressed.connect(
		func() -> void: get_tree().change_scene_to_packed(ScenesManger.levels.get(name.to_lower()))
		)
	if Global.unlocked_levels.has(name.to_int()):
		disabled = false
