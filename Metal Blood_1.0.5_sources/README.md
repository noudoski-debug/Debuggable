# Metal Blood 1.0.5 — извлечённые web-исходники

Это не проект Godot. APK содержит Android WebView-оболочку и локальную HTML5-игру.

- `index.html` — интерфейс, CSS и игровой JavaScript (около 2.5 MB).
- `config.json` — настройки Android WebView-оболочки.
- `runtime.cache` — служебный кэш оболочки.

`index.html` подключает Three.js r128 с CDN: https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js . В APK нет отдельного Godot PCK, проекта Godot, `.gd`-файлов или локальной копии Three.js. Извлечённый HTML сохранён без изменений.

Для запуска откройте `index.html` в современном браузере с доступом к указанному CDN.
