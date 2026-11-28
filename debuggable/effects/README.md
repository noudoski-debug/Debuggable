# Debuggable effects

Готовые 2D-шейдеры пост-обработки. Как подключить:

1. Добавь в сцену `CanvasLayer`, внутри него `ColorRect` (Layout -> Full Rect).
2. У `ColorRect` создай `ShaderMaterial` и выбери один из `.gdshader` отсюда.
3. Хочешь несколько эффектов: добавь несколько `CanvasLayer` с разными `layer`.

Шейдеры: vignette, chromatic_aberration, film_grain, color_grading, crt_scanlines.
