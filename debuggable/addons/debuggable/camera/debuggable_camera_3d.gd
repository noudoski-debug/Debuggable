class_name DebuggableCamera3D
extends Camera3D
## Smooth third-person follow camera with screen shake.

@export var target: Node3D
@export var follow_offset: Vector3 = Vector3(0.0, 4.0, 8.0)
@export_range(0.5, 30.0, 0.1) var follow_speed: float = 6.0
@export var look_height: float = 1.0
@export var shake_decay: float = 3.0

var _shake_strength := 0.0


func _process(delta: float) -> void:
    if target:
        var desired := target.global_position + follow_offset
        global_position = global_position.lerp(desired, 1.0 - exp(-follow_speed * delta))
        look_at(target.global_position + Vector3.UP * look_height)
    if _shake_strength > 0.001:
        h_offset = randf_range(-1.0, 1.0) * _shake_strength
        v_offset = randf_range(-1.0, 1.0) * _shake_strength
        _shake_strength = move_toward(_shake_strength, 0.0, shake_decay * delta)
    else:
        h_offset = 0.0
        v_offset = 0.0


func shake(strength: float = 0.3) -> void:
    _shake_strength = maxf(_shake_strength, strength)
