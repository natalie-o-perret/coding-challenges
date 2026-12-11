from dataclasses import dataclass


@dataclass(frozen=True)
class Gate:
    a: str
    op: str
    b: str
    out: str


def parse(source):
    initial, wiring = source.replace("\r", "").strip().split("\n\n")
    values = {}
    for line in initial.splitlines():
        name, bit = line.split(": ")
        assert name not in values and bit in ("0", "1")
        values[name] = int(bit)
    gates = []
    outputs = set(values)
    for line in wiring.splitlines():
        a, op, b, arrow, out = line.split()
        assert op in ("AND", "OR", "XOR") and arrow == "->"
        assert out not in outputs
        outputs.add(out)
        gates.append(Gate(a, op, b, out))
    assert all(g.a in outputs and g.b in outputs for g in gates)
    return values, gates


def evaluate(values, gates):
    values = dict(values)
    pending = list(gates)
    while pending:
        remaining = []
        for g in pending:
            if g.a not in values or g.b not in values:
                remaining.append(g)
                continue
            a, b = values[g.a], values[g.b]
            values[g.out] = {"AND": a & b, "OR": a | b, "XOR": a ^ b}[g.op]
        if len(remaining) == len(pending):
            raise ValueError("cyclic or unresolved circuit")
        pending = remaining
    result = 0
    indices = set()
    for name, value in values.items():
        if name.startswith("z"):
            assert name[1:].isdigit()
            i = int(name[1:])
            assert i not in indices
            indices.add(i)
            result |= value << i
    assert indices == set(range(len(indices)))
    return result


def repair(values, gates, pair_count=4):
    xs = sorted(k for k in values if k.startswith("x"))
    ys = sorted(k for k in values if k.startswith("y"))
    assert xs and len(xs) == len(ys)
    width = len(xs[0]) - 1
    wire = lambda prefix, i: prefix + str(i).zfill(width)
    n = len(xs)
    assert xs == [wire("x", i) for i in range(n)]
    assert ys == [wire("y", i) for i in range(n)]
    index = {}
    for i, g in enumerate(gates):
        key = (g.op, *sorted((g.a, g.b)))
        assert key not in index
        index[key] = i
    lookup = lambda op, a, b: index.get((op, *sorted((a, b))))
    basic = [
        (lookup("XOR", xs[i], ys[i]), lookup("AND", xs[i], ys[i])) for i in range(n)
    ]
    assert all(p is not None and g is not None for p, g in basic)
    original = tuple(g.out for g in gates)
    assert {wire("z", i) for i in range(n + 1)} == {
        w for w in original if w.startswith("z")
    }
    seen = set()

    def search(outputs, used, swaps):
        state = (outputs, used)
        if state in seen:
            return None
        seen.add(state)
        producers = {out: i for i, out in enumerate(outputs)}

        def apply(requirements):
            trial = list(outputs)
            touched = set(used)
            pairs = list(swaps)
            for producer, target in requirements:
                current = trial[producer]
                if current == target:
                    continue
                if current in touched or target in touched or target not in producers:
                    return None
                other = trial.index(target)
                trial[producer], trial[other] = target, current
                touched.update((current, target))
                pairs.append((current, target))
                if len(pairs) > pair_count:
                    return None
            if tuple(trial) == outputs:
                return None
            return search(tuple(trial), frozenset(touched), tuple(pairs))

        def missing(op, a, b, paired=False):
            for g in gates:
                if g.op != op or g.a not in producers or g.b not in producers:
                    continue
                if paired and lookup("AND", g.a, g.b) is None:
                    continue
                for u, v in ((g.a, g.b), (g.b, g.a)):
                    result = apply(((a, u), (b, v)))
                    if result is not None:
                        return result
            return None

        alternatives = []

        def backtrack(requirements=()):
            if requirements:
                result = apply(requirements)
                if result is not None:
                    return result
            for op, a, b, paired in reversed(alternatives):
                result = missing(op, a, b, paired)
                if result is not None:
                    return result
            return None

        p, carry = basic[0]
        if outputs[p] != wire("z", 0):
            return apply(((p, wire("z", 0)),))
        for bit in range(1, n):
            p, g = basic[bit]
            alternatives.append(("XOR", p, carry, True))
            s = lookup("XOR", outputs[p], outputs[carry])
            h = lookup("AND", outputs[p], outputs[carry])
            if s is None or h is None:
                return backtrack()
            if outputs[s] != wire("z", bit):
                return backtrack(((s, wire("z", bit)),))
            alternatives.append(("OR", g, h, False))
            next_carry = lookup("OR", outputs[g], outputs[h])
            if next_carry is None:
                return backtrack()
            carry = next_carry
        if outputs[carry] != wire("z", n):
            return backtrack(((carry, wire("z", n)),))
        # Matching every sum and carry gate proves the entire adder for all inputs.
        return swaps if len(swaps) == pair_count else backtrack()

    result = search(original, frozenset(), ())
    if result is None:
        raise ValueError(
            "no disjoint ripple-adder repair with the requested pair count"
        )
    return ",".join(sorted(w for pair in result for w in pair))


def synthetic():
    values = {
        f"{p}{i:02}": (value >> i) & 1
        for p, value in (("x", 5), ("y", 6))
        for i in range(4)
    }
    gates = [Gate("x00", "XOR", "y00", "z00"), Gate("x00", "AND", "y00", "c01")]
    for i in range(1, 4):
        x, y, p, g, h, c = (f"{name}{i:02}" for name in ("x", "y", "p", "g", "h", "c"))
        gates.extend(
            (
                Gate(x, "XOR", y, p),
                Gate(x, "AND", y, g),
                Gate(p, "XOR", c, f"z{i:02}"),
                Gate(p, "AND", c, h),
                Gate(g, "OR", h, f"c{i + 1:02}" if i < 3 else "z04"),
            )
        )
    return values, gates


def self_test():
    values, gates = synthetic()
    assert evaluate(values, gates) == 11
    assert repair(values, gates, 0) == ""
    swaps = {
        "z00": "z01",
        "z01": "z00",
        "z02": "z03",
        "z03": "z02",
        "p01": "g01",
        "g01": "p01",
        "p02": "g02",
        "g02": "p02",
    }
    broken = [Gate(g.a, g.op, g.b, swaps.get(g.out, g.out)) for g in gates]
    assert repair(values, broken) == "g01,g02,p01,p02,z00,z01,z02,z03"
    for x in range(16):
        for y in range(16):
            inputs = {
                f"{p}{i:02}": (v >> i) & 1
                for p, v in (("x", x), ("y", y))
                for i in range(4)
            }
            assert evaluate(inputs, gates) == x + y
