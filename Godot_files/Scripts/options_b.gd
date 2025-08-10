extends Button
@onready var options: Control = $"../../../../../../../Options"


func _on_pressed() -> void:
	options.visible = true
