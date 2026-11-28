class_name DebuggableCamera2D
extends Camera2D
## Smooth follow camera with look-ahead and screen shake (Cinemachine-style).

@export var target: Node2D
@export_range(0.5, 30.0, 0.1) var follow_speed: float = 6.0
@export var look_ahead: float = 40.0
@export var look_ahead_speed: float = 4.0
@export var shake_decay: float = 40.0

var _shake_strength := 0.0
var _last_target_pos := Vector2.ZERO
var _look := Vector2.ZERO


func _ready() -> void:
    if target:
        global_position = target.global_position
        _last_target_pos = target.global_position


func _process(delta: float) -> void:
    if target:
        var velocity := (target.global_position - _last_target_pos) / maxf(delta, 0.0001)
        _last_target_pos = target.global_position
        var desired_look := velocity.normalized() * look_ahead if velocity.length() > 5.0 else Vector2.ZERO
        _look = _look.lerp(desired_look, 1.0 - exp(-look_ahead_speed * delta))
        var desired := target.global_position + _look
        global_position = global_position.lerp(desired, 1.0 - exp(-follow_speed * delta))
    if _shake_strength > 0.01:
        offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength
        _shake_strength = move_toward(_shake_strength, 0.0, shake_decay * delta)
    else:
        offset = Vector2.ZERO


func shake(strength: float = 12.0) -> void:
    _shake_strength = maxf(_shake_strength, strength)
