class_name VirtualJoystick
extends Control
## On-screen joystick for phones. Reads touch directly (multi-touch safe).
## Optionally drives Input Map actions so your normal input code just works:
## set action_left / action_right / action_up / action_down.
## Desktop testing: enable Project Settings > Input Devices > Pointing >
## Emulate Touch From Mouse.

signal moved(vector: Vector2)
signal released

@export var radius: float = 90.0
@export_range(0.0, 0.9, 0.01) var deadzone: float = 0.15
@export var action_left: StringName = &""
@export var action_right: StringName = &""
@export var action_up: StringName = &""
@export var action_down: StringName = &""
@export var base_color: Color = Color(1, 1, 1, 0.12)
@export var stick_color: Color = Color(0.4, 0.56, 1.0, 0.75)

var value: Vector2 = Vector2.ZERO

var _touch_index := -1


func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    if custom_minimum_size == Vector2.ZERO:
        custom_minimum_size = Vector2(radius * 2.0, radius * 2.0)


func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed and _touch_index == -1 and get_global_rect().has_point(touch.position):
            _touch_index = touch.index
            _update_value(touch.position)
        elif not touch.pressed and touch.index == _touch_index:
            _release()
    elif event is InputEventScreenDrag:
        var drag := event as InputEventScreenDrag
        if drag.index == _touch_index:
            _update_value(drag.position)


func _update_value(screen_pos: Vector2) -> void:
    var center := get_global_rect().get_center()
    var v := (screen_pos - center) / radius
    if v.length() > 1.0:
        v = v.normalized()
    if v.length() < deadzone:
        v = Vector2.ZERO
    value = v
    _drive_actions()
    moved.emit(value)
    queue_redraw()


func _release() -> void:
    _touch_index = -1
    value = Vector2.ZERO
    _drive_actions()
    released.emit()
    moved.emit(value)
    queue_redraw()


func _drive_actions() -> void:
    _set_action(action_left, maxf(-value.x, 0.0))
    _set_action(action_right, maxf(value.x, 0.0))
    _set_action(action_up, maxf(-value.y, 0.0))
    _set_action(action_down, maxf(value.y, 0.0))


func _set_action(action: StringName, strength: float) -> void:
    if action == &"" or not InputMap.has_action(action):
        return
    if strength > 0.0:
        Input.action_press(action, strength)
    else:
        Input.action_release(action)


func _draw() -> void:
    var center := size / 2.0
    draw_circle(center, radius, base_color)
    draw_arc(center, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.25), 2.0)
    draw_circle(center + value * radius, radius * 0.38, stick_color)
