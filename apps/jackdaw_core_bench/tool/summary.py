"""Turns the lines of compare.sh into one table row per case."""

import collections
import statistics
import sys

release = sys.argv[1]
times = collections.defaultdict(list)
order = []
for line in sys.stdin:
    side, _, name, median, high = line.strip().split(",")
    if name not in order:
        order.append(name)
    times[name, side].append((int(median), int(high)))

print(f"| Case, microseconds | {release} | working tree | p95 {release} | p95 working tree |")
print("|---|---|---|---|---|")
for name in order:
    old, new = times[name, "old"], times[name, "new"]
    cells = [statistics.median(t[i] for t in side) for i in (0, 1) for side in (old, new)]
    print(f"| {name} | " + " | ".join(f"{cell:.0f}" for cell in cells) + " |")
