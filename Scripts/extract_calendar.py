import re
import json
from pathlib import Path

source = Path("References/Nepali-date/src/date-config.ts")
destination = Path("Resources/bs_calendar.json")

months = [
    "Baisakh", "Jestha", "Asar", "Shrawan",
    "Bhadra", "Aswin", "Kartik", "Mangsir",
    "Poush", "Magh", "Falgun", "Chaitra"
]

text = source.read_text(encoding="utf-8")

data = {}

for year, body in re.findall(
    r"'(\d{4})'\s*:\s*\{([^}]+)\}", text
):
    values = dict(re.findall(
        r"(\w+)\s*:\s*(\d+)", body
    ))

    lengths = [int(values[month]) for month in months]

    assert len(lengths) == 12
    assert all(29 <= n <= 32 for n in lengths)
    assert sum(lengths) in (365, 366)

    data[year] = lengths

assert sorted(map(int, data)) == list(range(2000, 2091))

destination.write_text(
    json.dumps(data, indent=2),
    encoding="utf-8"
)

print("Calendar extraction successful.")
print("Total years:", len(data))
print("First year:", min(data))
print("Last year:", max(data))
print("2083 BS:", data["2083"])
print("Total calendar days:", sum(map(sum, data.values())))
print("Saved to:", destination)
