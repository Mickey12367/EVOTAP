"""Generate paired tables from the raw Godot traces."""
import json
from pathlib import Path
from statistics import median

folder = Path(__file__).resolve().parents[1] / 'docs'
dest = folder / 'rc0421'
modes = {
    "all": "Обычный, 4/с", "team": "Расширение команды", "priority": "Бизнес",
    "max": "Покупки MAX", "solo": "Без управляющих", "lucky": "Удачное яйцо",
    "skip": "Без наград", "none": "Без бизнеса", "two": "2/с",
    "six": "6/с", "eight": "8/с", "burst": "Сразу 8/с, MAX и перестройки",
}
def load(path):
    data = {}
    for line in path.read_text().splitlines():
        obj = json.loads(line)
        assert len(obj["stages"]) == 15 and obj["elapsed"] == obj["stages"][-1]
        data.setdefault(obj['strategy'], []).append(obj)
    return data

def clock(n):
    return '%d:%02d' % divmod(int(n),60)

def show(group, index=-1):
    values = [r['stages'][index] for r in group]
    return f'{clock(median(values))} ({clock(min(values))}–{clock(max(values))})'

before = load(folder / 'rc0412/rc2/pace.jsonl')
after = load(dest / 'runs.jsonl')
out = ['# Баланс «Живого города»', '', 'Время до 5000 ₽ в минутах и секундах. Медиана и полный диапазон десяти запусков на вариант. [Исходные прогоны](runs.jsonl) · [Сценарий](../../tests/pace421.gd)', '',
       '|Маршрут|0.4.1 RC2|0.4.2 RC1|','|---|---:|---:|']
for key,name in modes.items():
    group = after[key]
    assert len(group)==len(set(r['seed'] for r in group))==10
    out.append(f"|{name}|{show(before[key]) if key in before else '—'}|{show(group)}|")
out.extend(['','## По этапам', '', '|Этап|0.4.1 RC2|0.4.2 RC1|','|---|---:|---:|'])
for i,unit in enumerate(['1 коп.', '5 коп.', '10 коп.', '50 коп.', '1 ₽', '2 ₽', '5 ₽', '10 ₽', '50 ₽', '100 ₽', '200 ₽', '500 ₽', '1000 ₽', '2000 ₽', '5000 ₽']):
    out.append(f"|{unit}|{show(before['all'],i)}|{show(after['all'],i)}|")
out.extend(['','## Методика','',
    'С нуля, без демо и офлайн-времени. Один тап в секунду первые 400 секунд с разрывом комбо каждые 30 секунд. Затем 4/с или указанная частота. При ускоренном старте 8/с сразу. Как в RC2, каждые 10 секунд проверяются покупки, уровни и эволюция. Сбор заданий каждые 30 секунд. Доход, таймеры событий и тапы считаются посекундно, покупки выполняются без затрат времени на чтение окон. Обычная стратегия покупает Рыжика, яйцо, тренирует питомца, развивает бизнес, тап, автокликер, усилитель и крит. Выбирает локальный бонус, затем управляющего для нажатий при его наличии. Стратегия команды также выбирает бонус для питомцев. События случайны, без ручного выбора. Удачное яйцо моделирует условную выборку из настоящей таблицы выпадения.',
    '', 'На первоначальных порогах с новыми бонусами обычная медиана была 74:15. Изменены цели 200, 500, 1000, 2000 и 5000 ₽. Ранние этапы и цены сохранены. Для старого v9 переносится доля интервала с учётом уже существующего зачёта. Накопленные деньги при этом не увеличиваются.',
    '', 'Целевой интервал относится к обычной медиане. Быстрые способы и отказ от части систем дают другие результаты. Здесь нет принудительной задержки финиша.',
    '', 'Воспроизведение в отдельном пустом профиле Godot 4.7.2', '', '```sh',
    'godot --headless -s tests/pace421.gd -- '+','.join(modes)+' 10', '```'])
(dest/'pace.md').write_text('\n'.join(out)+'\n')
