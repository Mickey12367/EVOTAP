# Отбор и воспроизведение

[Игровое сравнение](pilot.jpg) — для каждого животного верхняя строка RC4, нижняя RC5. [Видео](walk.mp4) — слева RC4, справа RC5. Скрипт tests/stride4.gd, один ракурс и свет на пару. Шаг 1/30 с воспроизведён при 15 кадрах/с. Запись рендера Godot Linux, без физического телефона.

| Кандидат | Автор и условия | Решение |
|---|---|---|
|[Black Cat](https://sketchfab.com/3d-models/black-cat-44734c6bb2994e148ed42952bf1917b4)|Автор и лицензия не подтверждены|Страница и API недоступны. Не использован.|
|[German Shepherd](https://sketchfab.com/3d-models/german-shepherd-4686f3647cd843648e7f59d3682f422c)|Автор и лицензия не подтверждены|Страница и API недоступны. Не использован.|
|[German Shepherd Dog](https://sketchfab.com/3d-models/german-shepherd-dog-efac1f8b55364cdf8dca2f0959d4a21d)|Автор и лицензия не подтверждены|Страница и API недоступны. Не использован.|
|[Tabby Cat Monster](https://github.com/mintdotgg/free-low-poly-models/blob/HEAD/glb/low-poly-tabby-cat-monster.glb), [Pug](https://github.com/mintdotgg/free-low-poly-models/blob/HEAD/glb/low-poly-pug-dog.glb), [Gray Wolf](https://github.com/mintdotgg/free-low-poly-models/blob/HEAD/glb/low-poly-gray-wolf.glb)|Quaternius, [каталог](https://github.com/mintdotgg/free-low-poly-models/blob/HEAD/models.json) указывает CC0. Коммерческая переработка и открытая раздача допустимы.|1772, 644 и 1962 треугольника соответственно. Неподходящие породы и стилизация.|
|[Fox](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/Fox)|PixelMannen CC0, риг и клипы tomkranis, конверсия AsoboStudio и scurest CC BY 4.0. Разрешены изменение, коммерческое применение и публикация с указанием авторства, изменений и лицензии.|Survey, Walk, Run. Другая анатомия, не импортирован.|

Новых внешних моделей и текстур в сборке нет. Для трёх новых форм используется собственное поле расстояний с плавным объединением грудной клетки, таза, конечностей и морды. Изоповерхность и упрощение строятся независимо от сеток RC4. Сохранены соглашения об именах костей, шейдер, экспорт и система походки EVOTAP.

Из корня проекта с установленными numpy, scikit-image и fast-simplification 0.2.0 выполните

    mkdir -p build
    python tools/sculpt5.py ginger luna shepherd kuzya smoke barsik sherlock
    blender -b -P tools/export5.py -- ginger luna shepherd kuzya smoke barsik sherlock
    godot --headless --import

Файлы для редактирования в art/blender. Два GLB на вид в assets. В демо кнопки RC4 и RC5 выводят трио. Оригиналы используются только для сравнения. Старый tools/animals.py следует применять выборочно для остальных видов.

[Портреты](faces.jpg) и [30 игровых моделей](all.jpg). GEOMETRY RC5 — Рыжик, Луна, Мухтар, Кузя, Дымок, Барсик и Шерлок. У остальных 23 сохранена геометрия RC4. [Проверены](rig.log) обе сетки каждого вида, сумма весов и отсутствие перекрёстной привязки левых и правых конечностей. Поза и движение используют прежний контроллер с коррекцией точки опоры. Возможны проскальзывание в развороте, пересечения при отдыхе и несовершенное смыкание век. У глаз масштабируется геометрия, отдельного рига век нет.

[Парный тест](pair.log) сравнивает только модели в одном движке RC5, не две полные сборки. Одна площадь, пять животных, масштаб 90%, 390×844, высокая графика. Четыре отрезка по 10 секунд после 2 секунд прогрева, без записи. В начале и конце старые модели, в середине новые. Результаты llvmpipe не предсказывают FPS телефона.
