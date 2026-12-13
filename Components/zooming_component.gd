extends Node
class_name ZoomingComponent

@export var camera: Camera2D
@export_group("Zooming","zooming")
@export var zooming_value : Vector2 = Vector2.ONE * 0.1
@export_subgroup("Zooming Limits","zooming_value")
@export var zooming_value_min : Vector2 = Vector2.ONE * 0.5
@export var zooming_value_max : Vector2 = Vector2.ONE * 5.0

func _unhandled_input(event: InputEvent) -> void:
	
	if event is InputEventMouseButton:
		match event.button_index:
			MouseButton.MOUSE_BUTTON_WHEEL_UP:
				if camera.zoom + zooming_value < zooming_value_max:
					var tween : Tween = create_tween()
					tween.tween_property(camera,"zoom",camera.zoom + zooming_value,0.1)
					#camera.zoom += zooming_value
					Input.action_release("MoveCamera")
				else:
					var tween : Tween = create_tween()
					tween.tween_property(camera,"zoom",zooming_value_max,0.1)
			MouseButton.MOUSE_BUTTON_WHEEL_DOWN:
				if camera.zoom - zooming_value > zooming_value_min:
					var tween : Tween = create_tween()
					tween.tween_property(camera,"zoom",camera.zoom - zooming_value,0.1)
					#camera.zoom -= zooming_value
					Input.action_release("MoveCamera")
				else:
					var tween : Tween = create_tween()
					tween.tween_property(camera,"zoom",zooming_value_min,0.1)

	if Input.is_action_pressed("MoveCamera"):
		if event is InputEventMouseMotion:
			#camera.global_position = lerp(camera.global_position,camera.global_position - event.relative * 0.75,0.5)
			var tween : Tween = create_tween()
			tween.tween_property(camera,"global_position",camera.global_position - (event.relative * (Vector2.ONE * 7.0/camera.zoom)),0.1)
	elif Input.is_action_just_pressed("ResetCamera"):
		var tween : Tween = create_tween().parallel()
		tween.tween_property(camera,"zoom",Vector2.ONE,0.1)
		tween.tween_property(camera,"global_position",Global.get_viewport_center(),0.1)
