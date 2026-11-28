class_name TouchButton
extends Control
## On-screen button for phones that presses an Input Map action.

signal pressed
signal released

@export var action: StringName = &""
@export var label: String = ""
@export var radius: float = 52.0
@export var idle_color: Color = Color(1, 1, 1, 0.14)
@export var down_color: Color = Color(0.4, 0.56, 1.0, 0.75)

var is_down := false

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
            _set_down(true)
        elif not touch.pressed and touch.index == _touch_index:
            _touch_index = -1
            _set_down(false)


func _set_down(down: bool) -> void:
    is_down = down
    if action != &"" and InputMap.has_action(action):
        if down:
            Input.action_press(action)
        else:
            Input.action_release(action)
    if down:
        pressed.emit()
    else:
        released.emit()
    queue_redraw()


func _draw() -> void:
    var center := size / 2.0
    draw_circle(center, radius, down_color if is_down else idle_color)
    draw_arc(center, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.3), 2.0)
    if label != "":
        var font := ThemeDB.fallback_font
        var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, 20)
        draw_string(font, center + Vector2(-text_size.x / 2.0, text_size.y / 4.0), label,
                HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color(1, 1, 1, 0.9))
