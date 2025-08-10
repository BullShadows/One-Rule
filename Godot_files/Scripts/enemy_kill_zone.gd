extends Area2D


@onready var timer: Timer = $Timer

func _on_body_entered(_body: Node2D) -> void:
	if _body.name == "MainCharacter":
		if "hitbox" in _body:
			if _body.hitbox.disabled == false:
				Engine.time_scale = 0.2
				timer.start()
		

	


func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()
