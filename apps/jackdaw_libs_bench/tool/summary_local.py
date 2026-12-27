"""Turns the lines of compare_local.sh into a table."""

import collections
import statistics
import sys

names = {"jackdaw": "jackdaw", "released": "jackdaw 1.0.0", "llamadart": "llamadart"}
cases = {
    "load": ("Open the model and make a token, ms", 1000),
    "first_text": ("First text after a prompt of 280 tokens, ms", 1000),
    "next_turn": ("First text of the next turn, ms", 1000),
    "answer": ("Answer of 128 tokens, ms", 1000),
    "answer_token": ("Each token of it after the first text, ms", 1000),
    "json": ("JSON for a schema, ms", 1000),
    "json_first": ("First text of the JSON, ms", 1000),
    "json_token": ("Each token of the JSON after that, ms", 1000),
    "memory": ("Memory at its peak, MB", 1024),
}
values = collections.defaultdict(list)
tokens = {}
for line in sys.stdin:
    library, _, case, value, count = line.strip().split(",")
    values[library, case].append(int(value))
    tokens[library, case] = count

print("| | " + " | ".join(names.values()) + " |")
print("|---" * (len(names) + 1) + "|")
for case, (title, unit) in cases.items():
    cells = [f"{statistics.median(values[n, case]) / unit:.1f}" for n in names]
    print(f"| {title} | " + " | ".join(cells) + " |")
for case in ("answer", "json"):
    print(f"| Tokens, {case} | " + " | ".join(tokens[n, case] for n in names) + " |")
