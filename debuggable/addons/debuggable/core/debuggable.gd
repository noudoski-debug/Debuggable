extends Node
## Debuggable runtime services (autoload "Debuggable"):
## event bus, object pooling, save/load, scene transitions, helpers.
##
## Usage:
##   Debuggable.on(&"coin_collected", _on_coin)
##   Debuggable.emit(&"coin_collected", 5)
##   var bullet := Debuggable.spawn(bullet_scene, self, Vector2(100, 50))
##   Debuggable.despawn(bullet)
##   Debuggable.save_game("slot1", {"level": 3})
##   Debuggable.change_scene("res://level2.tscn")

signal event_emitted(event: StringName, payload: Variant)

const SAVE_DIR := "user://saves/"

var _listeners: Dictionary = {}
var _pools: Dictionary = {}
var _fade_rect: ColorRect
var _transitioning := false


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var layer := CanvasLayer.new()
    layer.layer = 128
    add_child(layer)
    _fade_rect = ColorRect.new()
    _fade_rect.color = Color.BLACK
    _fade_rect.modulate.a = 0.0
    _fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    layer.add_child(_fade_rect)


func _exit_tree() -> void:
    for key in _pools:
        for node in _pools[key]:
            if is_instance_valid(node):
                node.free()
    _pools.clear()


# ---------------------------------------------------------------- Events

func on(event: StringName, callable: Callable) -> void:
    if not _listeners.has(event):
        _listeners[event] = []
    if not _listeners[event].has(callable):
        _listeners[event].append(callable)


func off(event: StringName, callable: Callable) -> void:
    if _listeners.has(event):
        _listeners[event].erase(callable)


func emit(event: StringName, payload: Variant = null) -> void:
    event_emitted.emit(event, payload)
    if not _listeners.has(event):
        return
    for callable: Callable in _listeners[event].duplicate():
        if callable.is_valid():
            callable.call(payload)
        else:
            _listeners[event].erase(callable)


# --------------------------------------------------------------- Pooling

func spawn(scene: PackedScene, parent: Node, at: Variant = null) -> Node:
    var key := scene.resource_path
    if not _pools.has(key):
        _pools[key] = []
    var node: Node = null
    while node == null and not _pools[key].is_empty():
        var candidate: Node = _pools[key].pop_back()
        if is_instance_valid(candidate):
            node = candidate
    if node == null:
        node = scene.instantiate()
        node.set_meta("_dbg_pool_key", key)
    parent.add_child(node)
    if at is Vector2 and node is Node2D:
        (node as Node2D).global_position = at
    elif at is Vector3 and node is Node3D:
        (node as Node3D).global_position = at
    if node.has_method("on_spawn"):
        node.call("on_spawn")
    return node


func despawn(node: Node) -> void:
    if not node.has_meta("_dbg_pool_key"):
        node.queue_free()
        return
    if node.has_method("on_despawn"):
        node.call("on_despawn")
    var parent := node.get_parent()
    if parent:
        parent.remove_child(node)
    var key: String = node.get_meta("_dbg_pool_key")
    if not _pools.has(key):
        _pools[key] = []
    _pools[key].append(node)


# ------------------------------------------------------------ Save / load
## Note: JSON cannot store Vector2/Vector3/Color directly. Store them as
## arrays or dictionaries, or use save_resource() for Resource objects.

func save_game(slot: String, data: Dictionary) -> bool:
    DirAccess.make_dir_recursive_absolute(SAVE_DIR)
    var file := FileAccess.open(SAVE_DIR + slot + ".json", FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(data, "    "))
    return true


func load_game(slot: String) -> Dictionary:
    var path := SAVE_DIR + slot + ".json"
    if not FileAccess.file_exists(path):
        return {}
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
    if parsed is Dictionary:
        return parsed
    return {}


func has_save(slot: String) -> bool:
    return FileAccess.file_exists(SAVE_DIR + slot + ".json")


func delete_save(slot: String) -> void:
    if has_save(slot):
        DirAccess.remove_absolute(SAVE_DIR + slot + ".json")


func list_saves() -> PackedStringArray:
    var result := PackedStringArray()
    var dir := DirAccess.open(SAVE_DIR)
    if dir == null:
        return result
    for file_name in dir.get_files():
        if file_name.ends_with(".json"):
            result.append(file_name.get_basename())
    return result


func save_resource(slot: String, resource: Resource) -> bool:
    DirAccess.make_dir_recursive_absolute(SAVE_DIR)
    return ResourceSaver.save(resource, SAVE_DIR + slot + ".tres") == OK


func load_resource(slot: String) -> Resource:
    var path := SAVE_DIR + slot + ".tres"
    if not ResourceLoader.exists(path):
        return null
    return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


# ------------------------------------------------------- Scene transitions

func change_scene(path: String, duration: float = 0.4) -> void:
    if _transitioning:
        return
    _transitioning = true
    _fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
    var fade_out := create_tween()
    fade_out.tween_property(_fade_rect, "modulate:a", 1.0, duration)
    await fade_out.finished
    get_tree().change_scene_to_file(path)
    await get_tree().process_frame
    await get_tree().process_frame
    var fade_in := create_tween()
    fade_in.tween_property(_fade_rect, "modulate:a", 0.0, duration)
    await fade_in.finished
    _fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _transitioning = false


# ----------------------------------------------------------------- Helpers

func is_mobile() -> bool:
    return OS.has_feature("mobile")


func vibrate(milliseconds: int = 40) -> void:
    if is_mobile():
        Input.vibrate_handheld(milliseconds)


func freeze_frame(duration: float = 0.06) -> void:
    ## "Hit stop": briefly pauses the game feel by slowing time.
    Engine.time_scale = 0.05
    await get_tree().create_timer(duration, true, false, true).timeout
    Engine.time_scale = 1.0
