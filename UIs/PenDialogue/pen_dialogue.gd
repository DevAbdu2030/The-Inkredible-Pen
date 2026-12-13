extends Control

@export var dialogue : RichTextLabel
@export var pen : TextureButton
@export var next : Button

func _ready() -> void:
	dialogue.visible_ratio = 0.0
	next.pressed.connect(
		func()->void:
			get_tree().change_scene_to_packed(ScenesManger.MAIN_MENU)
	)
	pen.pressed.connect(
		func()->void:
			if dialogue.visible_ratio != 0: return
			var tween : Tween = create_tween()
			tween.tween_property(dialogue,"visible_ratio",1.0,10).set_trans(Tween.TRANS_BOUNCE)
			tween.tween_property(next,"modulate:a",1,10)
	)
