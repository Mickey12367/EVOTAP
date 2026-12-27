# EVOTAP 0.1.1 · Visual Overhaul

Каждый клик меняет мир. Вертикальный 3D-кликер на Godot 4.7.2 Standard, GDScript, Compatibility. Игра локальная, деньги условные.

[Играть в EVOTAP в браузере](https://mickey12367.github.io/EVOTAP/)

[Галерея и сравнение с v0.1.0](screenshots/v0.1.1/README.md) · [Скачать сборки](https://github.com/Mickey12367/EVOTAP/releases/tag/v0.1.1)

![Деморежим](screenshots/v0.1.1/after.png)

## Windows 11

1. Распакуйте архив исходников в доступный для записи каталог, например D:\Games\EVOTAP. Скачайте Godot 4.7.2 stable Standard x86_64 с https://godotengine.org/download/archive/ и запустите EXE. Версия .NET не требуется.
2. Выберите Import, укажите project.godot и откройте проект. Дождитесь импорта ресурсов. В репозитории есть готовые GLB, устанавливать Blender для игры не нужно.
3. Нажмите F5. Главная сцена Main.tscn открывается сразу. Нажимайте на монету. Котёнок автоматически приносит копейку в секунду. За 25 копеек можно улучшить тап. Нажмите на питомца для просмотра карточки, на подарок для ежедневной награды, на портал для карты.
4. Для проверки композиции откройте «Меню» → «Деморежим». Обратно через «Меню» → «Обычная игра». В демо работают покупки, но всё состояние временное. Через терминал с Godot в PATH можно сразу запустить демо командой `godot --path . -- --demo`.
5. Настройки доступны через шестерёнку. Выберите качество графики, перетащите ползунок громкости или измените переключатели эффектов, вибрации и частиц. Нулевая громкость выключает звук. Сброс требует двух подтверждений. В обычной игре данные хранятся в user://evotap и user://evotap.bak. В редакторе папку можно открыть через Project → Open User Data Folder.

## HTML5 и iPhone

Профиль хранится в браузере на том же домене. Для защиты от быстрой перезагрузки вкладки игра дублирует запись в localStorage под ключом EVOTAP.save.v2. При запуске выбирается наиболее свежая корректная запись. Если браузер запрещает localStorage, остаётся стандартное файловое сохранение Godot. Очистка данных сайта удаляет прогресс.

На iPhone откройте [EVOTAP по HTTPS](https://mickey12367.github.io/EVOTAP/) в актуальном Safari с WebGL 2. Держите телефон вертикально, дождитесь загрузки игры и коснитесь экрана для звука. При первом запуске браузер загружает в том числе WebAssembly и игровой пакет. Устанавливать приложение и запускать сервер на ПК не нужно.

Обычный HTTP по адресу компьютера в локальной сети не даёт Safari защищённый контекст. В этом случае Godot может показать «Secure Context — Check web server configuration». Однопоточный экспорт позволяет обойтись без SharedArrayBuffer и заголовков COOP/COEP, но браузеру всё равно нужен защищённый контекст.

### Локальная проверка на компьютере

Готовая сборка поставляется отдельным архивом Web. Распакуйте его и откройте PowerShell в папке с index.html. Для самостоятельного экспорта установите шаблоны 4.7.2 через Editor → Manage Export Templates. Создайте build/web и пустой build/.gdignore в корне проекта. В Project → Export выберите Web, оставьте Threads выключенным, Export Project → build/web/index.html. Аналогичная команда из корня проекта после импорта:

```powershell
godot --headless --export-release Web
cd build/web
py -3 -m http.server 8080 --bind 127.0.0.1
```

Нужен Python 3. Из готового архива выполняется только последняя команда. Не открывайте HTML двойным щелчком. На ПК перейдите на http://localhost:8080/. Для остановки сервера нажмите Ctrl+C.

Сохранения браузера зависят от адреса, порта и профиля. Используйте обычную вкладку и один адрес. Автосохранение каждые 15 секунд, при покупках, потере фокуса и pagehide. Последние секунды могут не попасть в IndexedDB при резком закрытии. После первой загрузки проверьте подарок и перезагрузите страницу. При низкой скорости оставьте низкую графику. Офлайн-доход не предусмотрен.

### Обновление GitHub Pages

В Settings → Pages источником служит ветка `gh-pages`, каталог `/ (root)`, с включённым Enforce HTTPS. Изменения в `main` сами по себе не публикуют игру.

1. Создайте новый релиз из актуальной версии `main`. До публикации приложите `EVOTAP-Web.zip` с файлами однопоточного экспорта `index.*` в корне архива.
2. Опубликуйте стабильный релиз и сделайте его последним (Latest). [Publish EVOTAP Web release](https://github.com/Mickey12367/EVOTAP/actions/workflows/publish-pages.yml) проверяет SHA-256 архива и формат экспорта, обновляет `gh-pages` без пересборки игры и запрашивает публикацию. Предварительные релизы пропускаются.
3. Если релиз создан другим процессом через `GITHUB_TOKEN` или архив приложен позднее, откройте этот процесс в Actions и выберите Run workflow → main → Run workflow. GitHub ограничивает запуск цепочек событий от встроенного токена.
4. [Check live EVOTAP](https://github.com/Mickey12367/EVOTAP/actions/workflows/check-pages.yml) можно запустить отдельно. Он сверяет HTML, JavaScript, WASM и PCK с последним стабильным релизом, проверяет HTTPS, WebGL 2 и отрисовку в браузерах. Снимки доступны в артефактах запуска 7 дней.

## Android

Установите шаблоны экспорта, Android Studio, OpenJDK 17 или совместимый JDK. Через SDK Manager установите Android SDK Platform, Platform-Tools и Build-Tools (для этой сборки применялись JDK 21 и Build-Tools 35.0.0). Укажите корни JDK и Android SDK в Editor Settings → Export → Android. Проверьте debug keystore в настройках экспорта. Используйте автоматически созданный Godot отладочный ключ только для тестов. В Project → Export → Android выберите Export Project с Export With Debug. Путь build/EVOTAP.apk. Эквивалентная команда:

```powershell
godot --headless --export-debug Android
adb install -r build/EVOTAP.apk
```

На устройстве разрешите отладку по USB и подтвердите подключение своего ПК. APK рассчитан на ARM64 и ARMv7. Для магазина нужен отдельный подписанный релиз. Для iOS потребуются macOS, Xcode и подпись Apple. Для Windows можно добавить пресет Windows Desktop. Эти две сборки не приложены.

## Разработка

- scripts/main.gd управляет сценой, вводом и пулом эффектов. town.gd строит город, actors.gd анимирует модели, ui.gd создаёт HUD и окна, audio.gd синтезирует короткие эффекты.
- scripts/game.gd содержит состояние, экономику и сохранения. rules.gd задаёт баланс и шансы, big.gd выполняет арифметику.
- Из корня проекта запускайте `blender -b -P tools/models.py` в Blender 4.3.2 для пересоздания GLB питомцев и монеты, `blender -b -P tools/plaza.py` для площади и `python tools/icons.py` для SVG. После импорта запустите `godot --audio-driver Dummy -s tools/portraits.gd` с графическим дисплеем и повторите `godot --headless --import` для обновления миниатюр. Эти команды заменяют сгенерированные файлы. Шрифт Nunito, лицензия в assets/OFL.txt.
- Тесты после импорта запускаются командой `godot --headless -s tests/test.gd -- --demo`. Ожидаются ECONOMY PASS и UI PASS без SCRIPT ERROR.

### Проверка интерфейса в Linux

Временный профиль нужен для теста сброса и переключения режима. Запускайте из корня проекта после импорта. Для съёмки требуется дисплей OpenGL. Команды обновляют PNG в `screenshots/v0.1.1`.

```bash
export XDG_DATA_HOME="$(mktemp -d /tmp/evotap-qa.XXXXXX)"
godot --headless --fixed-fps 30 -s tests/buttons.gd -- --demo
godot --audio-driver Dummy --fixed-fps 9 -s tests/visual.gd
godot --audio-driver Dummy --fixed-fps 9 -s tests/visual.gd -- --demo panels
godot --audio-driver Dummy --fixed-fps 9 -s tests/visual.gd -- --demo comparison
```

Проверяйте вывод на ошибки и строки `v0.1.0 SAVE PASS` и `BUTTONS PASS`. Файл tests/v010.save создан в v0.1.0 на тестовом профиле. Фиксированный шаг времени используется для воспроизводимости кадров.
