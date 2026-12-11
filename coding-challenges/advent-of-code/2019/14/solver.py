import re


def parse(text):
    def chemical(term):
        match = re.fullmatch(r"\s*([1-9]\d*) ([A-Z]+)\s*", term)
        if match is None:
            raise ValueError("Invalid chemical")
        return match[2], int(match[1])

    reactions = {}
    for line in text.splitlines():
        if not line.strip():
            continue
        left, right = line.split(" => ")
        name, amount = chemical(right)
        if name == "ORE" or name in reactions:
            raise ValueError("Duplicate reaction or ORE output")
        reactions[name] = amount, [chemical(x) for x in left.split(", ")]

    def visit(name, active, done):
        if name == "ORE" or name in done:
            return
        if name in active or name not in reactions:
            raise ValueError("Cyclic or missing reaction")
        for ingredient, _ in reactions[name][1]:
            visit(ingredient, active | {name}, done)
        done.add(name)

    visit("FUEL", set(), set())
    return reactions


def ore(reactions, fuel):
    if fuel < 0:
        raise ValueError("Negative fuel")
    surplus = {}

    def need(name, amount):
        if name == "ORE":
            return amount
        used = min(amount, surplus.get(name, 0))
        amount -= used
        surplus[name] = surplus.get(name, 0) - used
        batch, inputs = reactions[name]
        batches = (amount + batch - 1) // batch
        surplus[name] += batches * batch - amount
        return sum(need(ingredient, count * batches) for ingredient, count in inputs)

    return need("FUEL", fuel)


def maximum_fuel(reactions, budget):
    if budget < 0:
        raise ValueError("Negative budget")
    low, high = 0, 1
    while ore(reactions, high) <= budget:
        high *= 2
    while low + 1 < high:
        middle = (low + high) // 2
        if ore(reactions, middle) <= budget:
            low = middle
        else:
            high = middle
    return low


def solve(text, part):
    reactions = parse(text)
    return ore(reactions, 1) if part == 1 else maximum_fuel(reactions, 10**12)


def self_test():
    sample = parse(
        "10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL"
    )
    assert ore(sample, 1) == 31
    assert ore(sample, 2) == 62
    r = parse("3 ORE => 2 A\n3 A => 1 FUEL")
    assert ore(r, 2) == 9
    assert maximum_fuel(r, 9) == 2
    assert maximum_fuel(r, 0) == 0
