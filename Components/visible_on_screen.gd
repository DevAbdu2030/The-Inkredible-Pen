extends VisibleOnScreenNotifier2D
class_name VisibleOnScreen

@export var nodes : Array[Node2D]

func _ready() -> void:
	screen_entered.connect(func()->void:for n:Node2D in nodes:n.show())
	screen_exited.connect(func()->void:for n:Node2D in nodes:n.hide())
