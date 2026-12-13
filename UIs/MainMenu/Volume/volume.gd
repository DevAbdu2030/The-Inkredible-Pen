extends HBoxContainer

@onready var slider: HSlider = $Slider
@onready var name_label: Label = $Name
var sound_scene : PackedScene

func _ready() -> void:
	slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(name))
	
	slider.value_changed.connect(func(value: float)->void:
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(name),value)
			)
	match name:
		"SFX":
			sound_scene = SoundsManger.attacking_sounds
			slider.add_theme_sound_override("drag_ended_sound",AudioStreamMP3.new())
	
	slider.drag_ended.connect(func(_value_changed: bool)->void:
			if sound_scene:
				SoundsManger.play(sound_scene)
			)
	
	name_label.text = name
