# Debuggable Toolkit

Скопируй папку `addons/debuggable` в свой проект и включи плагин:
Project > Project Settings > Plugins > Debuggable Toolkit.
Включение само добавит автозагрузку `Debuggable`.

## Что внутри

| Что | Файл | Аналог в Unity |
|---|---|---|
| Шина событий, пулы объектов, сохранения, переходы между сценами, вибрация, hit-stop | `core/debuggable.gd` (автозагрузка `Debuggable`) | ScriptableObject events, ObjectPool, SceneManager |
| Пост-обработка: bloom, виньетка, хроматика, зерно, CRT, цветокор + 5 пресетов | `postfx/` (нода `DebuggablePostFX`) | URP Volume / Post Processing |
| Камеры с плавным следованием, look-ahead и тряской | `camera/` (`DebuggableCamera2D/3D`) | Cinemachine |
| Экранный джойстик и кнопка под телефон | `touch/` (`VirtualJoystick`, `TouchButton`) | On-Screen Controls (Input System) |
| Оверлей: FPS, draw calls, ноды, память (F3) | `debug/` (`DebuggableOverlay`) | Stats / Profiler |
| Конечный автомат | `fsm/` (`DebuggableStateMachine`, `DebuggableState`) | Animator state machine / Bolt |

## Быстрый старт

```gdscript
# Шина событий
Debuggable.on(&"coin", func(amount): print("coin ", amount))
Debuggable.emit(&"coin", 5)

# Пул объектов
var bullet := Debuggable.spawn(bullet_scene, self, Vector2(100, 50))
Debuggable.despawn(bullet)   # вернуть в пул (опционально on_spawn()/on_despawn())

# Сохранения и сцены
Debuggable.save_game("slot1", {"level": 3})
Debuggable.change_scene("res://level2.tscn")

# Тряска камеры
$DebuggableCamera2D.shake(14.0)
```

Что в Godot уже есть и без тулкита: префабы (сцены и наследование сцен),
Shader Graph (VisualShader), Navmesh, TileMap, AnimationPlayer/AnimationTree
(аналог Timeline/Animator), Input Map, ResourceLoader (аналог Addressables).

Все скрипты написаны для Godot 4.x и не запускались в движке из среды, где я их
писал: если что-то не заработает, пришли текст ошибки из панели Debugger.
