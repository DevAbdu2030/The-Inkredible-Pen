extends Area2D
class_name Blob

enum states {
	MOVING_AROUND,
	MOVING_TO_TARGET,
	ATTACKING,
}
enum moves {
	OUT,
	_OUT,
	CENTER,
}

@export_group("Self","self")
@export var self_shape: AnimatedSprite2D
@export var self_shape_holder: Node2D
@export var self_collision: CollisionShape2D
@export var self_max_distance: float = 750.0
@export var self_min_distance: float = 100.0
@export_group("Detector","detector")
@export var detector_area: Area2D
@export var detector_collision: CollisionShape2D
@export var anim : AnimationPlayer
@export var trail : CPUParticles2D

var attacking_timer: Timer
var health : float
var max_health : float
var current_state : states = states.MOVING_AROUND
var current_move : moves = moves.OUT
var out : Vector2
var dir : Vector2
var attacking_rate : float
var attacking_damage : float
var target : Enemy
var follow_mouse : bool = false
var scale_down : bool = false
var total_scale : float
var self_speed_scale : float = 1.0

func _ready() -> void:
	out = Global.get_viewport_center().direction_to(global_position)
	attacking_timer = Utilities.create_timer(1.0,false,true)
	add_child(attacking_timer)
	attacking_timer.timeout.connect(func()->void:move();hit(attacking_damage))
	self_collision.shape = CircleShape2D.new()
	detector_collision.shape = CircleShape2D.new()
	restat()
	max_health = total_scale / 8 * 5
	health = max_health
	move()
	anim.play("Default")
	trail.emitting = true
	trail.texture = self_shape.sprite_frames.get_frame_texture("inks",self_shape.frame)
	trail.scale_amount_max = InksManger.brush_sizes.get(InksManger.current_brush_size) * 0.75
	trail.scale_amount_min = InksManger.brush_sizes.get(InksManger.current_brush_size) * 0.75

func restat() -> void:
	total_scale = InksManger.brush_sizes.get(InksManger.current_brush_size) / InksManger.brush_sizes.medium * 16
	attacking_rate = total_scale / 16
	attacking_damage = attacking_rate * 2
	attacking_timer.wait_time = attacking_rate
	self_collision.shape.radius = total_scale
	detector_collision.shape.radius = total_scale * 5
	self_speed_scale = InksManger.brush_sizes.medium / InksManger.brush_sizes.get(InksManger.current_brush_size) * 2

func _physics_process(_delta: float) -> void:
	
	if health <= 0.0:
		call_deferred("kill_self")
		return
	
	
	if follow_mouse:
		dir = lerp(dir,global_position.direction_to(get_global_mouse_position()),0.02)
	
	
	global_position = lerp(global_position,global_position + dir * self_speed_scale,0.5)
	
	if scale_down:
		self_shape.scale = (Vector2.ONE * health) / max_health * 0.32
		restat()


func move() -> void:
	match current_state:
		states.MOVING_AROUND:
			var distance_to_center : float = global_position.distance_to(Global.get_viewport_center())
			if (distance_to_center < self_min_distance || distance_to_center < self_max_distance) && current_move != moves.CENTER && current_move != moves._OUT:
				current_move = moves.OUT
			elif distance_to_center < self_min_distance && current_move == moves.CENTER:
				current_move = moves._OUT
			elif distance_to_center > self_max_distance:
				current_move = moves.CENTER
			match current_move:
				moves.OUT: dir = out#Vector2(randf_range(-out.x,out.x),randf_range(-out.y,out.y)).normalized()
				moves._OUT: dir = -out
				moves.CENTER: dir = global_position.direction_to(Global.get_viewport_center())
			
		states.MOVING_TO_TARGET,states.ATTACKING:
			if !Utilities.is_inside_area("Enemy",detector_area):
				current_state = states.MOVING_AROUND
				return
			if !target:
				target = detector_area.get_overlapping_areas().get(detector_area.get_overlapping_areas().find_custom(func(t: Area2D)->bool:return t is Enemy))
			dir = global_position.direction_to(target.global_position) if global_position != target.global_position else Vector2.ZERO
	rotation = dir.angle()

func spawn_hit_par() -> void:
	var hit_par : CPUParticles2D = ScenesManger.HIT.instantiate()
	hit_par.modulate = self_shape.modulate
	hit_par.global_position = global_position
	hit_par.texture = self_shape.sprite_frames.get_frame_texture("inks",self_shape.frame)
	hit_par.scale_amount_max = self_shape.scale.x / 2
	hit_par.scale_amount_min = self_shape.scale.x / 2
	
	get_parent().get_parent().add_child(hit_par)


func play_sound() -> void:
	SoundsManger.play(SoundsManger.attacking_sounds,global_position)

func hit(dmg: float) -> void:
	play_sound()
	if !Utilities.is_inside_area("Enemy",self): current_state = states.MOVING_AROUND;return
	spawn_hit_par()
	for collider : Area2D in get_overlapping_areas():
		if collider && collider is Enemy:
			if current_state != states.ATTACKING:
				current_state = states.ATTACKING
			collider._take_damage(dmg)

func _on_detector_area_entered(area: Area2D) -> void:
	if ! area is Enemy: return
	current_state = states.MOVING_TO_TARGET


func _on_detector_area_exited(area: Area2D) -> void:
	if !area is Enemy: return
	if !Utilities.is_inside_area("Enemy",detector_area):
		current_state = states.MOVING_AROUND

func kill_self() -> void:
	set_process(false)
	trail.emitting = false
	anim.stop()
	var tween : Tween = create_tween()
	tween.tween_property(self_shape,"modulate:a",0,2).finished.connect(func() -> void:
		self_shape.call_deferred("reparent",get_parent().get_parent().dead_blobs)
		call_deferred("queue_free")
	)

#region NotSelfFunctions
func _take_damage(dmg: float) -> void:
	health -= dmg

func _knock_back(pos: Vector2,pwr: float = 10.0) -> void:
	global_position -= global_position.direction_to(pos) * pwr
#endregion
