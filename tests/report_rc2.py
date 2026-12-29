"""Recompute the control tables using raw frame intervals and nearest ranks."""
from pathlib import Path
import math
import json

root = Path(__file__).resolve().parents[1] / "docs" / "rc2"


def frames(rows):
    return [v for row in rows for v in row["ms"]]


def fps(rows):
    data = frames(rows)
    return 1000 * len(data) / sum(data)


def rank(values, p):
    return sorted(values)[math.ceil(len(values)*p)-1]


def table():
    yield "|Сборка|Проба|До|После|После / до|p50|p95|p99|>33,3 мс|>50 мс|Мин. FPS|До 90%, с|"
    yield "|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|"
    for version in ["RC1", "RC2"]:
        runs = json.loads((root / f"controls-{version}.json").read_text())
        runs.append(json.loads((root / f"D-{version}.json").read_text()))
        for run in runs:
            rows = run["rows"]
            assert run["credited"] == run["sent"] == (340 if run["case"] == "D" else 75)
            before, after = fps(rows[4:6]), fps(rows[9:15])
            recovery = next((f"{r['t']-8:.1f}" for r in rows[8:14] if r["fps"] >= .9*before), "—")
            if run["case"] == "D":
                before, after = fps(rows[:20]), fps(rows[-20:])
                recovery = "—"
            ms = frames(rows)
            q = "|".join(f"{rank(ms,p):.1f}" for p in [.50,.95,.99])
            slow = "|".join(f"{100*sum(v>t for v in ms)/len(ms):.1f}%" for t in [33.3,50])
            low = min(row["fps"] for row in rows)
            yield f"|{version}|{run['case']}|{before:.2f}|{after:.2f}|{100*after/before:.1f}%|{q}|{slow}|{low:.1f}|{recovery}|"


if __name__ == "__main__":
    (root / "windows.md").write_text("\n".join(table())+"\n")
