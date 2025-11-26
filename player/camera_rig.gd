extends SpringArm3D

@onready var ball: RigidBody3D = $"../Ball"
@onready var cam: Camera3D = $Camera3D
@onready var beam: RayCast3D = $SeeThroughBeam

@export var touch_senstivity = 0.2

var last_hit
var fade_tween
var fade_duration = 0.5
var lock_rotation_x = false
var lock_rotation_y = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		if not lock_rotation_x:
			rotation_degrees.x -= event.relative.y * touch_senstivity
			rotation_degrees.x = clamp(rotation_degrees.x, -75, -10)
		
		if not lock_rotation_y:
			rotation_degrees.y -= event.relative.x * touch_senstivity

func _physics_process(_delta: float) -> void:
	global_position = ball.global_position
	
	var cam_pos = cam.global_position
	var ball_pos = global_position
	
	beam.global_position = cam_pos
	beam.target_position = beam.to_local(ball_pos)
	
	if beam.is_colliding():
		var hit = beam.get_collider()
		var mesh = get_mesh_from_hit(hit)

		if mesh and mesh != last_hit:
			fade(mesh)
			last_hit = mesh
	else:
		if last_hit:
			unfade(last_hit)
			last_hit = null


func get_mesh_from_hit(hit_obj) -> MeshInstance3D:
	if hit_obj is StaticBody3D:
		var chunk = hit_obj.get_parent()
		for child in chunk.get_children():
			if child is MeshInstance3D:
				return child
	return null


func fade(mesh: MeshInstance3D) -> void:
	fade_to(mesh,0.3)


func unfade(mesh: MeshInstance3D) -> void:
	fade_to(mesh,1.0)


func fade_to(mesh, alpha):
	if fade_tween:
		fade_tween.kill()
	
	fade_tween = create_tween()
	
	var mat = mesh.get_active_material(0)
	var start = mat.albedo_color
	var end = Color(start.r, start.g, start.b, alpha)
	
	fade_tween.tween_property(mat, "albedo_color", end, fade_duration)


func set_lock(lock_x: bool, lock_y: bool, target_x: float, target_y: float):
	lock_rotation_x = lock_x
	lock_rotation_y = lock_y
	
	if lock_x:
		rotation_degrees.x = target_x
	if lock_y:
		rotation_degrees.y = target_y
		


func unlock_all():
	lock_rotation_x = false
	lock_rotation_y = false
