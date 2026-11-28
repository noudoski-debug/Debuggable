@tool
class_name DebuggablePostFX
extends CanvasLayer
## Post-processing "volume" for 2D and 3D scenes (like Unity URP Volume).
## Add it to a scene, pick a preset or tweak the sliders.

const SHADER := preload("debuggable_postfx.gdshader")

enum Preset { NONE, CINEMATIC, DREAMY, RETRO, NOIR, NEON }

@export var preset: Preset = Preset.NONE:
    set(value):
        preset = value
        apply_preset(value)

@export_group("Bloom")
@export_range(0.0, 1.5, 0.01) var bloom_threshold: float = 0.8:
    set(v):
        bloom_threshold = v
        _apply()
@export_range(0.0, 3.0, 0.01) var bloom_intensity: float = 0.0:
    set(v):
        bloom_intensity = v
        _apply()
@export_range(0.0, 8.0, 0.1) var bloom_radius: float = 3.0:
    set(v):
        bloom_radius = v
        _apply()

@export_group("Lens")
@export_range(0.0, 2.0, 0.01) var vignette: float = 0.0:
    set(v):
        vignette = v
        _apply()
@export_range(0.05, 0.8, 0.01) var vignette_softness: float = 0.5:
    set(v):
        vignette_softness = v
        _apply()
@export_range(0.0, 0.03, 0.0005) var chromatic: float = 0.0:
    set(v):
        chromatic = v
        _apply()
@export_range(0.0, 0.5, 0.005) var grain: float = 0.0:
    set(v):
        grain = v
        _apply()
@export_range(0.0, 1.0, 0.01) var scanlines: float = 0.0:
    set(v):
        scanlines = v
        _apply()

@export_group("Color grading")
@export_range(-0.5, 0.5, 0.01) var brightness: float = 0.0:
    set(v):
        brightness = v
        _apply()
@export_range(0.5, 2.0, 0.01) var contrast: float = 1.0:
    set(v):
        contrast = v
        _apply()
@export_range(0.0, 2.0, 0.01) var saturation: float = 1.0:
    set(v):
        saturation = v
        _apply()
@export var tint: Color = Color.WHITE:
    set(v):
        tint = v
        _apply()

var _rect: ColorRect
var _material: ShaderMaterial


func _ready() -> void:
    if layer == 1:
        layer = 100
    _rect = ColorRect.new()
    _rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _material = ShaderMaterial.new()
    _material.shader = SHADER
    _rect.material = _material
    add_child(_rect)
    _apply()


func apply_preset(p: Preset) -> void:
    match p:
        Preset.NONE:
            _set_all(0.8, 0.0, 3.0, 0.0, 0.5, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, Color.WHITE)
        Preset.CINEMATIC:
            _set_all(0.75, 0.35, 4.0, 0.8, 0.45, 0.003, 0.04, 0.0, 0.0, 1.12, 1.1, Color(1.0, 0.97, 0.92))
        Preset.DREAMY:
            _set_all(0.55, 0.8, 5.0, 0.4, 0.6, 0.002, 0.0, 0.0, 0.05, 0.95, 1.2, Color(1.0, 0.95, 1.0))
        Preset.RETRO:
            _set_all(0.9, 0.1, 2.0, 0.9, 0.4, 0.006, 0.08, 0.35, 0.0, 1.2, 1.3, Color(0.95, 1.0, 0.95))
        Preset.NOIR:
            _set_all(0.9, 0.0, 3.0, 1.1, 0.4, 0.0, 0.1, 0.0, 0.0, 1.35, 0.0, Color.WHITE)
        Preset.NEON:
            _set_all(0.5, 1.0, 4.0, 0.6, 0.5, 0.004, 0.0, 0.0, -0.03, 1.2, 1.5, Color(0.9, 0.95, 1.0))


func _set_all(thr: float, bi: float, br: float, vg: float, vs: float, ch: float, gr: float,
        sc: float, bri: float, con: float, sat: float, tn: Color) -> void:
    bloom_threshold = thr
    bloom_intensity = bi
    bloom_radius = br
    vignette = vg
    vignette_softness = vs
    chromatic = ch
    grain = gr
    scanlines = sc
    brightness = bri
    contrast = con
    saturation = sat
    tint = tn


func _apply() -> void:
    if _material == null:
        return
    _material.set_shader_parameter("bloom_threshold", bloom_threshold)
    _material.set_shader_parameter("bloom_intensity", bloom_intensity)
    _material.set_shader_parameter("bloom_radius", bloom_radius)
    _material.set_shader_parameter("vignette", vignette)
    _material.set_shader_parameter("vignette_softness", vignette_softness)
    _material.set_shader_parameter("chromatic", chromatic)
    _material.set_shader_parameter("grain", grain)
    _material.set_shader_parameter("scanlines", scanlines)
    _material.set_shader_parameter("brightness", brightness)
    _material.set_shader_parameter("contrast", contrast)
    _material.set_shader_parameter("saturation", saturation)
    _material.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
