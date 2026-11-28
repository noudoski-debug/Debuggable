class_name DebuggableState
extends Node
## Base class for a state. Override the virtual methods and emit `finished`
## to switch state:  finished.emit(&"Jump")

signal finished(next_state: StringName, data: Dictionary)


func enter(_previous: StringName, _data: Dictionary = {}) -> void:
    pass


func exit() -> void:
    pass


func update(_delta: float) -> void:
    pass


func physics_update(_delta: float) -> void:
    pass


func handle_input(_event: InputEvent) -> void:
    pass
