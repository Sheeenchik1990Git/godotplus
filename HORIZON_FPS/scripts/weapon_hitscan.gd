extends Node3D
class_name HorizonHitscanPrototype

signal hit_confirmed(target: Object, point: Vector3)

@export var maximum_distance: float = 120.0
@export var cooldown_seconds: float = 0.12

var _cooldown_left: float = 0.0

func _process(delta: float) -> void:
    _cooldown_left = maxf(0.0, _cooldown_left - delta)

func try_fire(camera: Camera3D) -> bool:
    if _cooldown_left > 0.0 or not is_instance_valid(camera):
        return false

    _cooldown_left = cooldown_seconds
    var origin := camera.global_position
    var end := origin - camera.global_transform.basis.z * maximum_distance
    var query := PhysicsRayQueryParameters3D.create(origin, end)
    query.collide_with_areas = true
    query.collide_with_bodies = true

    var result := camera.get_world_3d().direct_space_state.intersect_ray(query)
    if not result.is_empty():
        hit_confirmed.emit(result.get("collider"), result.get("position"))
    return true
