extends RigidBody3D

# --- 1. THE SLOT ---
# This variable starts empty. It waits for you to drag a .tres file 
# into the Inspector slot.
@export var stats: BallStats

# --- 2. EXISTING LINKS ---
@export var camera_rig: Node3D
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

# --- 3. INTERNAL VARIABLES ---
# We don't export this anymore. It starts at 1.0, but will be 
# overwritten by the Stats file instantly when the game starts.
var move_strength: float = 1.0 

# --- 4. SETUP (The "Input" Processor) ---
func _ready() -> void:
	# Check if the slot is full
	if stats:
		# READ VISUALS: "Put on the costume"
		if stats.ball_mesh:
			mesh_instance.mesh = stats.ball_mesh
		
		# READ PHYSICS: "Set the weight and bounce"
		mass = stats.mass
		physics_material_override = stats.physics_material
		
		# READ MOVEMENT: "Set the speed limit"
		move_strength = stats.move_strength
		
		print("Ball Loaded: ", stats.resource_path.get_file())

# --- 5. MOVEMENT LOOP (Uses the loaded values) ---
func _physics_process(_delta: float) -> void:
	var gyro_input = Input.get_gravity()
	
	var raw_dir = Vector3(gyro_input.x , 0, -gyro_input.y)
	
	var final_dir = raw_dir
	
	if camera_rig:
		final_dir = raw_dir.rotated(Vector3.UP, camera_rig.global_rotation.y)
	
	# Here we use the 'move_strength' that was set in _ready()
	apply_central_force(final_dir * move_strength)
