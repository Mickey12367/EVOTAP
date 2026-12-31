"""Generate Russian balance tables from complete game runs, preserving censored observations."""

import ast
import json
from pathlib import Path
from statistics import median

d = Path("docs/rc40")
catalog = ast.literal_eval(
    Path("scripts/catalog.gd").read_text().split("const BUSINESS = ")[1].split("\n]")[0]
    + "\n]"
)
data = {
    key: list(map(json.loads, (d / (key + ".jsonl")).read_text().splitlines()))
    for key in ("rc8", "rc1")
}
groups = {}
for key, runs in data.items():
    for run in runs:
        groups.setdefault((key, run["mode"], run["strategy"]), []).append(run)
for mode in range(3):
    assert groups["rc1", mode, "none"] == groups["rc8", mode, "none"]
assert all(len(x) == 3 for x in groups.values())


def med(rows, fn):
    values = [fn(r) for r in rows]
    if None in values:
        return "—"
    return str(median(values))


def table(columns, rows):
    print("|" + "|".join(columns) + "|")
    print("|" + "---|" * len(columns))
    for row in rows:
        print("|" + "|".join(map(str, row)) + "|")
    print()


modes = ["Активный", "Смешанный", "Пассивный"]
plans = {
    "none": "без бизнеса",
    "priority": "приоритет",
    "balanced": "резерв",
    "no_xp": "без XP за ремонт",
}
print("""# Бизнес-империя · симуляция RC1

Медианы трёх запусков Godot с seed 12, 74 и 111. Время в таблицах указано в **календарных секундах от старта**, включая паузы, кроме явно указанных единиц. Прочерк означает, что порог достигнут не во всех трёх прогонах до остановки. Подробности каждого запуска лежат в [RC8](rc8.jsonl) и [RC1](rc1.jsonl).

Активный сценарий включает 15 минут каждые 8 часов, смешанный — 10 минут каждые 12 часов, пассивный — 15 минут раз в сутки. Первые 400 секунд у всех один тап в секунду и разрыв серии каждые 30 секунд. Далее 4, 2 или 0 тапов в секунду. Расчёт с шагом 10 с, удары внутри шага пакетные. Возвращение даёт 4 ч по действующей ставке. Игрок забирает уровни, заводит Рыжика, открывает одно яйцо, развивает Рыжика раз в минуту при запасе в 10 цен и покупает по одной ступени улучшений в порядке тап, авто, усилитель, крит. Ежедневные подарки и замена команды не моделируются.

В варианте «приоритет» игрок покупает первую доступную по цене ступень в порядке каталога перед магазином. «Резерв» требует запас в две цены для улучшений зданий. Контроль без XP за ремонт повторяет резерв, сохраняя первые 100 XP. RC8 и RC1 без предприятий дали одинаковые результаты во всех девяти парах. В основной паре стратегий после последней эволюции симуляция продолжалась до покупки корпорации. Остальные остановлены на финале, предельное время 220 дней. Доля учитывает прямую прибыль и её офлайн-часть до финала, без косвенного эффекта на награды.

## Первое прохождение
""")


def label(k):
    return " ".join((k[0].upper(), modes[k[1]], plans[k[2]]))


table(
    [
        "Вариант",
        "Улучшение",
        "Рыжик",
        "Яйцо",
        "Ур. 5",
        "Кофейня",
        "Пауза, с",
        "Финал, сут",
        "Доля, %",
        "Ур. в конце прогона",
    ],
    [
        [label(k)]
        + [med(r, lambda x: x[q]) for q in ["upgrade", "cat", "egg"]]
        + [
            med(r, lambda x: x["gates"].get("5")),
            med(r, lambda x: x["bought"].get("coffee")),
            med(
                r,
                lambda x: (
                    x["bought"]["coffee"] - x["gates"]["5"] if x["bought"] else None
                ),
            ),
            med(
                r,
                lambda x: (
                    round(x["stages"][14] / 86400, 3)
                    if len(x["stages"]) == 15
                    else None
                ),
            ),
            med(
                r,
                lambda x: (
                    round(x["final_share"][0] * 1000 ** x["final_share"][1] * 100, 2)
                    if "final_share" in x
                    else None
                ),
            ),
            med(r, lambda x: x["level"]),
        ]
        for k, r in groups.items()
    ],
)
print(
    "## Стоимость и окупаемость\n\nЦена следующей ступени равна начальной цене × 1,09 в степени текущего уровня с округлением до рубля. Ставка равна базе × уровень с множителем 1,4 с 10-го и 2 с 25-го уровня. Окупаемость в минутах онлайн без наград. За перестройки выдаётся 70% и остаток разницы XP до следующего порога, только один раз.\n"
)
table(
    [
        "Ур.",
        "Объект",
        "Цена ₽",
        "₽/с",
        "Мин.",
        "₽/с на 10",
        "₽/с на 25",
        "Мин. за все 25",
    ],
    [
        [
            lv,
            ru,
            cost,
            rate,
            round(cost / rate / 60, 1),
            14 * rate,
            50 * rate,
            round(sum(round(cost * 1.09**i) for i in range(25)) / (50 * rate * 60), 1),
        ]
        for _, lv, ru, en, cost, rate in catalog
    ],
)
print("## Этапы денежного мира")
table(
    ["Режим"] + list(map(str, range(1, 16))),
    [
        [label(k)]
        + [
            med(r, lambda x: x["stages"][i] if len(x["stages"]) > i else None)
            for i in range(15)
        ]
        for k, r in groups.items()
    ],
)
for group in ["gates", "bought"]:
    print("## " + ("Достижение уровней" if group == "gates" else "Первое приобретение"))
    table(
        ["Режим"] + [str(c[1]) for c in catalog],
        [
            [label(k)]
            + [
                med(r, lambda x: x[group].get(str(c[int(group == "gates")])))
                for c in catalog
            ]
            for k, r in groups.items()
        ],
    )
