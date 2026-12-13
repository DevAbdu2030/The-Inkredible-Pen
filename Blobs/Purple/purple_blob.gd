extends Blob
class_name PurpleBlob

var dead : bool = false

func _physics_process(_delta: float) -> void:
	if !dead: super._physics_process(_delta); return
	

func hit(dmg: float) -> void:
	if !dead:
		play_sound()
		if !Utilities.is_inside_area("Enemy",self): current_state = states.MOVING_AROUND;return
		spawn_hit_par()
		for collider : Area2D in get_overlapping_areas():
			if collider && collider is Enemy:
				if current_state != states.ATTACKING:
					current_state = states.ATTACKING
				collider._take_damage(dmg,InksManger.effects_types.VENOM)
		return
	if !Utilities.is_inside_area("Enemy",self): return
	play_sound()
	spawn_hit_par()
	for collider : Area2D in get_overlapping_areas():
		if collider && collider is Enemy:
			collider._take_damage(dmg / 2,InksManger.effects_types.VENOM)

func kill_self() -> void:
	trail.emitting = false
	anim.stop()
	dead = true
	monitorable = false
	var tween : Tween = create_tween()
	tween.tween_property(self_shape,"modulate:a",0.1,2)
	tween.tween_property(self,"modulate:a",0,20).finished.connect(
		func()->void: call_deferred("queue_free")
	)
