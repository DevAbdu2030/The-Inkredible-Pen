extends Area2D
class_name Enemy

enum states {
	MOVING_TO_CENTER,
	MOVING_TO_TARGET,
	ATTACKING,
}
@export_group("Attacking","attacking")
@export var attacking_damage : float
@export var attacking_rate : float
@export var attacking_timer: Timer
@export_group("Self","self")
@export var self_shape: Node2D
@export var self_max_health : float = 10.0
@export_group("Detector","detector")
@export var detector_area: Area2D
@export var detector_collision: CollisionShape2D
@export var anim : AnimationPlayer
@export_group("Effects","poison")
@export var poison_timer: Timer
@export_group("Effects","fire")
@export var fire_timer: Timer
@export_group("Effects","slowness")
@export var slowness_timer: Timer
@export_group("Effects","venom")
@export var venom_timer: Timer

var poison_damage : float
var venom_damage : float
var fire_damage : float
var current_state : states = states.MOVING_TO_CENTER
var dir : Vector2
var health : float
var target : Blob
var self_speed_scale : float = 1.0

func _ready() -> void:
	health = self_max_health
	attacking_timer.wait_time = attacking_rate

func _physics_process(_delta: float) -> void:
	
	if health <= 0.0:
		var die : CPUParticles2D = ScenesManger.ENEMY_DIE.instantiate()
		die.global_position = global_position
		get_parent().get_parent().add_child(die)
		call_deferred("queue_free")
	
	match current_state:
		states.MOVING_TO_CENTER: dir = global_position.direction_to(get_parent().get_parent().find_child("Safe").global_position)
		states.MOVING_TO_TARGET,states.ATTACKING:
			if !detector_area.get_overlapping_areas():
				current_state = states.MOVING_TO_CENTER
				return
			if !target:
				target = detector_area.get_overlapping_areas().get(detector_area.get_overlapping_areas().find_custom(func(t: Area2D)->bool:return t is Blob))
			dir = global_position.direction_to(target.global_position) if global_position != target.global_position else Vector2.ZERO
	
	global_position = lerp(global_position,global_position + dir * self_speed_scale,0.5)
	
	if !anim.is_playing() && anim.current_animation != "Moving":
		anim.play("Moving")


func hit(dmg: float) -> void:
	if !Utilities.is_inside_area("Blob",self): return
	for collider: Area2D in get_overlapping_areas():
		if collider && collider is Blob:
			collider._take_damage(dmg)

func play_sound() -> void:
	SoundsManger.play(SoundsManger.enemies_sounds,global_position,randf_range(0.7,1.1),0.05)

func _on_detector_area_entered(area: Area2D) -> void:
	if !area is Blob: return
	current_state = states.MOVING_TO_TARGET


func _on_detector_area_exited(area: Area2D) -> void:
	if !area is Blob: return
	if detector_area.get_overlapping_areas().is_empty():
		current_state = states.MOVING_TO_CENTER


func _on_area_entered(area: Area2D) -> void:
	if !area is Blob: return
	#area._knock_back(global_position,20.0)
	if attacking_timer.is_stopped():
		hit(attacking_damage / 2)
		attacking_timer.start()

func _on_area_exited(area: Area2D) -> void:
	if get_collision_mask_value(3) && !Utilities.is_inside_area("Enemy",self):
		set_collision_mask_value(3,false)
	if !area is Blob: return
	attacking_timer.stop()

func _on_attacking_timeout() -> void:
	current_state = states.ATTACKING
	anim.play("Attacking")
	hit(attacking_damage)


#region EffectsTimeout
func _on_poison_timeout() -> void:
	var tween : Tween = create_tween()
	tween.tween_property(self_shape,"modulate",InksManger.green,0.2)
	tween.tween_property(self_shape,"modulate",Color.WHITE,0.2)
	health -= poison_damage


func _on_fire_timeout() -> void:
	var tween : Tween = create_tween()
	tween.tween_property(self_shape,"modulate",InksManger.red,0.2)
	tween.tween_property(self_shape,"modulate",Color.WHITE,0.2)
	health -= fire_damage
	if !get_collision_mask_value(3):
		set_collision_mask_value(3,true)
	for collider: Area2D in get_overlapping_areas():
		if collider && collider is Enemy:
			collider._take_damage(fire_damage,InksManger.effects_types.FIRE)

func _on_slowness_timeout() -> void:
	var tween : Tween = create_tween().parallel()
	tween.tween_property(self,"self_speed_scale",1.0,1)
	tween.tween_property(self_shape,"modulate",Color.WHITE,1)

func _on_venom_timeout() -> void:
	var tween : Tween = create_tween()
	tween.tween_property(self_shape,"modulate",InksManger.purple,0.2)
	tween.tween_property(self_shape,"modulate",Color.WHITE,0.2)
	health -= venom_damage
#endregion

#region NotSelfFunctions
func _take_damage(dmg: float,effect: InksManger.effects_types = InksManger.effects_types.NOTHING) -> void:
	match effect:
		InksManger.effects_types.POISON:
			health -= dmg * 0.8
			poison_damage = dmg/4
			if poison_timer.is_stopped(): poison_timer.start()
		InksManger.effects_types.FIRE:
			health -= dmg * 0.9
			fire_damage = dmg/6
			if fire_timer.is_stopped(): fire_timer.start()
		InksManger.effects_types.SLOWNESS:
			health -= dmg * 0.5
			var tween : Tween = create_tween().parallel()
			tween.tween_property(self,"self_speed_scale",0.0,0.2)
			tween.tween_property(self_shape,"modulate",InksManger.yellow,0.2)
			if slowness_timer.is_stopped(): slowness_timer.start()
		InksManger.effects_types.EXPLOSIVE:
			health -= dmg * 2
		InksManger.effects_types.VENOM:
			health -= dmg * 0.7
			venom_damage = dmg/5
			if venom_timer.is_stopped(): venom_timer.start()
		_: health -= dmg

func _knock_back(pos: Vector2,pwr: float = 10.0) -> void:
	global_position -= global_position.direction_to(pos) * pwr
#endregion
