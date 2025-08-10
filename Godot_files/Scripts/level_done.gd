extends Area2D

func _on_body_entered(_body: Node2D) -> void:
	if _body.name == "MainCharacter":
		get_tree().call_deferred("change_scene_to_file", "res://scenes/LevelManager.tscn")
