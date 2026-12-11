"""Small independent oracles for the year's failure-prone algorithms."""

from collections import deque
from itertools import product
from pathlib import Path
import json
import random
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parent / "python"))
import solver


class Regressions(unittest.TestCase):
    def test_examples(self):
        fixtures = json.loads((Path(__file__).parent / "examples.json").read_text())
        for fixture in fixtures:
            for part, answer in enumerate(fixture["answers"], 1):
                with self.subTest(day=fixture["day"], part=part):
                    self.assertEqual(solver.solve(fixture["day"], part, fixture["input"]), answer)

    def test_interval_gaps(self):
        rng = random.Random(202305)
        for _ in range(100):
            lo, length = rng.randrange(20), rng.randrange(1, 15)
            rules = [(rng.randrange(40), rng.randrange(30), rng.randrange(1, 8)) for _ in range(5)]
            text = f"seeds: {lo} {length}\n\nseed-to-location map:\n" + "\n".join(" ".join(map(str, r)) for r in rules)
            expected = []
            for n in range(lo, lo + length):
                expected.append(next((dest + n - source for dest, source, size in rules if source <= n < source + size), n))
            self.assertEqual(solver.day05(text, 2), min(expected))

    def test_start_pipe_in_every_orientation(self):
        original = ["F-7", "|.|", "L-J"]
        for y, row in enumerate(original):
            for x, c in enumerate(row):
                if c != ".":
                    rows = original.copy()
                    rows[y] = row[:x] + "S" + row[x + 1:]
                    self.assertEqual(solver.day10("\n".join(rows), 2), 1)

    def test_springs_by_enumeration(self):
        rng = random.Random(202312)
        for _ in range(150):
            pattern = "".join(rng.choice(".#?") for _ in range(8))
            groups = tuple(rng.randrange(1, 4) for _ in range(rng.randrange(4)))
            unknown = [i for i, c in enumerate(pattern) if c == "?"]
            count = 0
            for replacements in product(".#", repeat=len(unknown)):
                row = list(pattern)
                for i, c in zip(unknown, replacements):
                    row[i] = c
                count += tuple(map(len, filter(None, "".join(row).split(".")))) == groups
            self.assertEqual(solver.spring_count(pattern, groups), count)

    def test_final_ultra_run(self):
        self.assertEqual(solver.day17("111111111111\n999999999991\n999999999991\n999999999991\n999999999991", 2), 71)
        with self.assertRaises(ValueError):
            solver.day17("11111\n11111\n11111\n11111", 2)

    def test_pulse_branches_against_full_state_cycles(self):
        for lengths in product(range(1, 5), repeat=3):
            rows = ["broadcaster -> " + ", ".join(f"b{i}_0" for i in range(3))]
            for i, length in enumerate(lengths):
                for j in range(length):
                    dest = f"b{i}_{j + 1}" if j + 1 < length else "gate"
                    rows.append(f"%b{i}_{j} -> {dest}")
            rows.append("&gate -> rx")
            text = "\n".join(rows)
            network = solver.modules(text)
            flips, memory = solver.pulse_state(network)
            seen, expected, t = set(), None, 0
            while solver.state_key(flips, memory) not in seen:
                seen.add(solver.state_key(flips, memory))
                t += 1
                if solver.press(network, flips, memory)[2]:
                    expected = t
                    break
            if expected is None:
                with self.assertRaises(ValueError):
                    solver.day20(text, 2)
            else:
                self.assertEqual(solver.day20(text, 2), expected)

    def test_garden_distance_certificate(self):
        self.assertEqual(solver.garden("###\n#S#\n###", 202, True), 0)
        for text in ["S", "...\n.S.\n...", ".....\n.#.#.\n..S..\n.#.#.\n.....", "S#.\n.#.\n...", "S.#\n#..\n.#."]:
            rows = text.splitlines()
            n = len(rows)
            start = next((x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "S")
            distance, queue = {start: 0}, deque([start])
            while queue:
                x, y = queue.popleft()
                if distance[x, y] == 201:
                    continue
                for dx, dy in solver.DIRECTIONS:
                    q = x + dx, y + dy
                    if rows[q[1] % n][q[0] % n] != "#" and q not in distance:
                        distance[q] = distance[x, y] + 1
                        queue.append(q)
            expected = sum(d % 2 == 201 % 2 for d in distance.values())
            self.assertEqual(solver.garden(text, 201, True), expected)

    def test_exact_rock_and_all_hail_verification(self):
        rng = random.Random(202324)
        for _ in range(15):
            r = [200_000_000_000_000 + rng.randrange(100) for _ in range(3)]
            v = [rng.randrange(-5, 6) for _ in range(3)]
            stones = []
            for t in range(1, 9):
                w = [rng.randrange(-10, 11) for _ in range(3)]
                p = [r[i] + t * (v[i] - w[i]) for i in range(3)]
                stones.append(", ".join(map(str, p)) + " @ " + ", ".join(map(str, w)))
            self.assertEqual(solver.rock("\n".join(stones)), sum(r))
            stones.append("0, 0, 0 @ 0, 0, 0")
            with self.assertRaises(AssertionError):
                solver.rock("\n".join(stones))

    def test_garden_uses_exact_fallback(self):
        with patch.object(solver, "garden_walk", wraps=solver.garden_walk) as walk:
            self.assertEqual(solver.garden("S.#\n#..\n.#.", 201, True), 202)
            walk.assert_called_once()

    def test_global_cut_against_all_partitions(self):
        rng = random.Random(202325)
        for n in range(3, 8):
            for _ in range(20):
                edges = {(a, b) for a in range(n) for b in range(a + 1, n) if rng.random() < 0.6 or b == a + 1}
                cuts = []
                for mask in range(1, 1 << (n - 1)):
                    inside = {i for i in range(n) if mask & (1 << i)}
                    weight = sum((a in inside) != (b in inside) for a, b in edges)
                    cuts.append((weight, len(inside) * (n - len(inside))))
                minimum = min(weight for weight, _ in cuts)
                valid = {size for weight, size in cuts if weight == minimum}
                text = "\n".join(f"n{a}: " + " ".join(f"n{b}" for x, b in sorted(edges) if x == a) for a in range(n))
                self.assertIn(solver.day25(text, 1), valid)


if __name__ == "__main__":
    unittest.main()
