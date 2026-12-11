from itertools import pairwise, permutations
from pathlib import Path


def shortest_route(source: str) -> int:
    edges, cities = {}, set()
    for line in source.splitlines():
        parts = line.split()
        if (
            len(parts) != 5
            or parts[1] != "to"
            or parts[3] != "="
            or not parts[4].isascii()
            or not parts[4].isdecimal()
        ):
            raise ValueError("Invalid route")
        start, _, end, _, distance = parts
        edges[start, end] = edges[end, start] = int(distance)
        cities.update((start, end))
    if not cities:
        raise ValueError("No cities")
    distances = [
        sum(edges[edge] for edge in pairwise(route))
        for route in permutations(cities)
        if all(edge in edges for edge in pairwise(route))
    ]
    if not distances:
        raise ValueError("No full route")
    return min(distances)


assert (
    shortest_route(
        "London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141"
    )
    == 605
)
assert shortest_route("A to B = 1\nA to C = 1\nB to C = 9") == 2
assert shortest_route("A to B = 0\nB to C = 5") == 5
assert shortest_route("A to B = 0") == 0
for invalid in ["", "A to B = 1\nC to D = 2", "A to B = -1", "A B 1"]:
    try:
        shortest_route(invalid)
    except ValueError:
        pass
    else:
        raise AssertionError(f"Accepted invalid graph: {invalid!r}")

print(f"Python: {shortest_route(Path('../input.txt').read_text())}")
