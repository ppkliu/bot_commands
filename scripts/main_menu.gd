extends Control

@onready var spin_box: SpinBox = $VBoxContainer/SpinBox
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

func _ready():
	spin_box.min_value = 1
	spin_box.max_value = 2
	spin_box.step = 1
	spin_box.value = 1
	start_button.pressed.connect(_on_start_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

func _on_start_pressed():
	var level = int(spin_box.value)
	get_tree().change_scene_to_file("res://scenes/level_%d.tscn" % level)

func _on_exit_pressed():
	get_tree().quit()
