from pathlib import Path
import csv, json

repo = Path(__file__).resolve().parents[1]
src = list(csv.DictReader((repo / "docs/rc8/assets.csv").open(encoding="utf-8-sig")))
selected = {
    int(row.split()[1])
    for row in (repo / "tools/proportions8.txt").read_text().splitlines()
    if row and row[0] != "#"
}
selected.add(2)
text = []
for n in sorted(selected):
    a = src[n - 1]
    assert int(a["file"][:2]) == n
    link = {
        "CC-BY 3.0": "https://creativecommons.org/licenses/by/3.0/",
        "CC0 1.0": "https://creativecommons.org/publicdomain/zero/1.0/",
    }[a["license"]]
    text.append(f"{a['title']} • {a['creator']}\n{a['source']}\n{a['license']}  {link}")
text.append(
    "Anxious Adventurer Panda • Meshy\nCC0 1.0  https://creativecommons.org/publicdomain/zero/1.0/"
)
(repo / "scripts/credits8.gd").write_text(
    "extends RefCounted\n\nconst ITEMS = "
    + json.dumps(text, ensure_ascii=False, indent="\t")
    + "\n"
)
(repo / "docs/rc8/credits.md").write_text(
    "# EVOTAP RC8\n\nИзменения EVOTAP для перечисленных ниже моделей — обработка геометрии, пропорций и материалов, новый скелет, собственная анимация и портреты. OrangeTabby (elkiotbear) использован только как образец окраса. Панда сохранена из RC7.\n\n"
    + "\n\n".join(text)
    + "\n"
)
