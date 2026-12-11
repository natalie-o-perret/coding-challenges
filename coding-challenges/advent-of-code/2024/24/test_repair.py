import itertools
import unittest

from solver import Gate, evaluate, repair, self_test, synthetic


def swapped(gates, pairs):
    changes = {a: b for a, b in pairs} | {b: a for a, b in pairs}
    return [Gate(g.a, g.op, g.b, changes.get(g.out, g.out)) for g in gates]


def pairings(names):
    if not names:
        yield []
    else:
        a = names[0]
        for i in range(1, len(names)):
            for rest in pairings(names[1:i] + names[i + 1 :]):
                yield [(a, names[i]), *rest]


class RepairTests(unittest.TestCase):
    def assert_repair(self, values, broken, pairs):
        names = repair(values, broken, pairs).split(",")
        self.assertEqual(len(names), 2 * pairs)
        self.assertEqual(len(set(names)), len(names))
        for candidate in pairings(names):
            fixed = swapped(broken, candidate)
            try:
                if repair(values, fixed, 0) != "":
                    continue
            except ValueError:
                continue
            for x, y in itertools.product(range(16), repeat=2):
                inputs = {
                    f"{p}{i:02}": (v >> i) & 1
                    for p, v in (("x", x), ("y", y))
                    for i in range(4)
                }
                self.assertEqual(evaluate(inputs, fixed), x + y)
            return
        self.fail("reported wires have no whole-adder repair")

    def test_embedded(self):
        self_test()

    def test_every_single_pair(self):
        values, gates = synthetic()
        for pair in itertools.combinations([g.out for g in gates], 2):
            with self.subTest(pair=pair):
                self.assert_repair(values, swapped(gates, [pair]), 1)

    def test_false_matching_stage(self):
        values, gates = synthetic()
        pairs = [("p01", "p02"), ("c01", "c02"), ("h01", "g03"), ("z00", "z04")]
        self.assert_repair(values, swapped(gates, pairs), 4)


if __name__ == "__main__":
    unittest.main()
