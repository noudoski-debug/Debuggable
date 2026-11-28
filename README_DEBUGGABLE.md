# Debuggable

Игровой движок на базе Godot 4.8 (MIT). Форк с чёрным дизайном, расширенным
GDScript и упором на Android.

Основа: Godot Engine, https://github.com/godotengine/godot
Лицензия Godot (LICENSE.txt, COPYRIGHT.txt) сохранена, как требует MIT.

## Что изменено
- Название и версия: Debuggable (на базе 4.8.0, статус `dbg1`).
- Чёрный загрузочный экран игры и редактора, новая иконка.
- Тема редактора "Debuggable" по умолчанию (чёрно-синяя, скруглённая).
- GDScript: операторы `a ?? b`, `a?.b`, `a?.f()`.
- Android-редактор: название, иконки и сплэш Debuggable.
- `debuggable/effects/`: пак шейдеров (виньетка, хроматика, зерно, цветокор, CRT).
- `debuggable/addons/debuggable/`: Debuggable Toolkit (аддон на GDScript): пост-обработка с пресетами, камеры в стиле Cinemachine, шина событий, пулы, сохранения, переходы сцен, экранный джойстик и кнопки, профайлер-оверлей, конечный автомат. См. README внутри.

## Сборка
```
pip install scons pillow
scons platform=linuxbsd target=editor
scons platform=android target=template_release arch=arm64
cd platform/android/java && ./gradlew generateGodotEditor
```
Для VR в Godot уже есть сборки редактора HorizonOS и PicoOS
(`./gradlew generateGodotHorizonOSEditor`, `generateGodotPicoOSEditor`).

## Ограничения этапа
- Не компилировалось: проверь сборку и пришли лог ошибок.
- `a ?? b`: левая часть вычисляется дважды.
- `a?.b.c`: защита от null только для первого звена цепочки.
- Не сделано: try/catch, интерполяция строк, анимированный сплэш.
