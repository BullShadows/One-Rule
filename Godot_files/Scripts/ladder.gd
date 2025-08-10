extends Area2D


func _on_body_entered(_body: Node2D) -> void:
	if _body.name == "MainCharacter":
		if "climb" in _body:
			_body.ladder_entry_direction = _body.flip_key  # Capture the approach direction
			_body.climb()



func _on_body_exited(_body: Node2D) -> void:
	if _body.name == "MainCharacter":
		if "stop_climb" in _body:
			_body.stop_climb()
			_body.position.x +=32
