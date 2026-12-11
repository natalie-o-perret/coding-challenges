from pathlib import Path


def solve(source, target):
    capacities = [int(line) for line in source.splitlines() if line.strip()]
    if target < 0 or any(capacity < 0 for capacity in capacities):
        raise ValueError("Capacities and target must be nonnegative")
    counts = {(0, 0): 1}
    for capacity in capacities:
        for (total, used), count in list(counts.items()):
            if total + capacity <= target:
                key = (total + capacity, used + 1)
                counts[key] = counts.get(key, 0) + count
    ways = [counts.get((target, used), 0) for used in range(len(capacities) + 1)]
    return sum(ways), next((count for count in ways if count), 0)


assert solve("20\n15\n10\n5\n5", 25) == (4, 3)
assert solve("100\n50\n50\n75\n75\n150", 150) == (4, 1)
assert solve("5\n5", 5) == (2, 2)
assert solve("5", 6) == (0, 0)
assert solve("", 0) == (1, 1)
assert solve("0", 0) == (2, 1)

if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text(), 150)[1]}")
