from functools import cache
from pathlib import Path


def solve(weights, groups):
    weights = sorted(weights, reverse=True)
    if not weights or any(w <= 0 for w in weights):
        raise ValueError("Package weights must be positive")
    total = sum(weights)
    if total % groups:
        raise ValueError("Total weight must be divisible by the group count")
    target = total // groups
    used = [False] * len(weights)

    @cache
    def partition(state, left):
        if left == 1:
            return True
        first = next(i for i, taken in enumerate(state) if not taken)
        used[first] = True

        def fill(start, need):
            if need == 0:
                return partition(tuple(used), left - 1)
            if (
                sum(w for i, w in enumerate(weights) if i >= start and not used[i])
                < need
            ):
                return False
            previous = None
            for i in range(start, len(weights)):
                w = weights[i]
                if used[i] or w > need or w == previous:
                    continue
                previous = w
                used[i] = True
                possible = fill(i + 1, need - w)
                used[i] = False
                if possible:
                    return True
            return False

        possible = weights[first] <= target and fill(first + 1, target - weights[first])
        used[first] = False
        return possible

    for size in range(1, len(weights) + 1):
        best = None

        def choose(start, count, need, product):
            nonlocal best
            if count == 0:
                if need == 0 and partition(tuple(used), groups - 1):
                    best = product if best is None else min(best, product)
                return
            if (
                len(weights) - start < count
                or sum(weights[start : start + count]) < need
                or sum(weights[-count:]) > need
                or best is not None
                and product >= best
            ):
                return
            previous = None
            for i in range(start, len(weights) - count + 1):
                w = weights[i]
                if w > need or w == previous:
                    continue
                previous = w
                used[i] = True
                choose(i + 1, count - 1, need - w, product * w)
                used[i] = False

        choose(0, size, target, 1)
        if best is not None:
            return best
    raise ValueError("Packages cannot be partitioned into equal-weight groups")


sample = [1, 2, 3, 4, 5, 7, 8, 9, 10, 11]
assert solve(sample, 3) == 99
assert solve(sample, 4) == 44
assert solve([1, 2, 3, 4, 5, 9, 10, 12, 14], 3) == 90
assert solve([1, 1, 1, 1, 2, 2, 2, 2], 3) == 4
assert solve([1, 1, 1, 1, 2, 2, 2, 2], 4) == 2
assert solve([1] * 36, 3) == 1
assert solve([10**12] * 6, 3) == 10**24
for invalid in ([], [0, 1, 2], [-1, 2, 2], [1, 2, 4], [1, 2, 3, 6]):
    try:
        solve(invalid, 3)
    except ValueError:
        pass
    else:
        raise AssertionError("Expected invalid or impossible partition to fail")

print(f"Python: {solve([int(w) for w in Path('../input.txt').read_text().split()], 3)}")
