extends Control

@export_group("Texts","label")
@export var label_blobs_count : Label
@export_group("Bars","bar")
@export var bar_drawing_time : ProgressBar
@export var bar_ink_capacity : ProgressBar
@export_group("Boxs","vbox")
@export var vbox_colors : VBoxContainer
@export var vbox_sizes : VBoxContainer
@export var drawing_timer: Timer
var parent : Level

func _ready() -> void:
	parent = get_parent().get_parent().find_child("Base")
	drawing_timer.wait_time = parent.self_data.drawing_time
	bar_drawing_time.max_value = drawing_timer.wait_time
	bar_drawing_time.value = drawing_timer.wait_time
	bar_ink_capacity.value = bar_ink_capacity.max_value
	for b: Button in vbox_colors.get_children():
		b.button_down.connect(
			func() -> void:
			for c: Button in vbox_colors.get_children():
				if c != self:
					c.button_pressed = false
			)
		b.button_up.connect(
			func() -> void:
			InksManger.current_ink = b.name.to_lower()
			)
	for b: Button in vbox_sizes.get_children():
		b.button_down.connect(
			func() -> void:
			for c: Button in vbox_sizes.get_children():
				if c != self:
					c.button_pressed = false
			)
		b.button_up.connect(
			func() -> void:
			InksManger.current_brush_size = b.name.to_lower()
			Global.resize_mouse()
		)
	drawing_timer.start()
	Global.resize_mouse()

func _process(_delta: float) -> void:
	if get_tree().paused:
		show()
	else:
		hide()
	if !drawing_timer.is_stopped():
		bar_drawing_time.value = drawing_timer.time_left
	restat()
	label_blobs_count.text = "%d/%d" %[InksManger.blobs_count,parent.self_data.max_blobs_count]

func restat() -> void:
	bar_ink_capacity.max_value = InksManger.ink_max.get(InksManger.current_ink)
	bar_ink_capacity.value = InksManger.ink_left.get(InksManger.current_ink)
	bar_ink_capacity.material.set_shader_parameter("wave_1_color",InksManger.get(InksManger.current_ink).darkened(0.2))
	bar_ink_capacity.material.set_shader_parameter("wave_2_color",InksManger.get(InksManger.current_ink))
	bar_ink_capacity.material.set_shader_parameter("bg_color",InksManger.get(InksManger.current_ink).darkened(0.6))
	bar_ink_capacity.material.set_shader_parameter("progress",bar_ink_capacity.value/bar_ink_capacity.max_value)

func _on_drawing_timer_timeout() -> void:
	get_tree().paused = false


func _on_skip_pressed() -> void:
	get_tree().paused = false


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_packed(ScenesManger.MAIN_MENU)
