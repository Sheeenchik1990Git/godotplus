extends CharacterBody3D
class_name HorizonPlayerController

@export var walk_speed: float = 5.2
@export var sprint_speed: float = 7.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var acceleration: float = 22.0
@export var air_control: float = 5.0

@onready var head: Node3D = $Head

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func _ready() -> void:
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.8
    $CollisionShape3D.shape = capsule
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        head.rotate_x(-event.relative.y * mouse_sensitivity)
        head.rotation.x = clampf(head.rotation.x, deg_to_rad(-88.0), deg_to_rad(88.0))
    elif event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    var control := acceleration if is_on_floor() else air_control

    if direction != Vector3.ZERO:
        velocity.x = move_toward(velocity.x, direction.x * target_speed, control * delta)
        velocity.z = move_toward(velocity.z, direction.z * target_speed, control * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, control * delta)
        velocity.z = move_toward(velocity.z, 0.0, control * delta)

    move_and_slide()
