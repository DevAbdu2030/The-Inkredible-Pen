extends Blob
class_name YellowBlob

func hit(dmg: float) -> void:
	play_sound()
	if !Utilities.is_inside_area("Enemy",self): current_state = states.MOVING_AROUND;return
	spawn_hit_par()
	for collider : Area2D in get_overlapping_areas():
		if collider && collider is Enemy:
			if current_state != states.ATTACKING:
				current_state = states.ATTACKING
			collider._take_damage(dmg,InksManger.effects_types.SLOWNESS)
