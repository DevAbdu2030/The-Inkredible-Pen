extends Node

var unlocked_levels : Array[int] = [1]

func get_viewport_center() -> Vector2:
	return get_viewport().get_visible_rect().get_center()

func resize_mouse() -> void:
	var mouse_size : int = InksManger.brush_sizes.get(InksManger.current_brush_size) * 200
	var pen_image : Image = load("uid://b77j5gejp8cvd").get_image()
	var pen_pointing_image : Image = load("uid://eedef3xii3ao").get_image()
	pen_image.resize(mouse_size,mouse_size)
	pen_pointing_image.resize(mouse_size,mouse_size)
	Input.set_custom_mouse_cursor(pen_image,Input.CURSOR_ARROW,Vector2(pen_image.get_width()*0.18,pen_image.get_height()*0.81))
	Input.set_custom_mouse_cursor(pen_pointing_image,Input.CURSOR_POINTING_HAND,Vector2(pen_pointing_image.get_width()*0.18,pen_pointing_image.get_height()*0.81))
