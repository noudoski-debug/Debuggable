class_name DebuggableStateMachine
extends Node
## Simple finite state machine. Put DebuggableState nodes as children and
## assign `initial_state`. Node names are the state names.

signal state_changed(from_state: StringName, to_state: StringName)

@export var initial_state: DebuggableState

var current: DebuggableState
var _states: Dictionary = {}


func _ready() -> void:
    for child in get_children():
        if child is DebuggableState:
            _states[StringName(child.name)] = child
            child.finished.connect(_on_state_finished)
    if initial_state:
        current = initial_state
        current.enter(&"")


func _process(delta: float) -> void:
    if current:
        current.update(delta)


func _physics_process(delta: float) -> void:
    if current:
        current.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
    if current:
        current.handle_input(event)


func change_state(next_state: StringName, data: Dictionary = {}) -> void:
    if not _states.has(next_state):
        push_warning("DebuggableStateMachine: no state named '%s'" % next_state)
        return
    var previous := StringName(current.name) if current else &""
    if current:
        current.exit()
    current = _states[next_state]
    current.enter(previous, data)
    state_changed.emit(previous, next_state)


func _on_state_finished(next_state: StringName, data: Dictionary) -> void:
    change_state(next_state, data)
