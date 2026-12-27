"""Turns the lines of compare.sh into a table with a column per library."""

import collections
import statistics
import sys

release = sys.argv[1]
names = {
    "jackdaw": "jackdaw",
    "old": f"jackdaw {release}",
    "genkit": "Genkit",
    "shared": "Genkit, one client",
    "dartantic": "Dartantic",
    "langchain": "LangChain.dart",
}
cases = {
    "short": "Short answer, us",
    "stream": "Answer of 1,000 deltas, us",
    "tools": "Agent run with 8 tool calls, us",
    "memory": "Memory at its peak, KB",
    "size": "Compiled program, KB",
}
values = collections.defaultdict(list)
for line in sys.stdin:
    library, _, case, median, high = line.strip().split(",")
    values[library, case].append((int(median), int(high)))

print("| | " + " | ".join(names.values()) + " |")
print("|---" * (len(names) + 1) + "|")
for case, title in cases.items():
    cells = [
        f"{statistics.median(v[0] for v in values[library, case]):.0f}"
        for library in names
    ]
    print(f"| {title} | " + " | ".join(cells) + " |")
for case in ("short", "stream", "tools"):
    cells = [
        f"{statistics.median(v[1] for v in values[library, case]):.0f}"
        for library in names
    ]
    print(f"| 95th percentile, {case} | " + " | ".join(cells) + " |")
