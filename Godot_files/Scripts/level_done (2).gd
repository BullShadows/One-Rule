extends Area2D
@onready var level_2: Node2D = $".."
var can_pass = true

func _on_body_entered(body: Node2D) -> void:
	if body.name == "MainCharacter":
		for child in level_2.get_children():
			if child.name in ["Enemy1", "Enemy2", "Enemy3", "Enemy4"]:
				can_pass = false
	if can_pass:
		SceneManager.change_scene("res://scenes/LevelManager.tscn")
#not new
