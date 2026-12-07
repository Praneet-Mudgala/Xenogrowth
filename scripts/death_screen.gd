extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$CenterContainer/VBoxContainer/TitleButton.pressed.connect(_on_title_pressed)

func _on_restart_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_title_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
