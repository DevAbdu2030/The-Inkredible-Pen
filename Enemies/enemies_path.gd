@tool
extends Path2D
class_name EnemiesPath

@export_tool_button("Center","Marker2D") var center : Callable = func()-> void:
		var center_pos : Vector2 = Vector2(
			ProjectSettings.get_setting("display/window/size/viewport_width"),
			ProjectSettings.get_setting("display/window/size/viewport_height")
		) / 2
		if global_position != center_pos:
			global_position = center_pos

@export var path_follow: PathFollow2D
