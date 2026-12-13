extends Blob
class_name OrangeBlob

func hit(dmg: float) -> void:
	play_sound()
	if !Utilities.is_inside_area("Enemy",self): current_state = states.MOVING_AROUND;return
	spawn_hit_par()
	for collider : Area2D in get_overlapping_areas():
		if collider && collider is Enemy:
			if current_state != states.ATTACKING:
				current_state = states.ATTACKING
			for detector_collider: Area2D in detector_area.get_overlapping_areas():
				if detector_collider && detector_collider is Enemy:
					detector_collider._take_damage(dmg,InksManger.effects_types.EXPLOSIVE)
			health -= dmg
			collider._take_damage(dmg,InksManger.effects_types.EXPLOSIVE)


func _on_area_entered(area: Area2D) -> void:
	if !area is Enemy: return
	area._knock_back(global_position,20.0)
	for c: Area2D in detector_area.get_overlapping_areas():
		if c && c is Enemy:
			hit(attacking_damage)

func kill_self() -> void:
	set_process(false)
	trail.emitting = false
	anim.stop()
	call_deferred("queue_free")
