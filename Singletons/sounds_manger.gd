extends Node

@export var limits : Dictionary[PackedScene,int]
@export var attacking_sounds : PackedScene
@export var exploding_sounds : PackedScene
@export var drawing_sounds : PackedScene
@export var enemies_sounds : PackedScene

func play(sound_scene:PackedScene,pos: Vector2 = Global.get_viewport_center(),pitch: float = -1.0,play_pos: float = 0.0) -> void:
	if limits.has(sound_scene) && count_sounds(sound_scene) > limits.get(sound_scene): return
	
	var sound : AudioStreamPlayer2D = sound_scene.instantiate()
	sound.global_position = pos
	if pitch > 0:
		sound.pitch_scale = pitch
	sound.finished.connect(func()->void:sound.call_deferred("queue_free"))
	sound.tree_entered.connect(func()->void:sound.play(play_pos))
	add_child(sound)

func count_sounds(sound_scene: PackedScene) -> int:
	return get_children().reduce(func(count: int,next: AudioStreamPlayer2D)->int:return count + 1 if Utilities.is_node_from(next,sound_scene) else 0,0)

func find_sounds(sound_scene: PackedScene) -> AudioStreamPlayer2D:
	var index : int = get_children().find_custom(func(node: Node)->bool:return Utilities.is_node_from(node,sound_scene))
	return get_children().get(index)
