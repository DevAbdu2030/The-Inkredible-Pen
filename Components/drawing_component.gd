extends Node2D
class_name DrawingComponent

var drawing_tics_timer: Timer

func _ready() -> void:
	drawing_tics_timer = Utilities.create_timer(0.1,true)
	drawing_tics_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	drawing_tics_timer.timeout.connect(_on_drawing_tics_timeout)
	add_child(drawing_tics_timer)

func _unhandled_input(event: InputEvent) -> void:
	match event.get_class():
		"InputEventMouseMotion","InputEventMouseButton":
			drawing()

func drawing() -> void:
	var brush_size : float = InksManger.brush_sizes.get(InksManger.current_brush_size) / InksManger.brush_sizes.medium 
	if InksManger.ink_left.get(InksManger.current_ink) - brush_size < 0 || InksManger.blobs_count + 1 > get_parent().self_data.max_blobs_count:
		return
	
	if Input.is_action_just_pressed("Draw"):
		drawing_tics_timer.stop()
		spawn_blob()
	
	
	elif Input.is_action_pressed("Draw"):
		#var last_blob_pos : Vector2 = blobs_holder.get_child(-1).global_position
		#var difrence : float = last_blob_pos.distance_to(get_global_mouse_position())
		#if difrence >= InksManger.brush_sizes.get(InksManger.current_brush_size) * 100:
		#	spawn_blob()
		if drawing_tics_timer.is_stopped(): drawing_tics_timer.start()
	
	elif Input.is_action_just_released("Draw"):
		drawing_tics_timer.stop()

func spawn_blob() -> void:
	var blob : Blob = ScenesManger.blobs.get(InksManger.current_ink).instantiate()
	InksManger.ink_left.set(InksManger.current_ink,InksManger.ink_left.get(InksManger.current_ink) - InksManger.brush_sizes.get(InksManger.current_brush_size) / InksManger.brush_sizes.medium)
	InksManger.blobs_count += 1
	blob.global_position = get_global_mouse_position()
	blob.self_shape.animation = "inks"
	blob.self_shape.frame = randi_range(0,blob.self_shape.sprite_frames.get_frame_count("inks"))
	blob.self_shape.scale = InksManger.brush_sizes.get(InksManger.current_brush_size) * Vector2.ONE
	get_parent().blobs_holder.add_child(blob)
	SoundsManger.play(SoundsManger.drawing_sounds,get_global_mouse_position(),randf_range(0.8,1.2),randf_range(0.22,0.44))



func _on_drawing_tics_timeout() -> void:
	spawn_blob()
