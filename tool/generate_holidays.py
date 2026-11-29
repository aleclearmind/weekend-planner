"""Write offline public holiday calendars from python-holidays and ISO 3166 names."""

import json
import sys
from pathlib import Path

import holidays


def main():
    country_file, output_file = map(Path, sys.argv[1:])
    countries = json.loads(country_file.read_text())["3166-1"]
    names = {
        item["alpha_2"]: item.get("common_name", item["name"]) for item in countries
    }
    names["XK"] = "Kosovo"
    locations = [
        (code, names.get(code, code), code, None)
        for code in holidays.list_supported_countries(include_aliases=False)
    ]
    locations.append(("IT-MI", "Milan, Italy", "IT", "MI"))

    entries = []
    for key, label, country, subdivision in sorted(locations):
        calendar = holidays.country_holidays(
            country,
            subdiv=subdivision,
            years=range(2025, 2036),
            language="it_IT" if country == "IT" else "en_US",
        )
        if calendar:
            days = {day.isoformat(): name for day, name in sorted(calendar.items())}
            data = json.dumps({"name": label, "days": days}, ensure_ascii=False, separators=(",", ":"))
            entries.append(f'  "{key}":{data}')
    output_file.write_text("{\n" + ",\n".join(entries) + "\n}\n", encoding="utf-8")


if __name__ == "__main__":
    main()
