import itertools
import json
import random
import unittest
from pathlib import Path

import day09
import day12
import day16
import day17
import day18
import day19
import day20
import day22
import day24
import day25


class SolverTests(unittest.TestCase):
    def test_downhill_basins_across_equal_height_ridges(self):
        self.assertEqual(day09.solve("01221012210", 1), 3)
        self.assertEqual(day09.solve("01221012210", 2), 45)
        with self.assertRaises(ValueError):
            day09.solve("0109010", 2)

    def test_examples(self):
        fixtures = json.loads((Path(__file__).parents[1] / "examples.json").read_text())
        for fixture in fixtures:
            module = __import__(f"day{fixture['day']:02}")
            for part, expected in enumerate(fixture["answers"], 1):
                with self.subTest(day=fixture["day"], part=part):
                    self.assertEqual(module.solve(fixture["input"], part), expected)

    def test_productive_cave_cycles(self):
        for part in (1, 2):
            with self.assertRaises(ValueError):
                day12.solve("start-A\nA-B\nB-end\n", part)
            self.assertEqual(day12.solve("start-A\nA-B\nstart-end\n", part), 1)
        source = "start-a\na-A\nA-B\na-end\n"
        self.assertEqual(day12.solve(source, 1), 1)
        with self.assertRaises(ValueError):
            day12.solve(source, 2)

    def test_packets(self):
        cases = {
            "C200B40A82": 3,
            "04005AC33890": 54,
            "880086C3E88112": 7,
            "CE00C43D881120": 9,
            "D8005AC2A8F0": 1,
            "F600BC2D8F": 0,
            "9C005AC2F8F0": 0,
            "9C0141080250320F1802104A08": 1,
        }
        for source, expected in cases.items():
            self.assertEqual(day16.solve(source, 2), expected)
        for source in ("", "D2FE", "D2FE29", "38006F45291201", "X2FE28"):
            with self.assertRaises(ValueError):
                day16.decode(source)

    def test_projectiles_against_small_brute_force(self):
        rectangles = [(x, x, y, y) for x in range(-4, 5) for y in range(-4, 5)]
        rectangles += [(-4, 4, 1, 4), (-4, -2, -4, 4), (2, 2, -2, 2), (-2, 2, -4, -1)]
        for xlo, xhi, ylo, yhi in rectangles:
            source = f"target area: x={xlo}..{xhi}, y={ylo}..{yhi}"
            infinite = ylo <= 0 <= yhi and any(
                xlo <= ((v > 0) - (v < 0)) * abs(v) * (abs(v) + 1) // 2 <= xhi
                for v in range(-4, 5)
            )
            if infinite:
                with self.assertRaises(ValueError):
                    day17.trajectories(source)
                continue
            pairs = set()
            for vx0 in range(-4, 5):
                for vy0 in range(-12, 13):
                    x = y = 0
                    vx, vy = vx0, vy0
                    for _ in range(32):
                        x, y = x + vx, y + vy
                        vx -= (vx > 0) - (vx < 0)
                        vy -= 1
                        if xlo <= x <= xhi and ylo <= y <= yhi:
                            pairs.add((vx0, vy0))
                            break
            height = max(vy * (vy + 1) // 2 if vy > 0 else 0 for _, vy in pairs)
            self.assertEqual(day17.trajectories(source), (height, len(pairs)), source)

    def test_snailfish_explosion_and_split_order(self):
        result = day18.add(
            day18.parse("[[[[4,3],4],4],[7,[[8,4],9]]]"), day18.parse("[1,1]")
        )
        self.assertEqual(result, day18.parse("[[[[0,7],4],[[7,8],[6,0]]],[8,1]]"))
        self.assertEqual(day18.magnitude(result), 1384)
        for source in ("[1,2,3]", "[true,2]", "[-1,2]", "3"):
            with self.assertRaises(ValueError):
                day18.parse(source)

    def test_all_scanner_rotations(self):
        points = [(i, i * i % 17, i * i * i % 23) for i in range(12)]
        self.assertEqual(len(day19.ROTATIONS), 24)
        self.assertEqual(
            len({day19.rotate((1, 2, 3), rotation) for rotation in day19.ROTATIONS}), 24
        )
        for rotation in day19.ROTATIONS:
            transformed = [
                tuple(
                    a + b for a, b in zip(day19.rotate(point, rotation), (100, -50, 20))
                )
                for point in points
            ]
            source = "--- scanner 0 ---\n" + "\n".join(
                ",".join(map(str, point)) for point in points
            )
            source += "\n\n--- scanner 1 ---\n" + "\n".join(
                ",".join(map(str, point)) for point in transformed
            )
            self.assertEqual(day19.align(source), (12, 170))

    def test_infinite_image_background(self):
        self.assertEqual(day20.enhance("#" + "." * 511 + "\n\n.\n", 2), 0)
        for steps in (1, 2, 50):
            with self.assertRaises(ValueError):
                day20.enhance("#" * 512 + "\n\n.\n", steps)
        randomiser = random.Random(2021)
        for _ in range(12):
            algorithm = "".join(randomiser.choice(".#") for _ in range(512))
            source = algorithm + "\n\n#..\n.##\n#.#\n"
            pixels = {
                (x, y): value == "#"
                for y, row in enumerate(("#..", ".##", "#.#"))
                for x, value in enumerate(row)
            }
            background = False
            for step in range(1, 5):
                following = {}
                for y in range(-step, 3 + step):
                    for x in range(-step, 3 + step):
                        index = 0
                        for b in range(y - 1, y + 2):
                            for a in range(x - 1, x + 2):
                                index = index * 2 + pixels.get((a, b), background)
                        following[x, y] = algorithm[index] == "#"
                pixels = following
                background = algorithm[511 if background else 0] == "#"
                if background:
                    with self.assertRaises(ValueError):
                        day20.enhance(source, step)
                else:
                    self.assertEqual(day20.enhance(source, step), sum(pixels.values()))

    def test_signed_cuboids_against_voxels(self):
        randomiser = random.Random(2021)
        for _ in range(20):
            active, instructions = set(), []
            for _ in range(20):
                bounds = [
                    sorted((randomiser.randrange(-3, 4), randomiser.randrange(-3, 4)))
                    for _ in range(3)
                ]
                on = randomiser.choice((True, False))
                instructions.append(
                    ("on" if on else "off")
                    + " "
                    + ",".join(
                        f"{axis}={low}..{high}"
                        for axis, (low, high) in zip("xyz", bounds)
                    )
                )
                points = set(
                    itertools.product(*(range(low, high + 1) for low, high in bounds))
                )
                active = active | points if on else active - points
                self.assertEqual(day22.solve("\n".join(instructions), 2), len(active))

    def test_monad_constraints_and_exact_fallback(self):
        fixtures = json.loads((Path(__file__).parents[1] / "examples.json").read_text())
        source = next(fixture["input"] for fixture in fixtures if fixture["day"] == 24)
        program = day24.parse(source)
        models = [
            a * 10 + b
            for a in range(1, 10)
            for b in range(1, 10)
            if day24.execute(program, [a, b])[3] == 0
        ]
        self.assertEqual(day24.solve(source, 1), max(models))
        self.assertEqual(day24.solve(source, 2), min(models))
        changed = source.replace("add y 25", "add y 24", 1)
        self.assertIsNone(day24.monad(day24.parse(changed), True))
        models = [
            a * 10 + b
            for a in range(1, 10)
            for b in range(1, 10)
            if day24.execute(day24.parse(changed), [a, b])[3] == 0
        ]
        self.assertEqual(day24.solve(changed, 1), max(models))
        self.assertEqual(day24.solve(changed, 2), min(models))
        self.assertEqual(
            day24.execute(day24.parse("inp x\nmul x -1\ndiv x 2\n"), [3])[1], -1
        )

    def test_cucumber_cycle(self):
        self.assertEqual(day25.solve(".\n", 1), 1)
        with self.assertRaises(ValueError):
            day25.solve(">.\n", 1)

    def test_alu_prelude_and_full_monad(self):
        source = "add z 3\ninp w\nadd z w\nmod z 2\n"
        self.assertEqual(day24.solve(source, 1), 9)
        self.assertEqual(day24.solve(source, 2), 1)
        with self.assertRaises(ValueError):
            day24.solve("add z 0\n", 1)

        def block(a, b, c):
            return f"inp w\nmul x 0\nadd x z\nmod x 26\ndiv z {a}\nadd x {b}\neql x w\neql x 0\nmul y 0\nadd y 25\nmul y x\nadd y 1\nmul z y\nmul y 0\nadd y w\nadd y {c}\nmul y x\nadd z y\n"

        source = block(1, 11, 5) * 7 + block(26, -5, 7) * 7
        self.assertEqual(day24.solve(source, 1), 99999999999999)
        self.assertEqual(day24.solve(source, 2), 11111111111111)


if __name__ == "__main__":
    unittest.main()
