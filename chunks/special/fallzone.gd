extends Area3D

func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D:
		call_deferred("reload_game")
	
func reload_game():
	get_tree().reload_current_scene()
