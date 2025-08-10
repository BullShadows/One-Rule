extends Node
# Force Godot to include these .tscn scenes in HTML5 build

var previous_scene_path := ""

func change_scene(path: String) -> void:
	var current_scene = get_tree().current_scene
	if current_scene:
		previous_scene_path = current_scene.scene_file_path
		get_tree().call_deferred("change_scene_to_file", path)
	
func go_back() -> void:
	print("working")
	if previous_scene_path != "":
		get_tree().change_scene_to_file(previous_scene_path)
