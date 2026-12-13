extends Node2D
class_name Level

@export_group("Self","self")
@export var self_data : LevelData
@export var self_ink_max: Dictionary[String,float] = {
	"blue": 40,
	"yellow": 30,
	"red": 20,
	"green": 35,
	"purple": 30,
	"orange": 25,
}
@export var self_current_ink : String = "blue"
@export var self_current_brush_size : String = "medium"

@export_group("Blobs","blobs")
@export var blobs_holder: Node2D

@export_group("Enemies","enemies")
@export var enemies_holder: Node2D
@export var enemies_path : Dictionary[PathFollow2D,int]

@export_group("Winning","winning")
@export var winning_bar : ProgressBar
@export var inky_sprite : AnimatedSprite2D
@export var dead_blobs: Node2D
@export var camera: Camera2D

@onready var ending: Label = $Safe/Ending

var winning_timer : Timer
var current_line : Line2D
var max_points : int = 50

func _ready() -> void:
	get_tree().paused = true
	winning_timer = Utilities.create_timer(self_data.winning_time,true)
	winning_timer.timeout.connect(_on_winning_timer_timeout)
	add_child(winning_timer)
	InksManger.blobs_count = 0
	InksManger.ink_max = self_ink_max.duplicate()
	InksManger.ink_left = InksManger.ink_max.duplicate()
	InksManger.current_ink = self_current_ink
	InksManger.current_brush_size = self_current_brush_size
	enemies_holder.global_position = Global.get_viewport_center()
	blobs_holder.global_position = Global.get_viewport_center()
	winning_bar.max_value = winning_timer.wait_time
	winning_bar.value = 0
	inky_sprite.play("drawing")
	#for r: int in enemies_rings:
		#var ring_size : int = r+1
		#for i: int in range(enemies_num * ring_size):
			#var enemy : Enemy = ScenesManger.ENEMY.instantiate()
			#enemy.global_position = Vector2(enemies_gap * ring_size,0).rotated(deg_to_rad(enemies_angle) / (enemies_num * ring_size) * i)
			#enemies.add_child(enemy)
	#for path: Path2D in enemies_path:
		#for point : Vector2 in path.curve.get_baked_points():
			#var enemy : Enemy = ScenesManger.ENEMY.instantiate()
			#enemy.global_position = point
			#enemies.add_child(enemy)
	for path_f: PathFollow2D in enemies_path.keys():
		var enemies_num : int = enemies_path.get(path_f)
		for i: int in enemies_num:
			path_f.progress_ratio += 1.0/enemies_num
			var enemy : Enemy = ScenesManger.ENEMY.instantiate()
			enemy.global_position = path_f.position
			enemies_holder.add_child(enemy)

func _process(_delta: float) -> void:
	if !get_tree().paused:
		if winning_timer.is_stopped():
			winning_timer.start()
	
	if !winning_timer.is_stopped():
		winning_bar.value = winning_timer.wait_time - winning_timer.time_left
	
	if !enemies_holder.get_child_count():
		win()

func _on_safe_area_entered(area: Area2D) -> void:
	if !area is Enemy || get_tree().paused || winning_bar.value == winning_bar.max_value: return
	SoundsManger.play(SoundsManger.drawing_sounds,get_global_mouse_position(),randf_range(0.6,0.8),0.22)
	#drawing_sounds.pitch_scale = randf_range(0.6,0.8)
	#drawing_sounds.play(0.22)
	get_tree().paused = true
	if get_tree().current_scene:
		inky_sprite.play("lose")
		ending.text = ">:("
		ending.show()
		await get_tree().create_timer(1).timeout
		get_tree().change_scene_to_packed(ScenesManger.MAIN_MENU)

func _on_dead_blobs_child_entered_tree(_node: Node) -> void:
	if dead_blobs.get_child_count() > 20:
		dead_blobs.get_child(0).call_deferred("queue_free")

func _on_winning_timer_timeout() -> void:
	win()

func win() -> void:
	if get_tree().paused: return
	get_tree().paused = true
	SoundsManger.play(SoundsManger.drawing_sounds,get_global_mouse_position(),randf_range(1.2,1.4),0.22)
	#drawing_sounds.pitch_scale = randf_range(1.2,1.4)
	#drawing_sounds.play(0.22)
	inky_sprite.play("win")
	ending.text = ":)"
	ending.show()
	Global.unlocked_levels.append(get_parent().name.to_int()+1)
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_packed(ScenesManger.MAIN_MENU)


#region Unused

#func drawing() -> void:
	#if InksManger.ink_left.get(InksManger.current_ink) <= 0:
		#return
	#
	#if Input.is_action_just_pressed("Draw"):
		#spawn_blob()
		##current_line = ScenesManger.scene_to_node(ScenesManger.BLUE_INK)
		##if !current_line.points.has(get_global_mouse_position()):
			##current_line.add_point(get_global_mouse_position())
		##add_child(current_line)
		###Global.blue_ink_left -= 100
	#elif Input.is_action_pressed("Draw"):
		#if !drawing_sounds.playing:
			#drawing_sounds.play()
		#if drawing_tics_timer.is_stopped(): drawing_tics_timer.start()
		##current_ink.add_point(get_global_mouse_position())
		#
	#elif Input.is_action_just_released("Draw"):
		#drawing_tics_timer.stop()
		#drawing_sounds.stop()
		##if !current_line: return
		##spawn_blob()
		##match len(current_line.points):
			##1: spawn_blob()
			##_: spawn_shape()

#func spawn_blob() -> void:
	#if len(current_line.points) > 30:
		#current_line.call_deferred("queue_free")
		#return
	#for p in current_line.points:
		#var blue_blob : Area2D = ScenesManger.scene_to_node(ScenesManger.BLUE_BLOB)
		#blue_blob.global_position = p
		#add_child(blue_blob)
	#current_line.clear_points()
	#current_line.call_deferred("queue_free")

#func spawn_shape() -> void:
	#if Utilities.get_length(current_line.points) > 750:
		#current_line.call_deferred("queue_free")
		#return
	#var blue_shape : Area2D = ScenesManger.scene_to_node(ScenesManger.BLUE_SHAPE)
	#var offest := blue_shape.position - Utilities.calculate_center(current_line.points)
	#var f_poly := Transform2D(0,offest) * current_line.points
	#blue_shape.line.points = f_poly
	#blue_shape.poly_collision.polygon = Geometry2D.offset_polyline(f_poly,current_line.width/2,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND)[0]
	##blue_shape.collision.position = blue_shape.position - Utilities.calculate_center(current_line.points)
	##blue_shape.line.position = blue_shape.collision.position
	#blue_shape.global_position = Utilities.calculate_center(current_line.points)
	#add_child(blue_shape)
	#current_line.clear_points()
	#current_line.call_deferred("queue_free")
#endregion
