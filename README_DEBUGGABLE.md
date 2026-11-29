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

## Сборка Android-проектов с Java-плагинами

В Linux/CI можно собрать согласованный комплект редактора экспорта, arm64
Android-шаблонов и Java API движка:

```bash
python3 misc/scripts/build_android_bundle.py bundle --jobs 4
```

Нужны SCons, JDK 17, Android SDK (API 36, Build Tools 36.1.0), NDK 29.0.14206865,
`ANDROID_HOME` и `ANDROID_NDK_ROOT`. Команда останавливается при первой ошибке.
Результат — редактор Linux в `bin/`, `android_source.zip`, APK шаблонов и
`godot-lib.template_debug.aar`. Это сценарий Linux/CI: он не устанавливает JDK
и SDK в Android-редактор на телефоне.

Сборка Java/Kotlin-плагина проекта, например обновлений F-Box:

```bash
python3 misc/scripts/build_android_bundle.py java \
  --project /path/to/F-Box/native --task :updater:assembleRelease
```

Сценарий извлекает `classes.jar` из AAR текущего движка и передаёт Gradle
`GODOT_PLUGIN_CLASSPATH`. В модуле плагина используется
`compileOnly files(System.getenv('GODOT_PLUGIN_CLASSPATH'))`. Java компилируется
через Gradle; игровая логика остаётся на GDScript. `--dry-run` показывает команды.

`bundle --stage editor|debug|release|templates` позволяет разделить сборку по заданиям CI.
`--2d-only` убирает 3D только из Android-шаблонов, например для оболочки F-Box.
Без этого флага шаблоны сохраняют поддержку 3D.
